extends Control

const SVG_STYLE := preload("res://scripts/ui/svg_style.gd")
const ART := preload("res://scripts/ui/svg_art.gd")
const PLAYER_SCENE := preload("res://scenes/character/player.tscn")
var hint_count := 0
var hint_position := -1
var avatar: Node2D
var name_label: Label
var advice: Label
var picture: TextureRect

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := Panel.new()
	panel.name = "HintPanel"
	panel.position = Vector2(310, 64)
	panel.size = Vector2(620, 128)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", SVG_STYLE.new(Color("#fff4d8"), Color("#be9a47"), 3, 16))
	add_child(panel)
	avatar = PLAYER_SCENE.instantiate()
	panel.add_child(avatar)
	avatar.position = Vector2(10, 44)
	avatar.scale = Vector2(.11, .11)
	name_label = Label.new()
	panel.add_child(name_label)
	name_label.position = Vector2(110, 4)
	name_label.size = Vector2(280, 30)
	advice = Label.new()
	panel.add_child(advice)
	ART.place(panel, preload("res://assets/ui/point_to_slot.svg"), Rect2(110, 51, 34, 36))
	advice.position = Vector2(152, 38)
	advice.size = Vector2(160, 72)
	advice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for label in [name_label, advice]:
		label.add_theme_font_override("font", Accessibility.interface_font)
		label.add_theme_font_size_override("font_size", 24)
		label.add_theme_color_override("font_color", Color("#493a25"))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture = TextureRect.new()
	panel.add_child(picture)
	picture.position = Vector2(376, 20)
	picture.size = Vector2(116, 90)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var focus := Button.new()
	focus.name = "PointToSlot"
	focus.position = Vector2(340, 8)
	focus.size = Vector2(252, 112)
	focus.set_meta("spoken_label", "GYM_HINT_TAP")
	for state in ["normal", "hover", "pressed"]:
		focus.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	focus.pressed.connect(_point_to_slot)
	panel.add_child(focus)
	hide()

func give_hint(position_index: int, attempt: int, movement: Dictionary) -> void:
	hint_count += 1
	hint_position = position_index
	var person := (hint_count - 1) % 3
	name_label.text = ["Wellington", "Gabriel", "Garra Negra"][person]
	avatar.change_skin([1, 3, 5][person])
	avatar.change_hair([2, 3, 4][person])
	advice.text = str(position_index + 1)
	advice.add_theme_font_size_override("font_size", 42)
	picture.texture = load("res://assets/ui/return_card.svg") if attempt == 1 else load(str(movement.image))
	show()
	_point_to_slot()

func _point_to_slot() -> void:
	var game := get_tree().current_scene
	var slots := game.get_node("Timeline/HBoxContainer")
	if hint_position < 0 or hint_position >= slots.get_child_count():
		return
	var slot := slots.get_child(hint_position) as Control
	var tween := create_tween()
	tween.tween_property(slot, "modulate", Color("#ffd26e"), .15)
	tween.tween_property(slot, "modulate", Color.WHITE, .3)
	if slot.occupied and is_instance_valid(slot.card):
		slot.card.grab_focus()

func dismiss() -> void:
	hide()
