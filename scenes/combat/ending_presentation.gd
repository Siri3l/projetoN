extends Control

var avatar: Node2D

func build(screen: Control, won: bool) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var background := ColorRect.new()
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = Color("#fff6e6")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := Panel.new()
	add_child(panel)
	panel.position = Vector2(48, 96)
	panel.size = Vector2(324, 528)
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("#dcefe3") if won else Color("#f0e5db")
	surface.set_corner_radius_all(28)
	panel.add_theme_stylebox_override("panel", surface)
	avatar = preload("res://character/player.tscn").instantiate()
	panel.add_child(avatar)
	avatar.position = Vector2(38, 200)
	avatar.scale = Vector2(.4, .4)
	CharacterData.apply_to_player(avatar)
	var emblem := TextureRect.new()
	panel.add_child(emblem)
	emblem.position = Vector2(128, 20)
	emblem.size = Vector2(68, 68)
	emblem.texture = load("res://assets/combat/%s.svg" % ("trophy" if won else "retry"))
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := screen.get_node("Title") as Label
	place(title, Rect2(412, 100, 692, 144))
	title.text = "COMBAT_END_VICTORY" if won else "COMBAT_END_DEFEAT"
	title.add_theme_color_override("font_color", Color("#26374b"))
	title.add_theme_font_size_override("font_size", 32)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var detail := Label.new()
	screen.add_child(detail)
	place(detail, Rect2(412, 254, 692, 100))
	detail.text = "COMBAT_END_CELEBRATE" if won else "COMBAT_DEFEAT_ENCOURAGE"
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 22)
	detail.add_theme_color_override("font_color", Color("#26374b"))
	var score := Label.new()
	score.name = "ProgressScore"
	screen.add_child(score)
	place(score, Rect2(412, 364, 692, 62))
	var roster = preload("res://scenes/combat/enemy_roster.gd")
	var active: Array[int] = roster.active_indices()
	var beaten := 0
	for index in active:
		if roster.ENEMIES[index].id in GameData.combat_defeated_ids:
			beaten += 1
	score.text = tr("COMBAT_PROGRESS_FEEDBACK") % [active.size() if won else beaten, active.size()]
	score.add_theme_font_size_override("font_size", 22)
	score.add_theme_color_override("font_color", Color("#527363"))
	var retry: Button
	if won:
		retry = Button.new()
		retry.name = "ReplayButton"
		screen.add_child(retry)
		retry.text = "COMBAT_PLAY_AGAIN"
		retry.pressed.connect(func():
			GameData.reset_combat_run()
			get_tree().change_scene_to_file("res://scenes/combate_minigame.tscn"))
	else:
		retry = screen.get_node("RetryButton")
	style_button(retry, Rect2(412, 448, 620, 68), Color("#91c8ab"))
	var menu := screen.get_node("MenuButton") as Button
	style_button(menu, Rect2(412, 540, 620, 68), Color("#e2e6e4"))
	for item in [panel, title, detail, score, retry, menu]:
		item.modulate.a = 0
		var entrance := create_tween()
		entrance.tween_property(item, "modulate:a", 1.0, .35)
	var sound := AudioStreamPlayer.new()
	add_child(sound)
	sound.bus = "SFX"
	sound.volume_db = -12
	sound.stream = preload("res://audio/ui/UI SFX_FEEDBACK_Positive.ogg") if won else preload("res://audio/ui/UI SFX_FEEDBACK_Negative.ogg")
	sound.play()
	if won:
		avatar.play_movement("celebracao")
		_confetti()
	else:
		var neutral: Array = [0, 0, 0, 0, 0, 0, 0]
		var bow: Array = [.15, .1, -.1, 0, 0, 0, 10]
		var tween := create_tween()
		tween.tween_method(avatar._blend_pose.bind(neutral, bow, "ending"), 0.0, 1.0, .4)
		tween.tween_interval(.5)
		tween.tween_method(avatar._blend_pose.bind(bow, neutral, "ending"), 0.0, 1.0, .5)
	UISounds.connect_buttons(screen)


func place(node: Control, bounds: Rect2) -> void:
	node.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	node.position = bounds.position
	node.size = bounds.size


func style_button(button: Button, bounds: Rect2, color: Color) -> void:
	place(button, bounds)
	button.add_theme_font_size_override("font_size", 24)
	button.add_theme_color_override("font_color", Color("#26374b"))
	button.add_theme_color_override("font_hover_color", Color("#26374b"))
	button.add_theme_color_override("font_pressed_color", Color("#26374b"))
	button.add_theme_color_override("font_focus_color", Color("#26374b"))
	button.add_theme_color_override("font_hover_pressed_color", Color("#26374b"))
	button.add_theme_color_override("font_disabled_color", Color("#26374b"))
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = color.lightened(.08) if state == "hover" else (color.darkened(.08) if state == "pressed" else color)
		style.set_corner_radius_all(18)
		button.add_theme_stylebox_override(state, style)


func _confetti() -> void:
	for i in range(16):
		var confetti := Polygon2D.new()
		add_child(confetti)
		confetti.polygon = PackedVector2Array([Vector2(-5, -8), Vector2(5, -8), Vector2(5, 8), Vector2(-5, 8)])
		confetti.position = Vector2(90 + i * 62, 30 + (i % 3) * 20)
		confetti.color = [Color("#80bb9f"), Color("#edcb78"), Color("#b6a1d0")][i % 3]
		var tween := create_tween().set_parallel()
		tween.tween_property(confetti, "position:y", 490 + (i % 4) * 28, 2.0 + (i % 3) * .2)
		tween.tween_property(confetti, "rotation", (i % 2 * 2 - 1) * 3.0, 2.0)
		tween.tween_property(confetti, "modulate:a", 0.0, 2.2)
		tween.chain().tween_callback(confetti.queue_free)
