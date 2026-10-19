extends Control

func _on_video_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://menu/video_settings.tscn"
	)

func _on_audio_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://menu/audio_settings.tscn"
	)

func _on_controls_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://menu/controls_settings.tscn"
	)

func _on_language_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://menu/language_settings.tscn"
	)
