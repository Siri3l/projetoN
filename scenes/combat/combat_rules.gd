extends RefCounted

const LOOK = preload("res://scenes/menu/menu_look.gd")
const THEME = preload("res://scenes/combat/card_theme.gd")
const CARD = preload("res://scenes/combat/action_card.gd")
const WIDTH := 692
const ROW_HEIGHT := 101


static func install(game: Control, top: HBoxContainer, back: Button) -> void:
	var help := Button.new()
	help.name = "CardRulesButton"
	help.icon = preload("res://assets/ui/help.svg")
	help.expand_icon = true
	help.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_constant_override("icon_max_width", 40)
	help.tooltip_text = "COMBAT_CARD_RULES"
	help.custom_minimum_size = Vector2(64, 64)
	LOOK.button(help, Color("#fff0c9"), 32)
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
	var title := LOOK.label(content, "COMBAT_CARD_RULES", Rect2(72, 12, 548, 46), 30)
	title.add_theme_font_override("font", Accessibility.interface_font)
	var close := Button.new()
	content.add_child(close)
	LOOK.close_button(close, "COMBAT_CLOSE_RULES")
	close.position = Vector2(WIDTH - close.size.x - 10, 9)
	close.pressed.connect(popup.hide)
	popup.popup_hide.connect(func():
		popup.queue_free()
		help.grab_focus())
	for i in range(actions.size()):
		var action: String = actions[i]
		var y := 82 + i * ROW_HEIGHT
		_move(content, action, Vector2(30, y))
		var beats := LOOK.label(content, "COMBAT_CARD_BEATS", Rect2(212, y, 86, 91), 22)
		beats.add_theme_font_override("font", Accessibility.interface_font)
		var x := 302
		for target: String in actions:
			if game.check_result(action, target) == "vitoria":
				_move(content, target, Vector2(x, y))
				x += 182
	popup.popup_centered(Vector2i(WIDTH, 92 + ROW_HEIGHT * actions.size()))
	close.grab_focus()


static func _move(content: Control, action: String, position: Vector2) -> void:
	var tile := Panel.new()
	tile.position = position
	tile.size = Vector2(172, 92)
	var accent: Color = CARD.COLORS[action]
	var frame := LOOK.box(accent.lightened(.65), 14)
	frame.border_color = accent.darkened(.26)
	frame.border_width = 2
	tile.add_theme_stylebox_override("panel", frame)
	content.add_child(tile)
	var picture := TextureRect.new()
	picture.texture = load(THEME.texture_path(action))
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.position = Vector2(52, 3)
	picture.size = Vector2(68, 61)
	tile.add_child(picture)
	var caption := LOOK.label(tile, THEME.title(action), Rect2(4, 62, 164, 26), 20)
	caption.add_theme_font_override("font", Accessibility.interface_font)
