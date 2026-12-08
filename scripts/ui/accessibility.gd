extends CanvasLayer

const ART := preload("res://scripts/ui/svg_art.gd")
const SVG_STYLE := preload("res://scripts/ui/svg_style.gd")

func system_locale(language: String) -> String:
	return {"pt": "pt_BR", "en": "en", "es": "es", "fr": "fr"}.get(language.left(2).to_lower(), "en")

## Persistent accessibility controls available from every screen (F2).
signal changed

var options := {"palette": 0, "contrast": false, "narration": false, "captions": true, "reduced_motion": false, "large_text": false, "slow_teaching": false, "readable_font": false}
var readable_font := SystemFont.new()
var interface_font: Font = preload("res://assets/ui/theme/interface.tres").default_font
# Apply the scripted SVG theme after the SceneTree exists, including when debugging.
var root_theme: Theme = preload("res://assets/ui/theme/interface.tres").duplicate()
var panel: PanelContainer
var caption: Label
var last_focus: Control
var voices: PackedStringArray
var shade: TextureRect
var saved_focus_modes: Dictionary = {}

func _ready() -> void:
	if DisplayServer.get_name() != "headless":
		Input.set_custom_mouse_cursor(load("res://assets/ui/cursor.png"))
	readable_font.font_names = PackedStringArray(["Segoe UI", "Arial", "sans-serif"])
	var language_config := ConfigFile.new()
	TranslationServer.set_locale(system_locale(OS.get_locale_language()))
	if language_config.load("user://language.cfg") == OK:
		var locale: String = str(language_config.get_value("interface", "locale", TranslationServer.get_locale()))
		if locale in ["pt_BR", "en", "es", "fr"]:
			TranslationServer.set_locale(locale)
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	var config := ConfigFile.new()
	if config.load("user://accessibility.cfg") == OK:
		for key in options:
			options[key] = config.get_value("accessibility", key, options[key])
	voices = DisplayServer.tts_get_voices_for_language(TranslationServer.get_locale().left(2))
	caption = Label.new()
	caption.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_color_override("font_color", Color.WHITE)
	caption.add_theme_font_override("font", interface_font)
	caption.add_theme_font_size_override("font_size", 16)
	caption.add_theme_color_override("font_shadow_color", Color.BLACK)
	caption.add_theme_constant_override("shadow_outline_size", 3)
	add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	caption.offset_left = 24
	caption.offset_right = -24
	caption.offset_top = -68
	caption.offset_bottom = -8
	shade = ART.background(self)
	shade.self_modulate = Color(0, 0, 0, .65)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.hide()
	panel = PanelContainer.new()
	panel.theme = preload("res://assets/ui/theme/interface.tres").duplicate()
	panel.theme.default_font_size = 20
	panel.theme.default_font = interface_font
	panel.position = Vector2(226, 58)
	panel.size = Vector2(700, 590)
	var style := SVG_STYLE.new(Color("#10283c"), Color.TRANSPARENT, 0, 18)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	panel.add_theme_color_override("font_color", Color.WHITE)
	add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	scroll.add_child(box)
	var title := Label.new()
	title.text = "A11Y_TITLE"
	title.add_theme_font_size_override("font_size", 30)
	box.add_child(title)
	var palette := OptionButton.new()
	for text in ["A11Y_PALETTE_DEFAULT", "A11Y_PALETTE_PROTAN", "A11Y_PALETTE_DEUTER", "A11Y_PALETTE_TRITAN"]:
		palette.add_item(text)
	palette.selected = int(options.palette)
	palette.item_selected.connect(func(index: int): update_option("palette", index))
	box.add_child(palette)
	var names := {"contrast": "A11Y_CONTRAST", "narration": "A11Y_NARRATION", "captions": "A11Y_CAPTIONS", "reduced_motion": "A11Y_REDUCED_MOTION", "large_text": "A11Y_LARGE_TEXT", "readable_font": "A11Y_SIMPLE_FONT", "slow_teaching": "A11Y_SLOW_TEACHING"}
	for key in names:
		var check := CheckButton.new()
		check.text = names[key]
		check.button_pressed = bool(options[key])
		check.toggled.connect(func(value: bool): update_option(key, value))
		box.add_child(check)
	var hint := Label.new()
	hint.text = "A11Y_NAV_HELP"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(hint)
	var test := Button.new()
	test.text = "A11Y_TEST_VOICE"
	test.pressed.connect(func(): speak(tr("A11Y_TEST_PHRASE"), true))
	box.add_child(test)
	var close := Button.new()
	close.text = "A11Y_CLOSE"
	close.pressed.connect(toggle_menu)
	box.add_child(close)
	panel.hide()
	get_tree().node_added.connect(_node_added)
	_apply_tree()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F3:
			read_screen()
			get_viewport().set_input_as_handled()
		if event.keycode == KEY_F2 or (event.keycode == KEY_ESCAPE and panel.visible):
			toggle_menu()
			get_viewport().set_input_as_handled()

func toggle_menu() -> void:
	panel.visible = not panel.visible
	shade.visible = panel.visible
	get_tree().paused = panel.visible
	if panel.visible:
		last_focus = get_viewport().gui_get_focus_owner()
		for control in get_tree().root.find_children("*", "Control", true, false):
			if not panel.is_ancestor_of(control):
				saved_focus_modes[control] = control.focus_mode
				control.focus_mode = Control.FOCUS_NONE
		panel.find_children("*", "OptionButton", true, false)[0].grab_focus()
	else:
		for control in saved_focus_modes:
			if is_instance_valid(control):
				control.focus_mode = saved_focus_modes[control]
		saved_focus_modes.clear()
		if is_instance_valid(last_focus):
			last_focus.grab_focus()

func update_option(key: String, value: Variant) -> void:
	options[key] = value
	var config := ConfigFile.new()
	for setting in options:
		config.set_value("accessibility", setting, options[setting])
	config.save("user://accessibility.cfg")
	if not options.narration:
		DisplayServer.tts_stop()
	_apply_tree()
	changed.emit()

func _node_added(node: Node) -> void:
	if node is Control:
		_apply_later.call_deferred(weakref(node))

func _apply_later(reference: WeakRef) -> void:
	var control = reference.get_ref()
	if is_instance_valid(control) and control.is_inside_tree():
		_apply_control(control)

func _apply_tree() -> void:
	root_theme.default_font = readable_font if options.readable_font else interface_font
	get_tree().root.theme = root_theme
	panel.theme.default_font = root_theme.default_font
	for node in get_tree().root.find_children("*", "Control", true, false):
		_apply_control(node)
	caption.visible = bool(options.captions)

func _apply_control(node: Control) -> void:
	if not is_instance_valid(node):
		return
	if node is Label or node is RichTextLabel or node is BaseButton:
		var selected_font: Font = readable_font if options.readable_font else interface_font
		node.add_theme_font_override("font", selected_font)
		if node is RichTextLabel:
			for variant in ["normal_font", "bold_font", "italics_font", "bold_italics_font", "mono_font"]:
				node.add_theme_font_override(variant, selected_font)
		if not node.has_meta("a11y_font"):
			node.set_meta("a11y_font", node.get_theme_font_size("font_size"))
		var base: int = node.get_meta("a11y_font")
		node.add_theme_font_size_override("font_size", int(maxi(base, 22) * (1.2 if options.large_text else 1.0)))
	if node is BaseButton and not node.has_meta("a11y_focus"):
		node.set_meta("a11y_focus", true)
		node.focus_mode = Control.FOCUS_ALL
		node.focus_entered.connect(func(): speak(tr(node.text) if not node.text.is_empty() else tr(str(node.get_meta("spoken_label", "")))))
	if node is BaseButton and not node.has_meta("a11y_surface_focus"):
		var normal_style := node.get_theme_stylebox("normal") as SVG_STYLE
		var radius := normal_style.radius if normal_style != null else 18
		var focus := SVG_STYLE.new(Color.TRANSPARENT, Color("#ffdc70"), 5, radius)
		node.add_theme_stylebox_override("focus", focus)
	if node is Label or node is BaseButton:
		if not node.has_meta("a11y_color"):
			node.set_meta("a11y_color", node.get_theme_color("font_color"))
		if options.contrast:
			node.add_theme_color_override("font_color", Color.WHITE)
			node.add_theme_color_override("font_outline_color", Color.BLACK)
			node.add_theme_constant_override("outline_size", 3)
		else:
			node.remove_theme_color_override("font_outline_color")
			node.remove_theme_constant_override("outline_size")
			if node.has_meta("a11y_color"):
				node.add_theme_color_override("font_color", node.get_meta("a11y_color"))
			return

func read_screen() -> void:
	var texts := PackedStringArray()
	var root: Node = panel if panel.visible else get_tree().current_scene
	if not is_instance_valid(root):
		return
	for node in root.find_children("*", "Control", true, false):
		if node.is_visible_in_tree() and (node is Label or node is RichTextLabel or node is BaseButton):
			var text := str(node.text)
			if text.is_empty() and node is BaseButton:
				text = str(node.get_meta("spoken_label", ""))
			text = tr(text)
			if not text.is_empty() and not texts.has(text):
				texts.append(text)
	speak(". ".join(texts), true)

func feedback_color(correct: bool) -> Color:
	match int(options.palette):
		1: return Color("#1769bc") if correct else Color("#e7b416")
		2: return Color("#1769bc") if correct else Color("#da7518")
		3: return Color("#783fa8") if correct else Color("#25846c")
	return Color("#24945c") if correct else Color("#d84343")

func announce(text: String) -> void:
	caption.text = tr(text) if options.captions else ""
	speak(tr(text))

func speak(text: String, force: bool = false) -> void:
	if not force and not options.narration:
		return
	voices = DisplayServer.tts_get_voices_for_language(TranslationServer.get_locale().left(2))
	if voices.is_empty():
		if force:
			caption.text = "A11Y_NO_VOICE"
		return
	DisplayServer.tts_speak(text, voices[0], 80, 1.0, 1.0, 0, true)

func play_voice_clip(player: AudioStreamPlayer, path: String) -> float:
	var clip := load(path) as AudioStream
	if clip == null:
		return 0.0
	player.stream = clip
	player.play()
	return clip.get_length()

func _exit_tree() -> void:
	if DisplayServer.get_name() != "headless":
		Input.set_custom_mouse_cursor(null)
