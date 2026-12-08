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

func open_scene(path: String) -> Node:
	change_scene_to_file(path)
	await process_frame
	await process_frame
	return current_scene

func snapshot(label: String) -> void:
	if capture:
		DirAccess.make_dir_recursive_absolute("res://tmp/review")
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/review/menu_redesign_" + label + ".png")

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(1152, 720)
	TranslationServer.set_locale("pt_BR")
	var access = root.get_node("Accessibility")
	var reduced: bool = access.options.reduced_motion
	var large: bool = access.options.large_text
	access.update_option("reduced_motion", false)
	access.update_option("large_text", false)
	var menu = await open_scene("res://scenes/menu/main_menu.tscn")
	var button: Button = menu.start_button
	require(menu.language_buttons.size() == 4, "Languages must be circular buttons on the main menu")
	for language_button: Button in menu.language_buttons:
		require(language_button.size.x == language_button.size.y and language_button.get_theme_stylebox("normal").radius >= 30, "Language buttons must use the circular artwork")
		require(language_button.icon_alignment == HORIZONTAL_ALIGNMENT_CENTER and language_button.vertical_icon_alignment == VERTICAL_ALIGNMENT_CENTER, "Flags must be centered on both axes")
	menu.language_buttons[1].pressed.emit()
	require(TranslationServer.get_locale() == "en", "Menu flags must change language immediately")
	menu.language_buttons[0].pressed.emit()
	require(button.size.x == button.size.y and button.size.x >= 240, "Play must be a large circular button")
	require(button.get_global_rect().get_center().x > 576 and menu.player.global_position.x < 576, "Character left; play right")
	require(button.get_parent().position.x > 690 and button.get_parent().position.y < 300, "Play must sit higher and farther right on the menu canvas")
	require(menu.get_node("CenterContainer/ClickMe").text == "MENU_CLICK_ME", "Character needs a click invitation")
	menu._process(.3)
	require(absf(menu.title.rotation_degrees) > .1 and absf(menu.title.rotation_degrees) <= 4.0, "Title must gently rock")
	access.update_option("reduced_motion", true)
	menu._process(.1)
	require(is_zero_approx(menu.title.rotation_degrees), "Reduced motion must stop the title")
	access.update_option("reduced_motion", false)
	await snapshot("main")
	menu.settings_button.pressed.emit()
	await process_frame
	await process_frame
	var settings = current_scene
	require(settings.scene_file_path == "res://scenes/menu/settings_menu.tscn" and settings.volume_sliders.size() == 3, "Settings must contain simple audio controls")
	require(settings.find_children("Language", "OptionButton", true, false).is_empty() and settings.find_children("ReducedMotion", "CheckButton", true, false).is_empty(), "Remove language and motion controls from settings")
	var slider: HSlider = settings.volume_sliders["Music"]
	var before: float = slider.value
	slider.value = 37
	require(absf(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))) * 100.0 - 37.0) < .1, "Volume must affect the audio bus")
	slider.value = before
	await snapshot("settings")
	for locale in ["pt_BR", "en", "es", "fr"]:
		TranslationServer.set_locale(locale)
		for enlarged in [false, true]:
			access.update_option("large_text", enlarged)
			for window_size in [Vector2i(1024, 576), Vector2i(1280, 720), Vector2i(1920, 1080)]:
				root.size = window_size
				await process_frame
				await process_frame
				for control in settings.find_children("*", "Control", true, false):
					if control is BaseButton or control is Slider:
						require(Rect2(0, 0, 1152, 720).grow(1).encloses(control.get_global_rect()), "Settings controls must fit in every language and size")
	TranslationServer.set_locale("pt_BR")
	access.update_option("large_text", large)
	root.size = Vector2i(1152, 720)
	settings._on_back_pressed()
	await process_frame
	await process_frame
	menu = current_scene
	menu.get_node("CenterContainer/Menu/CreditsControl/Credits").pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.static_scroll.visible and not current_scene.has_node("PerspectiveCrawl"), "Credits must be themed readable cards")
	await snapshot("credits")
	current_scene._back()
	await process_frame
	await process_frame
	current_scene.start_button.pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://scenes/menu/minigame_select.tscn", "Play must open the games")
	menu = await open_scene("res://scenes/menu/main_menu.tscn")
	menu.get_node("CenterContainer/PlayerCustom").pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://scenes/character/character_creator.tscn", "Clicking the character must open customization")
	access.update_option("reduced_motion", reduced)
	current_scene.free()
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("MAIN_MENU_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)
