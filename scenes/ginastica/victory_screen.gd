extends Control

const SVG_STYLE := preload("res://scripts/ui/svg_style.gd")
const LOOK := preload("res://scenes/menu/menu_look.gd")

signal normal_continued

@export var entry_mode := false

var normal_checkpoint_cards := 0
var count_label: Label
var mode_tooltips: Dictionary = {}

func _ready() -> void:
	$Background.self_modulate = Color("#f5eddd")
	$CenterContainer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box = $CenterContainer/VBoxContainer
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var normal_checkpoint := normal_checkpoint_cards > 0
	var title = box.get_node("VictoryTitle")
	title.text = "GYM_MODE_PICK" if entry_mode else ("GYM_NORMAL_CHECKPOINT" if normal_checkpoint else "GYM_CONTINUE_QUESTION")
	title.set_anchors_preset(Control.PRESET_TOP_LEFT)
	title.position = Vector2(72, 84)
	title.size = Vector2(1008, 64)
	title.add_theme_font_size_override("font_size", 40)
	box.get_node("VictoryMessage").hide()
	var endless: Button = box.get_node("EndlessButton")
	var card_size := Vector2(324, 310) if entry_mode else Vector2(440, 350)
	_mode_card(endless, Vector2(54, 192) if entry_mode else Vector2(104, 196), card_size, "GYM_MODE_NORMAL" if entry_mode else "ARCADE_CONTINUE", "mode_normal" if entry_mode else "menu_play", Color("#e1f3e9"), Color("#317e77"))
	endless.set_meta("start_count", 2 if entry_mode else (normal_checkpoint_cards if normal_checkpoint else 10))
	count_label = _label(endless, "", Rect2(18, 254, 404, 62), 34)
	count_label.name = "Count"
	count_label.text = "" if entry_mode else ("GYM_MODE_NORMAL" if normal_checkpoint else "GYM_MODE_INFINITE")
	count_label.visible = not entry_mode
	var menu: Button = box.get_node("MenuButton")
	if entry_mode:
		var free_play := Button.new()
		free_play.name = "SandboxButton"
		box.add_child(free_play)
		_mode_card(free_play, Vector2(414, 192), card_size, "GYM_MODE_FREE", "mode_free", Color("#eee8f7"), Color("#8a70b5"))
		free_play.pressed.connect(_on_sandbox_pressed)
		var memory := Button.new()
		memory.name = "MemoryButton"
		box.add_child(memory)
		_mode_card(memory, Vector2(774, 192), card_size, "GYM_MEMORY", "mode_memory", Color("#fff0cd"), Color("#ad752b"))
		memory.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/ginastica/memory_game.tscn"))
		menu.set_anchors_preset(Control.PRESET_TOP_LEFT)
		menu.position = Vector2(490, 574)
		LOOK.icon_button(menu, preload("res://assets/ui/mode_back.svg"), "KEY_BACK", Vector2(172, 96))
		mode_tooltips[endless] = "GYM_MODE_NORMAL_HELP"
		mode_tooltips[free_play] = "GYM_MODE_FREE_HELP"
	else:
		_mode_card(menu, Vector2(608, 196), card_size, "GYM_MODE_MENU", "mode_home", Color("#e4e9ec"), Color("#617786"))
		mode_tooltips[endless] = "ARCADE_CONTINUE" if normal_checkpoint else "GYM_MODE_INFINITE_HELP"
		mode_tooltips[menu] = "KEY_BACK_TO_MENU"
	_refresh_language()
	UISounds.connect_buttons(self)
	endless.grab_focus()
	var board = preload("res://scenes/arcade/arcade_board.gd").offer_result(self)
	if not entry_mode:
		if board:
			board.dismissed.connect(_speak_continue_question)
		else:
			_speak_continue_question()

func _speak_continue_question() -> void:
	UISounds.play_prompt(self, "gym_continue")

func _mode_card(button: Button, position_: Vector2, card_size: Vector2, key: String, picture: String, color: Color, outline: Color) -> void:
	button.text = ""
	button.set_meta("spoken_label", key)
	button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	button.custom_minimum_size = card_size
	button.size = card_size
	button.position = position_
	_style_button(button, color, outline)
	_label(button, key, Rect2(14, 18, card_size.x - 28, 74), 30)
	var icon := TextureRect.new()
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.texture = load("res://assets/ui/%s.svg" % picture)
	icon.position = Vector2(30, 96)
	icon.size = Vector2(card_size.x - 60, 150)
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
		var fill := Color.TRANSPARENT if state == "focus" else (color.lightened(.08) if state == "hover" else (color.darkened(.06) if state == "pressed" else color))
		button.add_theme_stylebox_override(state, SVG_STYLE.new(fill, outline, 4, 22))

	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color("#263d50"))

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh_language()

func _refresh_language() -> void:
	for button in mode_tooltips:
		var key: String = mode_tooltips[button]
		button.set_meta("spoken_label", tr(key))

func _on_endless_button_pressed() -> void:
	if normal_checkpoint_cards > 0:
		normal_continued.emit()
		return
	GameData.endless_mode = not entry_mode
	GameData.gym_sandbox_mode = false
	get_tree().change_scene_to_file("res://scenes/ginastica/GinasticaMinigame.tscn")

func _on_sandbox_pressed() -> void:
	GameData.gym_sandbox_mode = true
	GameData.endless_mode = false
	get_tree().change_scene_to_file("res://scenes/ginastica/GinasticaMinigame.tscn")

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/minigame_select.tscn" if entry_mode else "res://scenes/menu/main_menu.tscn")
