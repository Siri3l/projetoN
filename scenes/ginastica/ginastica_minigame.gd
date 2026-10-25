extends Control

var sequence: Array[String] = []
var endless_mode := false
var challenge_levels := [
	2,
	3,
	4,
	5,
	6
]

var current_level := 0
var can_play := false
enum Phase { TEACHING, ARRANGING, CHECKING, PERFORMING, JUDGING, COMPLETE }
var phase := Phase.TEACHING
signal phase_changed(next_phase: int)
var presentation: Control
var judges: Control
var replay_button: Button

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

	"parada_tres_apoios": {
		"name": "MOVEMENT_PARADA_TRES_APOIOS",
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

var card_scene = preload("res://scenes/ginastica/card.tscn")


func _ready():
	var environment = preload("res://scenes/ginastica/gym_environment.gd").new()
	add_child(environment)
	move_child(environment, 1)
	$BG.hide()
	var heading := Label.new()
	heading.text = "GINÁSTICA · APRENDA, ORGANIZE, APRESENTE"
	heading.position = Vector2(130, 12)
	heading.add_theme_font_override("font", Accessibility.readable_font)
	heading.add_theme_font_size_override("font_size", 21)
	heading.add_theme_color_override("font_color", Color("#193d50"))
	add_child(heading)
	$Professora.position.y = 36
	$Professora/DialogPanel.add_theme_color_override("font_color", Color("#193d50"))
	UISounds.connect_buttons(self)
	for i in range($Timeline/HBoxContainer.get_child_count()):
		var slot = $Timeline/HBoxContainer.get_child(i)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#e8f4ef")
		style.border_color = Color("#1e5c6c")
		style.set_border_width_all(3)
		style.set_corner_radius_all(14)
		slot.add_theme_stylebox_override("panel", style)
		var number := Label.new()
		number.text = str(i + 1)
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
		number.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		number.add_theme_font_override("font", Accessibility.readable_font)
		number.add_theme_font_size_override("font_size", 32)
		number.add_theme_color_override("font_color", Color("#1e5c6c"))
		slot.add_child(number)
	replay_button = Button.new()
	replay_button.text = "Repetir sequência"
	replay_button.position = Vector2(880, 660)
	replay_button.size = Vector2(248, 48)
	replay_button.add_theme_font_override("font", Accessibility.readable_font)
	replay_button.add_theme_font_size_override("font_size", 18)
	replay_button.pressed.connect(_repeat_lesson)
	add_child(replay_button)
	presentation = preload("res://scenes/ginastica/gym_presentation.gd").new()
	presentation.name = "Presentation"
	add_child(presentation)
	judges = preload("res://scenes/ginastica/gym_judges.gd").new()
	judges.name = "Judges"
	add_child(judges)
	endless_mode = GameData.endless_mode
	GameData.endless_mode = false

	if endless_mode:
		print("[Endless] Modo infinito iniciado.")

	generate_new_sequence()

func generate_new_sequence():
	_set_phase(Phase.TEACHING)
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

	_set_phase(Phase.ARRANGING)
	clear_movement_display()
	Accessibility.announce("Organize as cartas na ordem. Tab: navegar. Enter: colocar ou retirar.")
	if $Timeline/Hand.get_child_count() > 0:
		$Timeline/Hand.get_child(0).grab_focus()

	print("[Desafio] Jogador pode jogar.")

func show_sequence():
	var title = $Professora/DialogPanel/TitleLabel

	clear_movement_display()

	title.text = ""

	var intro_text := tr("GYM_INTRO_COMBINATION")

	Accessibility.announce(intro_text)
	if Accessibility.options.reduced_motion:
		title.text = intro_text
	else:
		for character in intro_text:
			title.text += character
			await get_tree().create_timer(0.04).timeout

	await get_tree().create_timer(0.8).timeout

	for movement_id in sequence:
		await add_movement_display(movement_id)

	print("[Professora] Terminou de falar.")
func _process(delta):
	if Accessibility.options.reduced_motion:
		parallax.position = Vector2.ZERO
		return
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
	var overlap: float = -16.0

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
	if not can_play or phase != Phase.ARRANGING:
		return
	var slots = $Timeline/HBoxContainer.get_children()
	for i in sequence.size():
		if not slots[i].occupied:
			return
	_set_phase(Phase.CHECKING)
	# Wait for the last card to arrive before showing its border and marker.
	await get_tree().create_timer(.3).timeout
	var all_correct := true
	for i in sequence.size():
		var slot = slots[i]
		if not slot.occupied or not is_instance_valid(slot.card):
			_set_phase(Phase.ARRANGING)
			return
		var correct: bool = slot.card.movement_id == sequence[i]
		slot.show_feedback(correct)
		all_correct = all_correct and correct
	UISounds.play_feedback(all_correct)
	if not all_correct:
		Accessibility.announce("GYM_SEQUENCE_RETRY")
		$Professora/DialogPanel/TitleLabel.text = tr("GYM_SEQUENCE_RETRY")
		_set_phase(Phase.ARRANGING)
		return
	Accessibility.announce("GYM_SEQUENCE_CORRECT")
	$Professora/DialogPanel/TitleLabel.text = tr("GYM_SEQUENCE_CORRECT")
	await get_tree().create_timer(.85).timeout
	_set_phase(Phase.PERFORMING)
	_set_editing_visible(false)
	await presentation.present(sequence, movements)
	_set_editing_visible(true)
	$Professora.hide()
	_set_phase(Phase.JUDGING)
	await judges.react()
	$Professora.show()
	_set_phase(Phase.COMPLETE)
	clear_slots()
	if current_level < challenge_levels.size() - 1:
		current_level += 1
		generate_new_sequence()
	elif endless_mode:
		generate_new_sequence()
	else:
		get_tree().change_scene_to_file("res://scenes/victory_screen.tscn")


func _set_phase(next_phase: int) -> void:
	phase = next_phase
	can_play = phase == Phase.ARRANGING
	if is_instance_valid(replay_button):
		replay_button.disabled = not can_play
	phase_changed.emit(phase)

func _repeat_lesson() -> void:
	if not can_play:
		return
	_set_phase(Phase.TEACHING)
	await show_sequence()
	clear_movement_display()
	_set_phase(Phase.ARRANGING)
	replay_button.grab_focus()


func _set_editing_visible(enabled: bool) -> void:
	for node in [$Professora, $Timeline, $CardLayer, $BackButton]:
		node.visible = enabled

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

	if card.tween_hover and card.tween_hover.is_running():
		card.tween_hover.kill()
	if card.tween_rot and card.tween_rot.is_running():
		card.tween_rot.kill()
	card.card_texture.material.set_shader_parameter("x_rot", 0.0)
	card.card_texture.material.set_shader_parameter("y_rot", 0.0)
	UISounds.play_click()
	card.current_slot = slot
	card.locked = true

	var target_position: Vector2 = slot.global_position
	var target_size: Vector2 = slot.size

	var card_layer = $CardLayer

	card.reparent(card_layer, true)

	card.custom_minimum_size = target_size
	card.size = target_size
	card.setup_card_contents()
	card.reset_shadow()
	card.scale = Vector2.ONE
	card.rotation = 0.0
	card.z_index = 10

	card.tween_handle = create_tween()
	var tween: Tween = card.tween_handle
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
	organize_hand()
	# Partial hands are ignored; the last occupied slot starts a single check.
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
	Accessibility.announce(str(movement["name"]))

	var image := TextureRect.new()
	image.custom_minimum_size = Vector2(110, 65)
	image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	var image_path: String = str(movement["image"])

	if ResourceLoader.exists(image_path):
		image.texture = load(image_path)
		print("[Professora] Imagem carregada:", image_path)
	else:
		print("[Professora] IMAGEM NÃO ENCONTRADA:", image_path)

	var item := VBoxContainer.new()
	item.custom_minimum_size = Vector2(128, 110)
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	$Professora/DialogPanel/MovementContainer.add_child(item)
	item.add_child(image)
	var name_label := Label.new()
	name_label.text = str(movement["name"])
	name_label.custom_minimum_size = Vector2(128, 40)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 16)
	item.add_child(name_label)

	var player: AudioStreamPlayer2D = $Professora/VoicePlayer
	var audio_path: String = str(movement["audio"])

	if ResourceLoader.exists(audio_path) and not Accessibility.options.narration:
		player.stream = load(audio_path)
		player.play()
		await player.finished
	else:
		await get_tree().create_timer(1.0).timeout

	print("[Professora] Falando:", movement["name"])

	await get_tree().create_timer(2.0 if Accessibility.options.slow_teaching else 0.5).timeout
func setup_hand():
	for card in $Timeline/Hand.get_children():
		card.queue_free()

	await get_tree().process_frame

	var shuffled_sequence := sequence.duplicate()
	shuffled_sequence.shuffle()
	for movement_id in shuffled_sequence:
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
		if Accessibility.options.reduced_motion:
			continue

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
func _on_back_button_pressed():
	GameData.endless_mode = false

	print("[Ginástica] Jogador saiu do minigame.")

	get_tree().change_scene_to_file(
		"res://menu/main_menu.tscn"
	)
