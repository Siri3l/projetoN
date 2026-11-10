extends Control

const SHAPES = preload("res://scripts/ui_shapes.gd")

var elapsed := 0.0
var duration := 6.0
var transitioning := false
var avatar: Node2D
var confetti: Array[Dictionary] = []
var sound: AudioStreamPlayer

func _ready() -> void:
	Accessibility.caption.text = ""
	var title := _label("GYM_AWARD_TITLE", Rect2(100, 32, 952, 68), 44)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label("GYM_AWARD_FINISHED", Rect2(100, 104, 952, 48), 28).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avatar = _athlete(Vector2(480, 245), .36)
	CharacterData.apply_to_player(avatar)
	var medal := Sprite2D.new()
	medal.texture = load("res://assets/ui/medal.svg")
	medal.position = Vector2(14, 86)
	medal.scale = Vector2(.72, .72)
	avatar.get_node("Skeleton2D/Body").add_child(medal)
	var left := _athlete(Vector2(250, 337), .29)
	left.change_skin(3)
	left.change_hair(3)
	left.set_clothing_color("shirt", 5)
	var right := _athlete(Vector2(740, 355), .29)
	right.change_skin(5)
	right.change_hair(5)
	right.set_clothing_color("shirt", 4)
	for item in [["2", Rect2(226, 546, 222, 62)], ["1", Rect2(448, 515, 256, 84)], ["3", Rect2(704, 555, 222, 62)]]:
		_label(item[0], item[1], 56).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var next := Button.new()
	next.name = "ContinueButton"
	next.text = "GYM_AWARD_CONTINUE"
	next.position = Vector2(824, 654)
	next.size = Vector2(280, 52)
	next.pressed.connect(finish)
	add_child(next)
	sound = AudioStreamPlayer.new()
	sound.stream = preload("res://audio/ui/level_up.ogg")
	sound.bus = "SFX"
	sound.volume_db = -8
	add_child(sound)
	sound.play()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2064
	for i in range(64):
		confetti.append({"position": Vector2(rng.randf_range(24, 1128), rng.randf_range(-700, 0)), "speed": rng.randf_range(80, 150), "rotation": rng.randf_range(0, TAU), "color": [Color("#f2c85c"), Color("#dd7fa7"), Color("#65b8af"), Color("#9085cc"), Color("#6dacce")][i % 5]})
	if not Accessibility.options.reduced_motion:
		avatar.play_movement("celebracao")
	Accessibility.changed.connect(_accessibility_changed)
	UISounds.connect_buttons(self)

func _athlete(position_: Vector2, scale_: float) -> Node2D:
	var person = preload("res://character/player.tscn").instantiate()
	add_child(person)
	person.position = position_
	person.scale = Vector2.ONE * scale_
	return person

func _label(key: String, rect: Rect2, font_size: int) -> Label:
	var label := Label.new()
	label.text = key
	label.position = rect.position
	label.size = rect.size
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#294556"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1152, 720), Color("#edf4f0"))
	draw_rect(Rect2(0, 166, 1152, 280), Color("#d8e8e7"))
	for i in range(24):
		draw_texture_rect(SHAPES.DISK, Rect2(14 + i * 48, 193, 20, 20), false, Color("#b2cbce"))
	draw_rect(Rect2(150, 636, 852, 12), Color("#66818a"))
	draw_rect(Rect2(226, 530, 222, 106), Color("#c8d4de"))
	draw_rect(Rect2(448, 485, 256, 151), Color("#f2cf70"))
	draw_rect(Rect2(704, 548, 222, 88), Color("#d6aa83"))
	if not Accessibility.options.reduced_motion:
		for i in confetti.size():
			var piece := confetti[i]
			draw_set_transform(piece.position, piece.rotation)
			draw_texture_rect([SHAPES.SQUARE, SHAPES.TRIANGLE, SHAPES.PENTAGON][i % 3], Rect2(-5, -7, 10, 14), false, piece.color)
		draw_set_transform(Vector2.ZERO)

func _process(delta: float) -> void:
	elapsed += delta
	if not Accessibility.options.reduced_motion:
		for piece in confetti:
			piece.position.y += piece.speed * delta
			piece.rotation += delta
	queue_redraw()
	if elapsed >= duration:
		finish()

func _accessibility_changed() -> void:
	if Accessibility.options.reduced_motion:
		avatar.reset_pose()
	queue_redraw()

func finish() -> void:
	if transitioning:
		return
	transitioning = true
	get_tree().change_scene_to_file("res://scenes/victory_screen.tscn")

func _exit_tree() -> void:
	if is_instance_valid(sound):
		sound.stop()
		sound.stream = null
