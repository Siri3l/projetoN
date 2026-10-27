extends SceneTree

var failures: Array[String] = []
var capture := false

func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	call_deferred("run")

func require(value: bool, message: String) -> void:
	if not value:
		failures.append(message)
		push_error(message)

func until(predicate: Callable, seconds := 12.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000)
	while not predicate.call() and Time.get_ticks_msec() < deadline:
		await process_frame
	return predicate.call()

func snapshot(name: String) -> void:
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/review/navigation_" + name + ".png")

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(1152, 720)
	TranslationServer.set_locale("pt_BR")
	DirAccess.make_dir_recursive_absolute("res://tmp/review")
	var access = root.get_node("Accessibility")
	var reduced: bool = access.options.reduced_motion
	access.update_option("reduced_motion", false)
	change_scene_to_file("res://scenes/minigame_select.tscn")
	await process_frame
	await process_frame
	current_scene._on_ginastica_button_pressed()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://scenes/ginastica/mode_select.tscn" and current_scene.entry_mode, "Selecting gymnastics must open normal/free-play choices")
	var choices = current_scene.get_node("CenterContainer/VBoxContainer")
	require(choices.has_node("SandboxButton") and choices.get_node("EndlessButton/Count").text == "2 → 6", "Entry must offer normal and free play")
	await snapshot("gym_entry")
	choices.get_node("EndlessButton").pressed.emit()
	await process_frame
	await process_frame
	var gym = current_scene
	require(not gym.endless_mode and not gym.sandbox_mode and gym.sequence.size() == 2, "Normal selection must begin with two cards")
	for movement in gym.movements.values():
		movement.audio = "res://audio/missing_regression_audio.ogg"
	Engine.time_scale = 40.0
	require(await until(func(): return gym.can_play), "Normal round did not unlock")
	gym._set_phase(gym.Phase.COMPLETE)
	gym.current_level = gym.challenge_levels.size() - 1
	gym.generate_new_sequence()
	require(await until(func(): return gym.can_play), "Final normal round did not unlock")
	for id in gym.sequence:
		for card in gym.get_node("Timeline/Hand").get_children():
			if card.movement_id == id:
				gym.select_card(card)
				break
	require(await until(func(): return current_scene != null and current_scene.scene_file_path == "res://scenes/ginastica/awards.tscn"), "Normal completion must open the award ceremony")
	Engine.time_scale = 1.0
	var awards = current_scene
	require(awards.confetti.size() > 0 and awards.avatar != null, "Award ceremony needs podium avatar and confetti")
	var saved = root.get_node("CharacterData")
	require(awards.avatar.hair_index == saved.hair_index and awards.avatar.shirt_index == saved.shirt_index, "Podium must show the saved player")
	await create_timer(1.2).timeout
	await snapshot("podium")
	awards.get_node("ContinueButton").pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://scenes/victory_screen.tscn" and not current_scene.entry_mode, "Ceremony must lead to post-normal choices")
	choices = current_scene.get_node("CenterContainer/VBoxContainer")
	require(not choices.has_node("SandboxButton") and "7" in choices.get_node("EndlessButton/Count").text, "After normal mode offer only infinite from seven or menu")
	await snapshot("after_podium")
	choices.get_node("MenuButton").pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.has_node("CenterContainer/Menu/CreditsControl/Credits"), "Main menu needs a credits button")
	await snapshot("menu_credits")
	current_scene.get_node("CenterContainer/Menu/CreditsControl/Credits").pressed.emit()
	await process_frame
	await process_frame
	var credits = current_scene
	require(credits.scene_file_path == "res://scenes/credits/credits.tscn" and not credits.static_view, "Credits must open as a perspective crawl")
	var data = load("res://scenes/credits/credits_data.gd")
	var names := str(data.BLOCKS)
	require("Gabriel Silva" in names and "Maria Auricélia da Silva" in names, "Credits must include the requested names")
	credits.elapsed = 13.0
	await process_frame
	await snapshot("credits_crawl")
	credits._pause()
	var elapsed: float = credits.elapsed
	await create_timer(.15).timeout
	require(is_equal_approx(credits.elapsed, elapsed), "Pause must stop the crawl")
	credits._set_static(true)
	require(credits.static_scroll.visible and not credits.crawl.visible, "Readable credits must be available without motion")
	credits.static_scroll.scroll_vertical = 340
	await snapshot("credits_readable")
	access.update_option("reduced_motion", true)
	require(credits.static_view and credits.static_button.disabled, "Reduced motion must select static credits")
	credits.get_node("BackButton").pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://menu/main_menu.tscn", "Credits back button must return to the menu")
	access.update_option("reduced_motion", reduced)
	current_scene.free()
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("GYM_NAVIGATION_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)
