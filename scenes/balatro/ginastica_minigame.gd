extends Control
var sequence := [
	"estrela",
	"cambalhota",
	"salto_dois_pes",
	"giro"
]
var movements := {
	"cambalhota": {
		"name": "Cambalhota para frente",
		"emoji": "🤸"
	},
	"estrela": {
		"name": "Estrela",
		"emoji": "⭐"
	},
	"equilibrio": {
		"name": "Equilíbrio em um pé",
		"emoji": "🧍"
	},
	"giro": {
		"name": "Giro",
		"emoji": "🔄"
	},
	"salto_dois_pes": {
		"name": "Salto com os dois pés",
		"emoji": "🦘"
	},
	"salto_um_pe": {
		"name": "Salto com um pé",
		"emoji": "🦶"
	},
	"ponte": {
		"name": "Ponte",
		"emoji": "🌉"
	},
	"parada_tres_apoios": {
		"name": "Parada de três apoios",
		"emoji": "🙃"
	},
	"rolamento_lateral": {
		"name": "Rolamento lateral",
		"emoji": "🌀"
	},
	"corrida_salto": {
		"name": "Corrida com salto",
		"emoji": "🏃"
	}
}
@export var max_offset: Vector2
@export var smoothing: float = 2.0

@onready var parallax = $Parallax

var card_scene = preload("res://scenes/balatro/card.tscn")
func _ready():
	organize_hand()
func replenish_card(movement_id: String):
	var new_card = card_scene.instantiate()

	new_card.movement_id = movement_id

	$Hand.add_child(new_card)

	organize_hand()

	print("[Minigame] Nova carta criada:", movement_id)
func _process(delta):
	var center: Vector2 = get_viewport_rect().size / 2.0
	var dist: Vector2 = get_global_mouse_position() - center
	var offset: Vector2 = dist / center
	
	var new_pos: Vector2
	
	new_pos.x = lerp(max_offset.x, -max_offset.x, offset.x)
	new_pos.y = lerp(max_offset.y, -max_offset.y, offset.y)
	
	parallax.position.x = lerp(parallax.position.x, new_pos.x, smoothing * delta)
	parallax.position.y = lerp(parallax.position.y, new_pos.y, smoothing * delta)
func organize_hand():
	var cards = $Hand.get_children()
	var available_cards = []

	for card in cards:
		if not card.locked:
			available_cards.append(card)

	var spacing := 20.0
	var total_width := 0.0

	for card in available_cards:
		total_width += card.size.x

	total_width += spacing * max(available_cards.size() - 1, 0)

	var start_x: float = ($Hand.size.x - total_width) / 2.0

	for i in available_cards.size():
		var card = available_cards[i]

		card.position = Vector2(
			start_x,
			($Hand.size.y - card.size.y) / 2.0
		)

		start_x += card.size.x + spacing

	print("[Hand] Cartas organizadas:", available_cards.size())
func check_sequence():
	var slots = $Timeline/HBoxContainer.get_children()
	var all_correct := true

	for i in sequence.size():
		var slot = slots[i]

		if not slot.occupied:
			return

		var correct: bool = slot.card.movement_id == sequence[i]

		slot.show_feedback(correct)

		if not correct:
			all_correct = false

	if all_correct:
		print("[Sequência] CORRETA!")
		$Professora/DialogPanel/DialogLabel.text = "Muito bem! Você conseguiu!"
	else:
		print("[Sequência] ERRADA!")
		$Professora/DialogPanel/DialogLabel.text = "Quase! Tente novamente."

func _on_verificar_pressed() -> void:
	check_sequence()
