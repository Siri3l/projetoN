extends Control

func _ready() -> void:
	var editor := preload("res://scenes/character/kids_customization.gd").new()
	editor.name = "KidsCustomization"
	add_child(editor)
