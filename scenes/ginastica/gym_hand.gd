extends Control

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("type") == "gym_card" and is_instance_valid(data.get("card")) and get_tree().current_scene.can_play

func _drop_data(_position: Vector2, data: Variant) -> void:
	if data.card.locked:
		data.card.remove_from_slot()
