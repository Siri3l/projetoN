extends RefCounted

const INK := Color("#30465a")
const PAPER := Color("#fffaf0")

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

static func box(color: Color, radius: int = 24) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = INK
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)
	style.shadow_color = Color(0.19, .27, .35, .14)
	style.shadow_size = 0
	style.shadow_offset = Vector2(0, 6)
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
			style.border_color = Color("#f0ac35")
			style.set_border_width_all(5)
		node.add_theme_stylebox_override(state, style)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		node.add_theme_color_override(state, INK)
	node.add_theme_font_size_override("font_size", 26)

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

static func fit(root: Control, canvas: Control) -> void:
	var factor := minf(root.size.x / 1152.0, root.size.y / 720.0)
	canvas.scale = Vector2(factor, factor)
	canvas.position = (root.size - Vector2(1152, 720) * factor) / 2.0

static func canvas(root: Control) -> Control:
	var background := preload("res://menu/menu_backdrop.gd").new()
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
