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

func play_round(gym, count: int) -> void:
	require(await until(func(): return gym.can_play and gym.sequence.size() == count), "Each correct round must unlock the next movement count")
	for id in gym.sequence:
		for card in gym.get_node("Timeline/Hand").get_children():
			if card.movement_id == id:
				gym.select_card(card)
				break

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(1152, 720)
	TranslationServer.set_locale("pt_BR")
	if capture:
		DirAccess.make_dir_recursive_absolute("res://tmp/review")
	var access = root.get_node("Accessibility")
	var reduced: bool = access.options.reduced_motion
	access.update_option("reduced_motion", false)
	change_scene_to_file("res://scenes/menu/minigame_select.tscn")
	await process_frame
	await process_frame
	current_scene._on_ginastica_button_pressed()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://scenes/ginastica/mode_select.tscn" and current_scene.entry_mode, "Selecting gymnastics must open normal/free-play choices")
	var choices = current_scene.get_node("CenterContainer/VBoxContainer")
	require(choices.has_node("SandboxButton") and not choices.get_node("EndlessButton/Count").visible, "Entry must offer normal and free play without the numeric range")
	await snapshot("gym_entry")
	choices.get_node("EndlessButton").pressed.emit()
	await process_frame
	await process_frame
	var gym = current_scene
	require(not gym.endless_mode and not gym.sandbox_mode and gym.sequence.size() == 2, "Normal selection must begin with two cards")
	require(gym.challenge_levels == [2, 3, 4, 5, 6, 7, 8, 9, 10], "Normal mode must progress continuously until ten movements")
	for movement in gym.movements.values():
		movement.audio = "res://audio/missing_regression_audio.ogg"
	Engine.time_scale = 40.0
	require(await until(func(): return gym.can_play), "Normal round did not unlock")
	require(gym.tutorial_hand.visible, "First round must use a visual prompt")
	for count in range(2, 7):
		await play_round(gym, count)
	require(await until(func(): return gym.has_node("NormalCheckpoint/ArcadeBoard")), "Normal round five must offer a score before continuing")
	var checkpoint = gym.get_node("NormalCheckpoint")
	var board = checkpoint.get_node("ArcadeBoard")
	require(gym.phase == gym.Phase.COMPLETE and gym.arcade_sequences == 5, "The fifth round must pause normal play")
	require(board.result.mode == "gym_normal" and board.result.points > 0, "Round five must award points to the normal leaderboard")
	require(board.letter_keys.size() == 26 and board.letter_slots.size() == 3, "The initials screen must offer an A-Z keyboard")
	var expected_font: Font = access.readable_font if access.options.readable_font else access.interface_font
	require(board.letter_keys[0].get_theme_font("font") == expected_font, "Keyboard letters must use the active interface font")
	require(not board.has_node("PromptVoice") and board.message.text == "ARCADE_ENTER_INITIALS", "Initials entry must show the instruction without an automatic voice prompt")
	await snapshot("record_keyboard")
	board.letter_keys[0].pressed.emit()
	board.letter_keys[2].pressed.emit()
	board.erase_key.pressed.emit()
	board.letter_keys[1].pressed.emit()
	require(board.entering_record and board.initials == "AB", "Two initials must leave the record entry open")
	board.letter_keys[3].pressed.emit()
	require(not board.entering_record and board.mode == "gym_normal" and board.rows != null, "The third initial must immediately open the current leaderboard")
	require(board.letter_keys.is_empty(), "The record keyboard must disappear after saving")
	require(root.get_node("ArcadeHistory").entries("gym_normal").any(func(entry: Dictionary): return entry.initials == "ABD"), "The record must be written to the normal leaderboard")
	board.close_button.pressed.emit()
	await process_frame
	require(not checkpoint.has_node("ArcadeBoard") and checkpoint.has_node("PromptVoice"), "Closing the records must reveal the continue choice")
	checkpoint.get_node("CenterContainer/VBoxContainer/EndlessButton").pressed.emit()
	for count in range(7, 11):
		await play_round(gym, count)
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
	require(current_scene.scene_file_path == "res://scenes/ginastica/victory_screen.tscn" and not current_scene.entry_mode, "Ceremony must lead to post-normal choices")
	choices = current_scene.get_node("CenterContainer/VBoxContainer")
	require(not choices.has_node("SandboxButton") and choices.get_node("EndlessButton").get_meta("start_count") == 10, "After normal mode offer infinite from ten or menu")
	board = current_scene.get_node("ArcadeBoard")
	require(board.result.mode == "gym_normal", "Finishing the normal course must still offer its final score")
	board.close_button.pressed.emit()
	await process_frame
	require(not current_scene.has_node("ArcadeBoard"), "Closing the record must reveal the continue choice")
	require(current_scene.get_node("PromptVoice").stream.resource_path.ends_with("/pt_BR/gym_continue.wav"), "The continue question must have local speech")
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
	require(credits.scene_file_path == "res://scenes/credits/credits.tscn" and credits.static_scroll.visible, "Credits must open as readable cards")
	var data = load("res://scenes/credits/credits_data.gd")
	var names := str(data.BLOCKS)
	require("Gabriel Silva" in names and "Maria Auricélia da Silva" in names, "Credits must include the requested names")
	require(not credits.has_node("PerspectiveCrawl") and not credits.has_node("CrawlViewport"), "Remove the space-themed perspective effect")
	await snapshot("credits_cards")
	credits.static_scroll.scroll_vertical = 340
	await snapshot("credits_readable")
	access.update_option("reduced_motion", true)
	require(credits.static_scroll.visible, "Credits must remain readable with reduced motion")
	credits.get_node("MenuCanvas/BackButton").pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://scenes/menu/main_menu.tscn", "Credits back button must return to the menu")
	access.update_option("reduced_motion", reduced)
	current_scene.free()
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("GYM_NAVIGATION_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)
