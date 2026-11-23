extends Control

var avatar: Node2D

func build(screen: Control, _won: bool) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	DisplayServer.tts_stop()
	Accessibility.caption.hide()
	var look = preload("res://scenes/menu/menu_look.gd")
	var background := preload("res://scenes/menu/menu_backdrop.gd").new()
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := screen.get_node("Title") as Label
	place(title, Rect2(96, 86, 960, 90))
	title.text = "COMBAT_END_DEFEAT"
	title.add_theme_color_override("font_color", look.INK)
	title.add_theme_font_size_override("font_size", 48)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avatar = preload("res://scenes/character/player.tscn").instantiate()
	add_child(avatar)
	avatar.position = Vector2(180, 350)
	avatar.scale = Vector2(.36, .36)
	preload("res://scenes/combat/avatar_art.gd").dress_fighter(avatar)
	var score := Label.new()
	score.name = "ProgressScore"
	screen.add_child(score)
	place(score, Rect2(130, 238, 330, 72))
	var roster = preload("res://scenes/combat/enemy_roster.gd")
	var active: Array[int] = roster.active_indices()
	var beaten := 0
	for index in active:
		if roster.entry(index, GameData.combat_style).id in GameData.combat_defeated_ids:
			beaten += 1
	score.text = tr("COMBAT_PROGRESS_FEEDBACK") % [beaten, active.size()]
	score.add_theme_font_size_override("font_size", 28)
	score.add_theme_color_override("font_color", look.INK)
	score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var retry := screen.get_node("RetryButton") as Button
	place(retry, Rect2(620, 242, 250, 250))
	retry.text = ""
	retry.icon = null
	retry.set_meta("spoken_label", "COMBAT_DEFEAT_RETRY")
	look.button(retry, Color("#91c8ab"), 125)
	var restart := TextureRect.new()
	restart.name = "RestartPicture"
	restart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	restart.texture = preload("res://assets/combat/icons/retry.svg")
	restart.position = Vector2(55, 34)
	restart.size = Vector2(140, 140)
	restart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	restart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	retry.add_child(restart)
	var caption := look.label(retry, "COMBAT_DEFEAT_RETRY", Rect2(20, 180, 210, 44), 22)
	caption.name = "RestartCaption"
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var menu := screen.get_node("MenuButton") as Button
	place(menu, Rect2(565, 540, 360, 76))
	look.icon_button(menu, preload("res://assets/ui/mode_home.svg"), "KEY_BACK_TO_MENU", Vector2(360, 96))
	retry.grab_focus()
	UISounds.connect_buttons(screen)


func place(node: Control, bounds: Rect2) -> void:
	node.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	node.position = bounds.position
	node.size = bounds.size
