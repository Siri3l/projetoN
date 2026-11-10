extends Control

func _ready() -> void:
	var editor := preload("res://character/kids_customization.gd").new()
	editor.name = "KidsCustomization"
	add_child(editor)
