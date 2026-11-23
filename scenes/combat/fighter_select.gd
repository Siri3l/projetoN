extends Control

const LOOK = preload("res://scenes/menu/menu_look.gd")
const ROSTER = preload("res://scenes/combat/enemy_roster.gd")
const ART = preload("res://scenes/combat/avatar_art.gd")
var selected := -1
var choices: Dictionary = {}
var custom_preview: Node2D
var fighter_preview: TextureRect
var fighter_name: Label
var unlock_message: Label

func _ready() -> void:
	var canvas := LOOK.canvas(self)
	LOOK.label(canvas, "COMBAT_PICK_FIGHTER", Rect2(32, 56, 1088, 70), 40)
	var preview := Panel.new()
	preview.position = Vector2(702, 148)
	preview.size = Vector2(416, 428)
	preview.add_theme_stylebox_override("panel", LOOK.box(Color("#e7f3ee")))
	canvas.add_child(preview)
	fighter_name = LOOK.label(preview, "", Rect2(8, 18, 400, 52), 25)
	custom_preview = preload("res://scenes/character/player.tscn").instantiate()
	preview.add_child(custom_preview)
	custom_preview.position = Vector2(113, 179)
	custom_preview.scale = Vector2(.34, .34)
	ART.dress(custom_preview)
	fighter_preview = _picture(preview, Rect2(38, 84, 340, 316))
	var ids: Array[int] = [-1]
	ids.append_array(ROSTER.active_indices())
	for i in range(ids.size()):
		var index := ids[i]
		var tile := _button(canvas, "", Rect2(32 + (i % 3) * 218, 148 + int(i / 3.0) * 146, 206, 136), _fighter_key(index))
		tile.name = "Fighter_%d" % index
		var picture := _picture(tile, Rect2(52, 5, 102, 84))
		if index == -1:
			ART.attach(picture, "soco")
		else:
			picture.texture = ART.fighter_texture(index)
		var caption_size := 13 if index == ROSTER.BOSS_INDEX else 16
		var caption := LOOK.label(tile, _fighter_key(index), Rect2(7, 89, 192, 44), caption_size)
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		caption.clip_text = true
		caption.size = Vector2(192, 44)
		if index >= 0:
			picture.name = "Portrait"
			var lock := _picture(tile, Rect2(78, 23, 50, 50))
			lock.name = "Lock"
			lock.texture = preload("res://assets/ui/fighter_lock.svg")
		tile.pressed.connect(_select.bind(index))
		tile.mouse_entered.connect(_preview.bind(index))
		tile.mouse_exited.connect(func(): _preview(selected))
		tile.focus_entered.connect(_preview.bind(index))
		tile.focus_exited.connect(func(): _preview(selected))
		choices[index] = tile
	var back := _button(canvas, "KEY_BACK", Rect2(32, 620, 240, 64), "KEY_BACK")
	LOOK.exit_button(back)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/combat/style_select.tscn"))
	var fight := _button(canvas, "COMBAT_FIGHT", Rect2(744, 620, 332, 64), "COMBAT_FIGHT")
	LOOK.button(fight, Color("#f5ce71"))
	fight.pressed.connect(_start)
	unlock_message = LOOK.label(canvas, "COMBAT_CHEAT_ACTIVE", Rect2(308, 624, 412, 56), 21)
	unlock_message.visible = GameData.unlock_cheat
	GameData.fighter_unlock_changed.connect(_refresh_choices)
	_select(-1)
	choices[-1].grab_focus()
	UISounds.connect_buttons(self)

func _fighter_key(index: int) -> String:
	return "COMBAT_CUSTOM_FIGHTER" if index < 0 else ROSTER.entry(index, GameData.combat_style).name

func _preview(index: int) -> void:
	fighter_name.text = _fighter_key(index)
	custom_preview.visible = index < 0
	fighter_preview.visible = index >= 0
	if index >= 0:
		fighter_preview.texture = ART.fighter_texture(index)

func _select(index: int) -> void:
	if not GameData.is_fighter_unlocked(index):
		return
	selected = index
	_refresh_choices()
	_preview(index)

func _refresh_choices() -> void:
	unlock_message.visible = GameData.unlock_cheat
	for id in choices:
		var tile: Button = choices[id]
		var unlocked := GameData.is_fighter_unlocked(id)
		tile.disabled = not unlocked
		var color := Color("#8ed0b3") if id == selected else Color("#f5eee1")
		LOOK.button(tile, color, 18)
		tile.add_theme_stylebox_override("disabled", LOOK.box(Color("#e8e5e0"), 18))
		if id >= 0:
			tile.get_node("Lock").visible = not unlocked
			tile.get_node("Portrait").modulate.a = 1.0 if unlocked else 0.26
		var hint := "COMBAT_LOCKED_BOSS" if id == ROSTER.BOSS_INDEX else "COMBAT_LOCKED_FIGHTER"
		tile.tooltip_text = _fighter_key(id) if unlocked else hint

func _start() -> void:
	if not GameData.is_fighter_unlocked(selected):
		return
	GameData.combat_fighter = selected
	GameData.reset_combat_run()
	get_tree().change_scene_to_file("res://scenes/combate_minigame.tscn")

func _picture(parent: Control, bounds: Rect2) -> TextureRect:
	var picture := TextureRect.new()
	picture.position = bounds.position
	picture.size = bounds.size
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(picture)
	return picture

func _button(parent: Control, title: String, bounds: Rect2, tip: String) -> Button:
	var button := Button.new()
	button.text = title
	button.tooltip_text = tip
	button.position = bounds.position
	button.size = bounds.size
	parent.add_child(button)
	return button
