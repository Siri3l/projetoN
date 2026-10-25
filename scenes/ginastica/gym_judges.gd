extends Control

const PLAYER_SCENE := preload("res://character/player.tscn")
var judges: Array[Node2D] = []
var reactions: Array[Label] = []
var reaction_count := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var local_theme: Theme = preload("res://tema_principal.tres").duplicate()
	local_theme.default_font_size = 22
	local_theme.set_color("font_color", "Label", Color("#26374b"))
	theme = local_theme
	var names := ["Wellington", "Gabriel", "Garra Rosa"]
	for i in range(3):
		var panel := Panel.new()
		add_child(panel)
		panel.position = Vector2(112 + i * 312, 24)
		panel.size = Vector2(304, 210)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#fff6e6")
		style.set_corner_radius_all(20)
		style.set_border_width_all(4)
		style.border_color = Color("#70bf9b")
		panel.add_theme_stylebox_override("panel", style)
		var avatar := PLAYER_SCENE.instantiate()
		panel.add_child(avatar)
		avatar.position = Vector2(16, 90)
		avatar.scale = Vector2(.17, .17)
		avatar.change_skin([1, 3, 5][i])
		avatar.change_hair([2, 3, 4][i])
		avatar.set_hair_color([0, 2, 10][i])
		avatar.set_clothing_color("shirt", [1, 0, 4][i])
		judges.append(avatar)
		var name_label := Label.new()
		panel.add_child(name_label)
		name_label.position = Vector2(12, 8)
		name_label.size = Vector2(280, 30)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.text = names[i]
		var star := TextureRect.new()
		panel.add_child(star)
		star.position = Vector2(166, 50)
		star.size = Vector2(72, 72)
		star.texture = preload("res://assets/ui/star.svg")
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var reaction := Label.new()
		panel.add_child(reaction)
		reaction.position = Vector2(112, 110)
		reaction.size = Vector2(184, 90)
		reaction.add_theme_font_size_override("font_size", 16)
		reaction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		reaction.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		reaction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		reaction.text = ["GYM_JUDGE_BRAVO", "GYM_JUDGE_GREAT", "GYM_JUDGE_STAR"][i]
		reactions.append(reaction)
	hide()


func react() -> void:
	UISounds.play_feedback(true)
	Accessibility.announce("GYM_JUDGE_GREAT")
	reaction_count += 1
	modulate.a = 0
	show()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, .25)
	await tween.finished
	if not Accessibility.options.reduced_motion:
		for judge in judges:
			judge.play_movement("celebracao")
	await get_tree().create_timer(2.8).timeout
	tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, .25)
	await tween.finished
	hide()
