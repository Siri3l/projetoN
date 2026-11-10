extends Control

const SHAPES = preload("res://scripts/ui_shapes.gd")

signal movement_presented(movement_id: String)
const PLAYER_SCENE := preload("res://character/player.tscn")
var athlete: Node2D
var movement_label: Label
var progress_label: Label
var played_movements: Array[String] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var local_theme: Theme = preload("res://tema_principal.tres").duplicate()
	local_theme.default_font_size = 28
	local_theme.set_color("font_color", "Label", Color("#26374b"))
	theme = local_theme
	var title := Label.new()
	add_child(title)
	title.position = Vector2(32, 16)
	title.size = Vector2(1088, 52)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.text = "GYM_PERFORMANCE_TITLE"
	title.add_theme_font_size_override("font_size", 36)
	movement_label = Label.new()
	add_child(movement_label)
	movement_label.position = Vector2(100, 78)
	movement_label.size = Vector2(952, 44)
	movement_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress_label = Label.new()
	add_child(progress_label)
	progress_label.position = Vector2(476, 660)
	progress_label.size = Vector2(200, 44)
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	athlete = PLAYER_SCENE.instantiate()
	athlete.name = "Athlete"
	add_child(athlete)
	athlete.position = Vector2(458, 313)
	athlete.scale = Vector2(.44, .44)
	CharacterData.apply_to_player(athlete)
	hide()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(1152, 720)), Color("#f5eddd"))
	draw_rect(Rect2(0, 135, 1152, 100), Color("#c9dfe5"))
	for i in range(12):
		draw_texture_rect(SHAPES.DISK, Rect2(36 + i * 96, 170, 24, 24), false, Color("#9dbfc9"))
	var floor_points := PackedVector2Array([Vector2(240, 250), Vector2(912, 250), Vector2(1080, 650), Vector2(72, 650)])
	draw_colored_polygon(floor_points, Color("#71bdb3"))
	var outline := floor_points.duplicate()
	outline.append(floor_points[0])
	draw_polyline(outline, Color("#2d777d"), 8, true)
	var inner := PackedVector2Array([Vector2(265, 275), Vector2(887, 275), Vector2(1030, 623), Vector2(122, 623), Vector2(265, 275)])
	draw_polyline(inner, Color("#fff1cc"), 5, true)
	draw_texture_rect(SHAPES.DISK, Rect2(476, 581, 200, 44), false, Color(0.1, .25, .3, .16))


func present(sequence: Array[String], movements: Dictionary) -> void:
	played_movements.clear()
	CharacterData.apply_to_player(athlete)
	modulate.a = 0
	show()
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 1.0, .01 if Accessibility.options.reduced_motion else .25)
	await fade.finished
	for i in range(sequence.size()):
		var movement_id: String = sequence[i]
		movement_label.text = str(movements[movement_id]["name"])
		progress_label.text = "%d / %d" % [i + 1, sequence.size()]
		played_movements.append(movement_id)
		movement_presented.emit(movement_id)
		if Accessibility.options.reduced_motion:
			await get_tree().create_timer(1.4).timeout
		else:
			await athlete.play_movement(movement_id)
			await get_tree().create_timer(.25).timeout
	await get_tree().create_timer(.35).timeout
	fade = create_tween()
	fade.tween_property(self, "modulate:a", 0.0, .01 if Accessibility.options.reduced_motion else .25)
	await fade.finished
	hide()

