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

func snapshot(name: String) -> void:
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/review/modes_visual_" + name + ".png")

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(1152, 720)
	DirAccess.make_dir_recursive_absolute("res://tmp/review")
	var access = root.get_node("Accessibility")
	var original_simple: bool = access.options.readable_font
	var original_large: bool = access.options.large_text
	access.update_option("readable_font", false)
	access.update_option("large_text", false)
	var csv := FileAccess.open("res://translations/text_translation.csv", FileAccess.READ)
	csv.get_csv_line()
	var keys: Dictionary = {}
	while not csv.eof_reached():
		var row := csv.get_csv_line()
		if row.size() == 1 and row[0].is_empty():
			continue
		require(row.size() == 5, "Each translation needs four languages")
		require(not keys.has(row[0]), "Duplicate translation key: " + row[0])
		keys[row[0]] = true
		for cell in row:
			require(not cell.is_empty(), "Missing translation: " + row[0])
	change_scene_to_file("res://scenes/ginastica/mode_select.tscn")
	await process_frame
	await process_frame
	var modes = current_scene
	var choices = modes.get_node("CenterContainer/VBoxContainer")
	require(choices.get_node("VictoryMessage").visible == false, "Mode choice must not use a long paragraph")
	require(choices.get_node("EndlessButton").size.x >= 320 and choices.get_node("SandboxButton").size.x >= 320 and choices.get_node("MemoryButton").size.x >= 320, "Mode pictures must be large tap targets")
	require(not choices.get_node("EndlessButton/Count").visible, "Normal mode must not show a numeric range")
	for locale in ["pt_BR", "en", "es", "fr"]:
		TranslationServer.set_locale(locale)
		await process_frame
		await process_frame
		for key in keys:
			require(TranslationServer.translate(key) != key, "Unresolved key in %s: %s" % [locale, key])
		require(choices.get_node("EndlessButton").tooltip_text.is_empty() and choices.get_node("EndlessButton").get_meta("spoken_label") == modes.tr("GYM_MODE_NORMAL_HELP"), "Mode narration must follow the language without showing a tooltip")
		for control in modes.find_children("*", "Control", true, false):
			if control is Label or control is Button:
				require(control.get_theme_font("font") == access.interface_font, "Mode choice must use the project font")
		await snapshot(locale)
	TranslationServer.set_locale("fr")
	access.toggle_menu()
	await snapshot("accessibility_fr")
	access.update_option("readable_font", true)
	await process_frame
	for control in access.panel.find_children("*", "Control", true, false):
		if control is Label or control is Button:
			require(control.get_theme_font("font") == access.readable_font, "Optional simple font must still work")
	access.toggle_menu()
	access.update_option("readable_font", false)
	access.update_option("large_text", true)
	await snapshot("large")
	access.update_option("large_text", original_large)
	change_scene_to_file("res://scenes/menu/main_menu.tscn")
	await process_frame
	await process_frame
	current_scene.language_buttons[1].pressed.emit()
	var config := ConfigFile.new()
	require(config.load("user://language.cfg") == OK and config.get_value("interface", "locale") == "en", "Language choice must persist")
	current_scene.language_buttons[0].pressed.emit()
	access.update_option("readable_font", original_simple)
	current_scene.free()
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("LOCALIZATION_REGRESSION: %d failure(s); %d translation keys" % [failures.size(), keys.size()])
	quit(0 if failures.is_empty() else 1)
