extends Control

const ART := preload("res://scripts/ui/svg_art.gd")

signal movement_presented(movement_id: String)
const PLAYER_SCENE := preload("res://scenes/character/player.tscn")
var athlete: Node2D
var movement_label: Label
var progress_label: Label
var played_movements: Array[String] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	ART.place(self, preload("res://assets/environments/gymnastics/performance_floor.svg"), Rect2(0, 0, 1152, 720))
	var local_theme: Theme = preload("res://assets/ui/theme/interface.tres").duplicate()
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


func present(sequence: Array[String], movements: Dictionary, speak_movement: Callable) -> void:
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
		var voice_end := get_tree().create_timer(float(speak_movement.call(movement_id)) + .08)
		movement_presented.emit(movement_id)
		if Accessibility.options.reduced_motion:
			await get_tree().create_timer(1.4).timeout
		else:
			await athlete.play_movement(movement_id)
			await get_tree().create_timer(.25).timeout
		if voice_end.time_left > 0.0:
			await voice_end.timeout
	await get_tree().create_timer(.35).timeout
	fade = create_tween()
	fade.tween_property(self, "modulate:a", 0.0, .01 if Accessibility.options.reduced_motion else .25)
	await fade.finished
	hide()
