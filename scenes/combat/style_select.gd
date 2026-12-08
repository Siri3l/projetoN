extends Control

const LOOK = preload("res://scenes/menu/menu_look.gd")

func _ready() -> void:
	var canvas := LOOK.canvas(self)
	LOOK.label(canvas, "COMBAT_PICK_STYLE", Rect2(176, 84, 800, 76), 44)
	for i in range(2):
		var id: String = ["jiujitsu", "capoeira"][i]
		var button := Button.new()
		button.name = id.capitalize()
		button.position = Vector2(116 + i * 488, 208)
		button.size = Vector2(432, 336)
		LOOK.button(button, Color("#dceee7") if i == 0 else Color("#fff0c9"), 28)
		canvas.add_child(button)
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.texture = load("res://assets/combat/styles/%s/%s.svg" % [id, "agarre" if i == 0 else "chute"])
		icon.position = Vector2(110, 24)
		icon.size = Vector2(212, 212)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(icon)
		LOOK.label(button, "COMBAT_STYLE_" + id.to_upper(), Rect2(20, 254, 392, 60), 38)
		button.pressed.connect(_select.bind(id))
		button.set_meta("spoken_label", "COMBAT_STYLE_" + id.to_upper())
	var back := Button.new()
	back.text = "KEY_BACK"
	back.position = Vector2(490, 586)
	LOOK.icon_button(back, preload("res://assets/ui/mode_back.svg"), "KEY_BACK", Vector2(172, 92))
	canvas.add_child(back)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu/minigame_select.tscn"))
	UISounds.connect_buttons(self)

func _select(style: String) -> void:
	GameData.combat_style = style
	get_tree().change_scene_to_file("res://scenes/combat/fighter_select.tscn")
