extends Control

var sequence: Array[String] = []
var endless_mode := false
var challenge_levels := [
	3,
	4,
	5,
	6
]

var current_level := 0
var can_play := false

var movements := {
"cambalhota": {
	"name": "MOVEMENT_CAMBALHOTA",
	"emoji": "🤸",
	"audio": "res://audio/professora/cambalhota.ogg",
	"image": "res://character/movimentos/cambalhota.jpg"
},

	"estrela": {
		"name": "MOVEMENT_ESTRELA",
		"emoji": "⭐",
		"audio": "res://audio/professora/estrela.ogg",
		"image": "res://character/movimentos/estrelinha.png"
	},

	"equilibrio": {
		"name": "MOVEMENT_EQUILIBRIO",
		"emoji": "🧍",
		"audio": "res://audio/professora/equilibrio.ogg",
		"image": "res://character/movimentos/equilibrio.png"
	},

	"giro": {
		"name": "MOVEMENT_GIRO",
		"emoji": "🔄",
		"audio": "res://audio/professora/giro.ogg",
		"image": "res://character/movimentos/giro.png"
	},

	"salto_dois_pes": {
		"name": "MOVEMENT_SALTO_DOIS_PES",
		"emoji": "🦘",
		"audio": "res://audio/professora/salto_dois_pes.ogg",
		"image": "res://character/movimentos/doispe.jpeg"
	},

	"salto_um_pe": {
		"name": "MOVEMENT_SALTO_UM_PE",
		"emoji": "🦶",
		"audio": "res://audio/professora/salto_um_pe.ogg",
		"image": "res://character/movimentos/saltoumpe.jpg"
	},

	"ponte": {
		"name": "MOVEMENT_PONTE",
		"emoji": "🌉",
		"audio": "res://audio/professora/ponte.ogg",
		"image": "res://character/movimentos/ponte.png"
	},

	"MOVEMENT_PARADA_TRES_APOIOS": {
		"name": "Parada de três apoios",
		"emoji": "🙃",
		"audio": "res://audio/professora/parada_tres_apoios.ogg",
		"image": "res://character/movimentos/paratresapoio.png"
	},

	"rolamento_lateral": {
		"name": "MOVEMENT_ROLAMENTO_LATERAL",
		"emoji": "🌀",
		"audio": "res://audio/professora/rolamento_lateral.ogg",
		"image": "res://character/movimentos/rolamentolateral.png"
	},

	"corrida_salto": {
		"name": "MOVEMENT_CORRIDA_SALTO",
		"emoji": "🏃",
		"audio": "res://audio/professora/corrida_salto.ogg",
		"image": "res://character/movimentos/corrida_salto.png"
	}
}

@export var max_offset: Vector2
@export var smoothing: float = 2.0

@onready var parallax = $Parallax

var card_scene = preload("res://scenes/balatro/card.tscn")
static var start_endless := false

func _ready():
	endless_mode = GameData.endless_mode
	GameData.endless_mode = false

	if endless_mode:
		print("[Endless] Modo infinito iniciado.")

	generate_new_sequence()

func generate_new_sequence():
	can_play = false
	sequence.clear()

	setup_slots()

	var sequence_size: int = challenge_levels[current_level]
	var movement_ids = movements.keys()

	while sequence.size() < sequence_size:
		var movement_id = movement_ids.pick_random()

		if not sequence.has(movement_id):
			sequence.append(movement_id)

	print("[Desafio] Nível:", current_level + 1)
	print("[Desafio] Movimentos:", sequence)

	await show_sequence()

	await get_tree().create_timer(0.3).timeout

	await setup_hand()
	await reveal_hand()

	can_play = true

	print("[Desafio] Jogador pode jogar.")

func show_sequence():
	var title = $Professora/DialogPanel/TitleLabel

	clear_movement_display()

	title.text = ""

	var intro_text := tr("GYM_INTRO_COMBINATION")

	for character in intro_text:
		title.text += character
		await get_tree().create_timer(0.04).timeout

	await get_tree().create_timer(0.8).timeout

	for movement_id in sequence:
		await add_movement_display(movement_id)

	print("[Professora] Terminou de falar.")
func type_movement(label: Label, text: String):
	label.text = ""

	for character in text:
		label.text += character
		await get_tree().create_timer(0.04).timeout


func play_movement_audio(audio_path: String):
	if not ResourceLoader.exists(audio_path):
		print("[Áudio] NÃO ENCONTRADO:", audio_path)
		return

	var audio = load(audio_path)

	if audio == null:
		print("[Áudio] ERRO AO CARREGAR:", audio_path)
		return

	var player: AudioStreamPlayer2D = $Professora/VoicePlayer

	player.stream = audio
	player.play()

	print("[Áudio] Tocando:", audio_path)

	await player.finished


func _process(delta):
	var center: Vector2 = get_viewport_rect().size / 2.0
	var dist: Vector2 = get_global_mouse_position() - center
	var offset: Vector2 = dist / center

	var new_pos: Vector2

	new_pos.x = lerp(max_offset.x, -max_offset.x, offset.x)
	new_pos.y = lerp(max_offset.y, -max_offset.y, offset.y)

	parallax.position.x = lerp(
		parallax.position.x,
		new_pos.x,
		smoothing * delta
	)

	parallax.position.y = lerp(
		parallax.position.y,
		new_pos.y,
		smoothing * delta
	)


func organize_hand():
	var cards = $Timeline/Hand.get_children()
	var available_cards = []

	for card in cards:
		if not card.locked:
			available_cards.append(card)

	if available_cards.is_empty():
		return

	var card_width: float = available_cards[0].size.x
	var hand_width: float = $Timeline/Hand.size.x
	var overlap: float = 35.0

	var total_width: float = card_width

	if available_cards.size() > 1:
		total_width += (card_width - overlap) * (available_cards.size() - 1)

	var start_x: float = (hand_width - total_width) / 2.0
	var y: float = ($Timeline/Hand.size.y - available_cards[0].size.y) / 2.0

	for i in available_cards.size():
		var card = available_cards[i]

		card.position = Vector2(
			start_x + i * (card_width - overlap),
			y
		)

		card.hand_position = card.position
		card.z_index = i

	print("[Hand] Cartas organizadas:", available_cards.size())

func check_sequence():
	var slots = $Timeline/HBoxContainer.get_children()
	var all_correct := true

	for i in sequence.size():
		var slot = slots[i]

		if not slot.occupied:
			print("[Sequência] Ainda faltam cartas.")
			return

		var correct: bool = slot.card.movement_id == sequence[i]

		slot.show_feedback(correct)

		if not correct:
			all_correct = false

	if all_correct:
		print("[Sequência] CORRETA!")

		$Professora/DialogPanel/TitleLabel.text = tr("GYM_SEQUENCE_CORRECT")

		await get_tree().create_timer(2.0).timeout

		clear_slots()

		if current_level < challenge_levels.size() - 1:
			current_level += 1
			await generate_new_sequence()

		elif endless_mode:
			print("[Endless] Novo desafio.")
			await generate_new_sequence()

		else:
			print("[Desafio] TODOS OS NÍVEIS CONCLUÍDOS!")
			can_play = false
			get_tree().change_scene_to_file("res://scenes/victory_screen.tscn")
	else:
		print("[Sequência] ERRADA!")
func select_card(card):
	if not can_play:
		return

	var slots = $Timeline/HBoxContainer.get_children()

	for slot in slots:
		if not slot.visible:
			continue

		if not slot.occupied:
			place_card_in_slot(card, slot)
			return

	print("[Minigame] Todos os slots estão ocupados.")
func place_card_in_slot(card, slot):
	if slot.occupied:
		return

	if not slot.receive_card(card):
		return

	card.current_slot = slot
	card.locked = true

	var target_position: Vector2 = slot.global_position
	var target_size: Vector2 = slot.size

	var card_layer = $CardLayer

	card.reparent(card_layer, true)

	card.size = target_size
	card.custom_minimum_size = target_size
	card.scale = Vector2.ONE
	card.rotation = 0.0
	card.z_index = 10

	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)

	tween.tween_property(
		card,
		"global_position",
		target_position,
		0.25
	)

	print(
		"[CardLayer] Carta:",
		card.name,
		"| Slot:",
		slot.name,
		"| Destino:",
		target_position
	)

func _on_verificar_pressed() -> void:
	check_sequence()


func clear_slots():
	print("[Sequência] Limpando slots...")

	var slots = $Timeline/HBoxContainer.get_children()

	for slot in slots:
		if slot.occupied:
			if slot.card != null:
				slot.card.queue_free()

			slot.remove_card()

		slot.clear_feedback()

	print("[Sequência] Slots limpos.")
func clear_movement_display():
	var container = $Professora/DialogPanel/MovementContainer

	for child in container.get_children():
		child.queue_free()

func add_movement_display(movement_id: String):
	var movement = movements[movement_id]

	var image := TextureRect.new()
	image.custom_minimum_size = Vector2(120, 80)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	var image_path: String = str(movement["image"])

	if ResourceLoader.exists(image_path):
		image.texture = load(image_path)
		print("[Professora] Imagem carregada:", image_path)
	else:
		print("[Professora] IMAGEM NÃO ENCONTRADA:", image_path)

	$Professora/DialogPanel/MovementContainer.add_child(image)

	var player: AudioStreamPlayer2D = $Professora/VoicePlayer
	var audio_path: String = str(movement["audio"])

	if ResourceLoader.exists(audio_path):
		player.stream = load(audio_path)
		player.play()

	print("[Professora] Falando:", movement["name"])

	await player.finished

	await get_tree().create_timer(0.5).timeout
func setup_hand():
	for card in $Timeline/Hand.get_children():
		card.queue_free()

	await get_tree().process_frame

	for movement_id in sequence:
		var new_card = card_scene.instantiate()
		new_card.movement_id = movement_id
		$Timeline/Hand.add_child(new_card)

	organize_hand()

	print("[Hand] Cartas do desafio criadas:", sequence)
func reveal_hand():
	var cards = $Timeline/Hand.get_children()

	print("[Hand] Revelando cartas...")

	for i in cards.size():
		var card = cards[i]

		card.modulate.a = 0.0
		card.scale = Vector2(0.8, 0.8)

		var tween = create_tween()
		tween.set_parallel(true)
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_BACK)

		tween.tween_property(card, "modulate:a", 1.0, 0.25)
		tween.tween_property(card, "scale", Vector2.ONE, 0.35)

		await get_tree().create_timer(0.08).timeout

	print("[Hand] Flush concluído.")
func setup_slots():
	var slots = $Timeline/HBoxContainer.get_children()
	var amount: int = challenge_levels[current_level]

	for i in slots.size():
		var slot = slots[i]

		if i < amount:
			slot.visible = true
		else:
			slot.visible = false

	print("[Slots] Nível:", current_level + 1, "| Slots visíveis:", amount)
func show_victory():
	can_play = false

	print("[Vitória] Iniciando animação.")

	var victory = $VictoryAnimation
	var title = $VictoryAnimation/VictoryText
	var message = $VictoryAnimation/ContinueText

	victory.visible = true

	title.modulate.a = 0.0
	message.modulate.a = 0.0

	title.scale = Vector2(0.5, 0.5)
	message.scale = Vector2(0.8, 0.8)

	var tween := create_tween()

	tween.set_parallel(true)

	tween.tween_property(title, "modulate:a", 1.0, 0.4)
	tween.tween_property(title, "scale", Vector2.ONE, 0.5)

	await tween.finished

	await get_tree().create_timer(0.4).timeout

	var tween_message := create_tween()

	tween_message.set_parallel(true)

	tween_message.tween_property(message, "modulate:a", 1.0, 0.4)
	tween_message.tween_property(message, "scale", Vector2.ONE, 0.4)

	await tween_message.finished

	print("[Vitória] Animação concluída.")

	await get_tree().create_timer(2.0).timeout

	print("[Vitória] Abrindo tela final.")

	get_tree().change_scene_to_file("res://scenes/victory_screen.tscn")
func _on_endless_button_pressed():
	print("[Vitória] Entrando no Endless Run.")
func _on_menu_button_pressed():
	print("[Vitória] Voltando ao menu.")
	get_tree().change_scene_to_file("res://menu/main_menu.tscn")


func _on_back_button_pressed():
	GameData.endless_mode = false

	print("[Ginástica] Jogador saiu do minigame.")

	get_tree().change_scene_to_file(
		"res://menu/main_menu.tscn"
	)
