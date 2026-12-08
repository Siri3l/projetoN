extends RefCounted

const LOOK := preload("res://scenes/menu/menu_look.gd")
const ART := preload("res://scripts/ui/svg_art.gd")
const THEME := preload("res://scenes/combat/card_theme.gd")
const CARD := preload("res://scenes/combat/action_card.gd")
const WIDTH := 880

static func install(game: Control, top: HBoxContainer, back: Button) -> void:
	var help := Button.new()
	help.name = "CardRulesButton"
	LOOK.icon_button(help, preload("res://assets/ui/help.svg"), "COMBAT_CARD_RULES", Vector2(72, 64), Color("#fff0c9"))
	top.add_child(help)
	top.move_child(help, back.get_index())
	help.pressed.connect(_open.bind(game, help))

static func _open(game: Control, help: Button) -> void:
	var actions: Array = game.rps_actions if game.current_enemy_index == game.BOSS_INDEX else game.actions
	var popup := PopupPanel.new()
	popup.name = "CardRules"
	var frame := LOOK.box(LOOK.PAPER, 24)
	frame.set_content_margin_all(0)
	popup.add_theme_stylebox_override("panel", frame)
	game.add_child(popup)
	var content := Control.new()
	popup.add_child(content)
	LOOK.label(content, "COMBAT_HELP_PICK", Rect2(162, 12, 556, 58), 30)
	var close := Button.new()
	content.add_child(close)
	LOOK.icon_button(close, preload("res://assets/ui/menu_close.svg"), "COMBAT_CLOSE_RULES", Vector2(82, 64))
	close.position = Vector2(780, 12)
	close.pressed.connect(popup.hide)
	popup.popup_hide.connect(func():
		popup.queue_free()
		help.grab_focus())
	var example := Control.new()
	example.name = "Example"
	content.add_child(example)
	var choices: Array[Button] = []
	for i in actions.size():
		var action: String = actions[i]
		var card := _move(content, action, Rect2((WIDTH - actions.size() * 156 + 12) / 2.0 + i * 156, 83, 144, 146))
		card.toggle_mode = true
		choices.append(card)
		card.pressed.connect(_show_example.bind(game, actions, choices, example, i))
	popup.popup_centered(Vector2i(WIDTH, 570))
	_show_example(game, actions, choices, example, maxi(0, actions.find(game.planned_enemy_action)))
	close.grab_focus()
	UISounds.connect_buttons(content)

static func _show_example(game: Control, actions: Array, choices: Array[Button], example: Control, index: int) -> void:
	for child in example.get_children():
		example.remove_child(child)
		child.queue_free()
	for i in choices.size():
		choices[i].set_pressed_no_signal(i == index)
	var target: String = actions[index]
	var winners := actions.filter(func(move: String) -> bool: return game.check_result(move, target) == "vitoria")
	LOOK.label(example, "COMBAT_HELP_WINNERS", Rect2(55, 269, 364, 42), 27)
	LOOK.label(example, "COMBAT_OPPONENT", Rect2(549, 269, 268, 42), 27)
	for i in winners.size():
		var bounds := Rect2(60 + i * 181 + (90 if winners.size() == 1 else 0), 322, 170, 195)
		var winner := _move(example, winners[i], bounds)
		winner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		winner.focus_mode = Control.FOCUS_NONE
		ART.place(winner, preload("res://assets/ui/star.svg"), Rect2(122, -12, 54, 54))
	var opponent := _move(example, target, Rect2(596, 322, 170, 195))
	opponent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	opponent.focus_mode = Control.FOCUS_NONE
	ART.place(example, preload("res://assets/ui/next.svg"), Rect2(440, 377, 105, 78))

static func _move(parent: Control, action: String, bounds: Rect2) -> Button:
	var button := Button.new()
	parent.add_child(button)
	var accent: Color = CARD.COLORS[action]
	LOOK.icon_button(button, load(THEME.texture_path(action)), THEME.title(action), bounds.size, accent.lightened(.65))
	button.position = bounds.position
	button.add_theme_constant_override("icon_max_width", int(bounds.size.x - 25))
	button.add_theme_stylebox_override("pressed", LOOK.box(accent.lightened(.35), 18, Color("#30465a"), 6))
	return button
