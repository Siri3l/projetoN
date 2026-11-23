extends Panel

var occupied := false
var card = null

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("type") == "gym_card" and is_instance_valid(data.get("card")) and get_tree().current_scene.can_play

func _drop_data(_position: Vector2, data: Variant) -> void:
	get_tree().current_scene.move_card(data.card, self)

func receive_card(new_card):
	if occupied:
		print("[Slot]", name, "já está ocupado.")
		return false

	clear_feedback()

	card = new_card
	occupied = true
	self_modulate.a = 0.0
	$Number.hide()

	print("[Slot]", name, "recebeu", new_card.name)
	return true

func remove_card():
	clear_feedback()
	card = null
	occupied = false
	self_modulate.a = 1.0
	$Number.show()
	print("[Slot]", name, "liberado.")
func show_feedback(correct: bool):
	if is_instance_valid(card):
		card.show_feedback(correct)
	if correct:
		modulate = Color.WHITE
		print("[Slot]", name, "CORRETO")
	else:
		modulate = Color.WHITE
		print("[Slot]", name, "ERRADO")
func clear_feedback():
	modulate = Color.WHITE
	if is_instance_valid(card):
		card.clear_feedback()
