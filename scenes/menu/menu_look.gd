extends RefCounted

const INK := Color("#30465a")
const PAPER := Color("#fffaf0")

static func uses_touch_layout() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("touch_layout") or DisplayServer.is_touchscreen_available()

static func load_audio() -> void:
	var config := ConfigFile.new()
	if config.load("user://menu_settings.cfg") != OK:
		return
	for key in ["Master", "Music", "SFX"]:
		var value := clampf(float(config.get_value("audio", key, 100.0)), 0, 100)
		var bus := AudioServer.get_bus_index(key)
		AudioServer.set_bus_mute(bus, value <= 0)
		if value > 0:
			AudioServer.set_bus_volume_db(bus, linear_to_db(value / 100.0))

const SVG_STYLE := preload("res://scripts/ui/svg_style.gd")

static func box(color: Color, radius: int = 24, outline: Color = INK, width: int = 3) -> SVG_STYLE:
	var style := SVG_STYLE.new(color, outline, width, radius)
	style.set_content_margin_all(16)
	return style

static func button(node: Button, color: Color, radius: int = 20) -> void:
	for state in ["normal", "hover", "pressed", "focus"]:
		var fill := color
		if state == "hover":
			fill = color.lightened(.12)
		elif state == "pressed":
			fill = color.darkened(.08)
		var style := box(fill, radius)
		if state == "focus":
			style = box(Color.TRANSPARENT, radius, Color("#f0ac35"), 5)
		node.add_theme_stylebox_override(state, style)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		node.add_theme_color_override(state, INK)
	node.add_theme_font_size_override("font_size", 26)

static func close_button(button_: Button, key: String) -> void:
	button_.text = ""
	button_.set_meta("spoken_label", key)
	button_.icon = null
	button_.custom_minimum_size = Vector2(64, 64)
	button_.size = Vector2(64, 64)
	button(button_, PAPER, 32)
	var picture := TextureRect.new()
	picture.name = "Icon"
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.texture = preload("res://assets/ui/menu_close.svg")
	picture.position = Vector2(12, 12)
	picture.size = Vector2(40, 40)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button_.add_child(picture)

static func exit_button(button_: Button, key := "KEY_BACK") -> void:
	button_.text = key
	button_.set_meta("spoken_label", key)
	button_.icon = preload("res://assets/ui/mode_back.svg")
	button_.expand_icon = true
	button_.add_theme_constant_override("icon_max_width", 34)
	button(button_, Color("#e4edf1"))
	button_.add_theme_font_size_override("font_size", 21)

static func icon_button(button_: Button, picture: Texture2D, narration: String, minimum: Vector2, fill := Color("#e4edf1")) -> void:
	button_.text = ""
	button_.set_meta("spoken_label", narration)
	button_.icon = picture
	button_.expand_icon = true
	button_.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button_.add_theme_constant_override("icon_max_width", int(minimum.y - 22))
	button_.custom_minimum_size = minimum
	button_.size = minimum
	button(button_, fill)

static func label(parent: Node, text: String, rect: Rect2, font_size: int = 28) -> Label:
	var node := Label.new()
	node.text = text
	node.position = rect.position
	node.size = rect.size
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", INK)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node

static func fit(root: Control, content: Control) -> void:
	var factor := minf(root.size.x / 1152.0, root.size.y / 720.0)
	content.scale = Vector2(factor, factor)
	content.position = (root.size - Vector2(1152, 720) * factor) / 2.0

static func canvas(root: Control, animated_backdrop := false) -> Control:
	var background := preload("res://scenes/menu/menu_backdrop.gd").new()
	background.animated = animated_backdrop
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(background)
	var content := Control.new()
	content.name = "MenuCanvas"
	content.size = Vector2(1152, 720)
	root.add_child(content)
	root.resized.connect(func(): fit(root, content))
	fit(root, content)
	return content
