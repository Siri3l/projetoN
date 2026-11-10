extends Control

@export var entry_mode := false

var count_label: Label
var mode_tooltips: Dictionary = {}

func _ready() -> void:
	$Background.color = Color("#f5eddd")
	$CenterContainer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box = $CenterContainer/VBoxContainer
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var title = box.get_node("VictoryTitle")
	title.text = "GYM_MODE_PICK"
	title.set_anchors_preset(Control.PRESET_TOP_LEFT)
	title.position = Vector2(72, 84)
	title.size = Vector2(1008, 64)
	title.add_theme_font_size_override("font_size", 40)
	box.get_node("VictoryMessage").hide()
	var endless: Button = box.get_node("EndlessButton")
	_mode_card(endless, Vector2(104, 196), "GYM_MODE_NORMAL" if entry_mode else "GYM_MODE_INFINITE", "mode_normal" if entry_mode else "mode_infinite", Color("#e1f3e9"), Color("#317e77"))
	endless.set_meta("start_count", 2 if entry_mode else GameData.gym_endless_size)
	count_label = _label(endless, "", Rect2(18, 254, 404, 62), 34)
	count_label.name = "Count"
	count_label.text = "" if entry_mode else ("%d → 10" % GameData.gym_endless_size if GameData.gym_endless_size < 10 else "10 · ∞")
	count_label.visible = not entry_mode
	var menu: Button = box.get_node("MenuButton")
	if entry_mode:
		var free_play := Button.new()
		free_play.name = "SandboxButton"
		box.add_child(free_play)
		_mode_card(free_play, Vector2(608, 196), "GYM_MODE_FREE", "mode_free", Color("#eee8f7"), Color("#8a70b5"))
		_label(free_play, "GYM_MODE_TAP", Rect2(18, 254, 404, 62), 28)
		free_play.pressed.connect(_on_sandbox_pressed)
		menu.text = "KEY_BACK"
		menu.custom_minimum_size = Vector2(380, 72)
		menu.set_anchors_preset(Control.PRESET_TOP_LEFT)
		menu.position = Vector2(386, 594)
		menu.size = Vector2(380, 72)
		menu.icon = load("res://assets/ui/mode_back.svg")
		menu.expand_icon = true
		menu.add_theme_constant_override("icon_max_width", 38)
		menu.add_theme_font_size_override("font_size", 28)
		_style_button(menu, Color("#e4e9ec"), Color("#617786"))
		mode_tooltips[endless] = "GYM_MODE_NORMAL_HELP"
		mode_tooltips[free_play] = "GYM_MODE_FREE_HELP"
	else:
		_mode_card(menu, Vector2(608, 196), "GYM_MODE_MENU", "mode_home", Color("#e4e9ec"), Color("#617786"))
		mode_tooltips[endless] = "GYM_MODE_INFINITE_HELP"
		mode_tooltips[menu] = "KEY_BACK_TO_MENU"
	_refresh_language()
	UISounds.connect_buttons(self)
	endless.grab_focus()
	preload("res://scenes/arcade_board.gd").offer_result(self)

func _mode_card(button: Button, position_: Vector2, key: String, picture: String, color: Color, outline: Color) -> void:
	button.text = ""
	button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	button.custom_minimum_size = Vector2(440, 350)
	button.size = Vector2(440, 350)
	button.position = position_
	_style_button(button, color, outline)
	_label(button, key, Rect2(18, 18, 404, 48), 34)
	var icon := TextureRect.new()
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.texture = load("res://assets/ui/%s.svg" % picture)
	icon.position = Vector2(54, 76)
	icon.size = Vector2(332, 166)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)

func _label(parent: Node, key: String, rect: Rect2, font_size: int) -> Label:
	var label := Label.new()
	label.text = key
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#263d50"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func _style_button(button: Button, color: Color, outline: Color) -> void:
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color.TRANSPARENT if state == "focus" else (color.lightened(.08) if state == "hover" else (color.darkened(.06) if state == "pressed" else color))
		style.border_color = outline
		style.set_border_width_all(4)
		style.set_corner_radius_all(22)
		button.add_theme_stylebox_override(state, style)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color("#263d50"))

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh_language()

func _refresh_language() -> void:
	for button in mode_tooltips:
		var key: String = mode_tooltips[button]
		button.tooltip_text = tr(key) % GameData.gym_endless_size if key == "GYM_MODE_INFINITE_HELP" else tr(key)

func _on_endless_button_pressed() -> void:
	GameData.endless_mode = not entry_mode
	GameData.gym_sandbox_mode = false
	if entry_mode:
		GameData.gym_endless_size = 7
	get_tree().change_scene_to_file("res://scenes/ginastica/GinasticaMinigame.tscn")

func _on_sandbox_pressed() -> void:
	GameData.gym_sandbox_mode = true
	GameData.endless_mode = false
	get_tree().change_scene_to_file("res://scenes/ginastica/GinasticaMinigame.tscn")

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/minigame_select.tscn" if entry_mode else "res://menu/main_menu.tscn")
