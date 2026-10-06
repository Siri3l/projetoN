extends Control

func organize_hand():
	var cards = $Hand.get_children()

	var spacing := 20.0
	var start_x := 50.0

	for i in cards.size():
		var card = cards[i]

		if card.locked:
			continue

		card.position = Vector2(
			start_x + i * (card.size.x + spacing),
			0
		)
