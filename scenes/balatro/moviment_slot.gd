extends Panel

var occupied := false
var card = null

func receive_card(new_card):
	if occupied:
		print("[Slot]", name, "já está ocupado.")
		return false

	card = new_card
	occupied = true

	print("[Slot]", name, "recebeu", new_card.name)

	return true

func remove_card():
	card = null
	occupied = false
	print("[Slot]", name, "liberado.")
