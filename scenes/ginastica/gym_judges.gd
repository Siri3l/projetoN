extends Control

const PLAYER_SCENE := preload("res://character/player.tscn")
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
	panel.position = Vector2(240, 64)
	panel.size = Vector2(888, 116)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#fff4d8")
	style.border_color = Color("#be9a47")
	style.set_corner_radius_all(16)
	style.set_border_width_all(3)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	avatar = PLAYER_SCENE.instantiate()
	panel.add_child(avatar)
	avatar.position = Vector2(10, 44)
	avatar.scale = Vector2(.11, .11)
	name_label = Label.new()
	panel.add_child(name_label)
	name_label.position = Vector2(110, 4)
	name_label.size = Vector2(640, 30)
	advice = Label.new()
	panel.add_child(advice)
	advice.position = Vector2(110, 38)
	advice.size = Vector2(640, 72)
	advice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for label in [name_label, advice]:
		label.add_theme_font_override("font", Accessibility.interface_font)
		label.add_theme_font_size_override("font_size", 24)
		label.add_theme_color_override("font_color", Color("#493a25"))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture = TextureRect.new()
	panel.add_child(picture)
	picture.position = Vector2(772, 28)
	picture.size = Vector2(100, 76)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func give_hint(position_index: int, attempt: int, movement: Dictionary) -> void:
	hint_count += 1
	hint_position = position_index
	var person := (hint_count - 1) % 3
	name_label.text = ["Wellington", "Gabriel", "Garra Rosa"][person] + " · " + tr("GYM_HINT_TITLE")
	avatar.change_skin([1, 3, 5][person])
	avatar.change_hair([2, 3, 4][person])
	advice.text = tr("GYM_SUBTLE_HINT") % (position_index + 1)
	picture.texture = load("res://assets/ui/return_card.svg") if attempt == 1 else load(str(movement.image))
	show()

func dismiss() -> void:
	hide()
