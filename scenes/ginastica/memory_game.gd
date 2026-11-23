extends Control

const LOOK := preload("res://scenes/menu/menu_look.gd")
const ART := preload("res://scripts/svg_art.gd")
const MOVEMENTS := preload("res://scenes/ginastica/movements.gd").CARDS
const BACK := preload("res://assets/ui/mode_back.svg")
const CARD_BACK := preload("res://assets/ui/star.svg")
const CHECK := preload("res://assets/ui/theme/confirm.svg")
const BACK_COLOR := Color("#c9e4e6")
const FLIP_HALF_TIME := .14

var canvas: Control
var board: Control
var progress: Label
var movement_order: Array
var pair_count := 3
var matched := 0
var first_card: Button
var locked := false

func _ready() -> void:
	canvas = LOOK.canvas(self)
	LOOK.label(canvas, "GYM_MEMORY", Rect2(186, 16, 780, 60), 38)
	ART.place(canvas, preload("res://assets/ui/mode_memory.svg"), Rect2(897, 14, 116, 72))
	progress = LOOK.label(canvas, "", Rect2(465, 75, 222, 40), 30)
	var back := Button.new()
	back.name = "BackButton"
	canvas.add_child(back)
	LOOK.icon_button(back, BACK, "KEY_BACK", Vector2(128, 82))
	back.position = Vector2(28, 18)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/ginastica/mode_select.tscn"))
	board = Control.new()
	board.name = "Cards"
	canvas.add_child(board)
	movement_order = MOVEMENTS.keys()
	movement_order.shuffle()
	_start_round()

func _start_round() -> void:
	_clear_board()
	locked = false
	matched = 0
	_update_progress()
	var deck: Array = movement_order.slice(0, pair_count)
	deck.append_array(deck.duplicate())
	deck.shuffle()
	var columns: int = {6: 3, 8: 4, 12: 6, 16: 4, 18: 6}.get(deck.size(), 5)
	var rows := ceili(float(deck.size()) / columns)
	var tile := Vector2(150, minf(184, floorf((532 - (rows - 1) * 12.0) / rows)))
	var origin := Vector2((1152 - (columns * (tile.x + 12) - 12)) / 2.0, 120 + (540 - (rows * (tile.y + 12) - 12)) / 2.0)
	for i in deck.size():
		var card := Button.new()
		card.set_meta("movement_id", deck[i])
		board.add_child(card)
		LOOK.icon_button(card, CARD_BACK, "GYM_MEMORY_TURN", tile, BACK_COLOR)
		card.position = origin + Vector2((i % columns) * (tile.x + 12), floori(float(i) / columns) * (tile.y + 12))
		card.pivot_offset = card.size / 2.0
		card.pressed.connect(_flip.bind(card))
	board.get_child(0).grab_focus()
	UISounds.connect_buttons(board)

func _flip(card: Button) -> void:
	if locked or card.disabled or card == first_card:
		return
	locked = true
	var previous := first_card
	if previous == null:
		first_card = card
	await _turn_cards([card], true)
	if previous == null:
		locked = false
		return
	first_card = null
	if previous.get_meta("movement_id") == card.get_meta("movement_id"):
		for pair_card: Button in [previous, card]:
			pair_card.disabled = true
			pair_card.add_theme_stylebox_override("disabled", LOOK.box(Color("#d9f0df"), 18, Color("#36785c")))
			pair_card.add_theme_color_override("icon_disabled_color", Color.WHITE)
			var check := ART.place(pair_card, CHECK, Rect2(pair_card.size.x - 37, 8, 28, 28))
			check.self_modulate = Color("#36785c")
		matched += 1
		_update_progress()
		UISounds.play_feedback(true)
		if matched == pair_count:
			await get_tree().create_timer(.8).timeout
			if pair_count == MOVEMENTS.size():
				_finish()
			else:
				pair_count += 1
				_start_round()
			return
	else:
		UISounds.play_feedback(false)
		await get_tree().create_timer(1.05).timeout
		await _turn_cards([previous, card], false)
	locked = false

func _turn_cards(cards: Array[Button], face_up: bool) -> void:
	if not Accessibility.options.reduced_motion:
		var fold := create_tween().set_parallel()
		for card in cards:
			fold.tween_property(card, "scale:x", .025, FLIP_HALF_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		await fold.finished
	for card in cards:
		var id: String = card.get_meta("movement_id")
		card.icon = load(MOVEMENTS[id].image) if face_up else CARD_BACK
		card.add_theme_constant_override("icon_max_width", int(minf(card.size.x, card.size.y) - 22))
		LOOK.button(card, LOOK.PAPER if face_up else BACK_COLOR)
	if not Accessibility.options.reduced_motion:
		var unfold := create_tween().set_parallel()
		for card in cards:
			unfold.tween_property(card, "scale:x", 1.0, FLIP_HALF_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await unfold.finished
	else:
		for card in cards:
			card.scale.x = 1.0

func _update_progress() -> void:
	progress.text = "%d / %d" % [matched, pair_count]

func _clear_board() -> void:
	first_card = null
	for card in board.get_children():
		board.remove_child(card)
		card.queue_free()

func _finish() -> void:
	_clear_board()
	ART.place(board, preload("res://assets/ui/medal.svg"), Rect2(446, 158, 260, 260))
	var again := Button.new()
	board.add_child(again)
	LOOK.icon_button(again, preload("res://assets/ui/replay.svg"), "GYM_MEMORY_AGAIN", Vector2(160, 94), Color("#d9f0df"))
	again.position = Vector2(496, 493)
	again.pressed.connect(func():
		pair_count = 3
		movement_order.shuffle()
		_start_round())
	again.grab_focus()
	UISounds.connect_buttons(board)

