extends Control

const SVG_STYLE := preload("res://scripts/ui/svg_style.gd")
const FULL_HEART := preload("res://assets/combat/icons/heart.svg")
const EMPTY_HEART := preload("res://assets/combat/icons/heart_empty.svg")
const ENDLESS_MAX_LIVES := 3
const NORMAL_CHECKPOINT_ROUND := 5

var sequence: Array[String] = []
var endless_mode := false
var challenge_levels: Array[int] = []
var endless_lives := ENDLESS_MAX_LIVES
var life_icons: Array[TextureRect] = []
var tutorial_hand: TextureRect
var tutorial_motion: Tween

var current_level := 0
var can_play := false
enum Phase { TEACHING, ARRANGING, CHECKING, PERFORMING, JUDGING, COMPLETE }
var phase := Phase.TEACHING
signal phase_changed(next_phase: int)
var presentation: Control
var judges: Control
var replay_button: Button
var lesson: Control
var movement_card: Panel
var lesson_picture: TextureRect
var lesson_name: Label

var movements: Dictionary = preload("res://scenes/ginastica/movements.gd").CARDS.duplicate(true)

var card_scene = preload("res://scenes/ginastica/card.tscn")
var sandbox_mode := false
var sandbox_athlete: Node2D
var sandbox_played_movements: Array[String] = []
var instruction: Label
var hand_hint: Label
var heading: Label
var wrong_attempts := 0
var _moving_card := false

var arcade_started := 0
var arcade_moves := 0
var arcade_sequences := 0
var arcade_errors := 0
var movement_voice: AudioStreamPlayer

func _ready() -> void:
	arcade_started = Time.get_ticks_msec()
	movement_voice = AudioStreamPlayer.new()
	movement_voice.name = "MovementVoice"
	movement_voice.bus = &"SFX"
	movement_voice.volume_db = -2.0
	add_child(movement_voice)
	var environment = preload("res://scenes/ginastica/gym_environment.gd").new()
	add_child(environment)
	move_child(environment, 0)
	Accessibility.changed.connect(_apply_gym_accessibility)
	_apply_gym_accessibility()
	heading = _text("KEY_GYMNASTICS", Vector2(148, 25), Vector2(152, 46), 26)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lesson = Control.new()
	lesson.name = "MovementLesson"
	add_child(lesson)
	lesson.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lesson.mouse_filter = Control.MOUSE_FILTER_IGNORE
	movement_card = Panel.new()
	movement_card.position = Vector2(376, 154)
	movement_card.size = Vector2(400, 340)
	movement_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	movement_card.add_theme_stylebox_override("panel", SVG_STYLE.new(Color("#e8f4ef"), Color("#1e5c6c"), 3, 20))
	lesson.add_child(movement_card)
	lesson_picture = TextureRect.new()
	lesson_picture.name = "MovementPicture"
	lesson_picture.position = Vector2(20, 20)
	lesson_picture.size = movement_card.size - 2 * lesson_picture.position
	lesson_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lesson_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lesson_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	movement_card.add_child(lesson_picture)
	lesson_name = _text("", Vector2(300, 12), Vector2(552, 72), 40)
	lesson_name.name = "MovementName"
	lesson_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lesson_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lesson_name.reparent(lesson)
	instruction = _text("GYM_CLICK_DRAG", Vector2(284, 658), Vector2(580, 56), 22)
	instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hand_hint = _text("GYM_HAND", Vector2(24, 424), Vector2(1104, 28), 22)
	hand_hint.hide()
	instruction.hide()
	$Timeline/Hand.set_script(preload("res://scenes/ginastica/gym_hand.gd"))
	$Timeline/Hand.mouse_filter = Control.MOUSE_FILTER_STOP
	$CardLayer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$BackButton.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	$BackButton.z_index = 25
	$BackButton.position = Vector2(16, 635)
	preload("res://scenes/menu/menu_look.gd").icon_button($BackButton, preload("res://assets/ui/mode_back.svg"), "GYM_BACK_OPTIONS", Vector2(112, 76))
	for control in [$Timeline, $Timeline/HBoxContainer, $Timeline/Hand]:
		control.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_ensure_slots()
	replay_button = Button.new()
	replay_button.name = "RepeatLesson"
	replay_button.set_meta("spoken_label", "GYM_REPEAT")
	replay_button.icon = preload("res://assets/ui/speaker.svg")
	replay_button.expand_icon = true
	replay_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	replay_button.add_theme_constant_override("icon_max_width", 104)
	replay_button.position = Vector2(968, 24)
	replay_button.size = Vector2(144, 144)
	replay_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	preload("res://scenes/menu/menu_look.gd").button(replay_button, Color("#f5c75b"), 72)
	replay_button.pressed.connect(_repeat_lesson)
	add_child(replay_button)
	presentation = preload("res://scenes/ginastica/gym_presentation.gd").new()
	presentation.name = "Presentation"
	add_child(presentation)
	judges = preload("res://scenes/ginastica/gym_judges.gd").new()
	judges.name = "Judges"
	add_child(judges)
	move_child($BackButton, -1)
	endless_mode = GameData.endless_mode
	sandbox_mode = GameData.gym_sandbox_mode
	GameData.endless_mode = false
	GameData.gym_sandbox_mode = false
	challenge_levels.assign(range(movements.size() if endless_mode else 2, movements.size() + 1))
	if endless_mode:
		for i in ENDLESS_MAX_LIVES:
			var heart := preload("res://scripts/ui/svg_art.gd").place(self, FULL_HEART, Rect2(48 + i * 54, 90, 48, 48))
			life_icons.append(heart)
	else:
		tutorial_hand = preload("res://scripts/ui/svg_art.gd").place(self, preload("res://assets/ui/tap_hand.svg"), Rect2(0, 0, 58, 58))
		tutorial_hand.z_index = 22
		tutorial_hand.hide()
	UISounds.connect_buttons(self)
	if sandbox_mode:
		_start_sandbox()
	else:
		generate_new_sequence()

func _text(key: String, position_: Vector2, size_: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = key
	label.position = position_
	label.size = size_
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", Accessibility.interface_font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#193d50"))
	add_child(label)
	return label

func _ensure_slots() -> void:
	var row = $Timeline/HBoxContainer
	while row.get_child_count() < movements.size():
		var slot := Panel.new()
		slot.name = "Slot%d" % (row.get_child_count() + 1)
		slot.set_script(preload("res://scenes/ginastica/moviment_slot.gd"))
		slot.add_to_group("movement_slots")
		row.add_child(slot)
	for i in range(row.get_child_count()):
		var slot = row.get_child(i)
		slot.add_theme_stylebox_override("panel", SVG_STYLE.new(Color("#e8f4ef"), Color("#1e5c6c"), 3, 14))
		var number := Label.new()
		number.name = "Number"
		number.text = str(i + 1)
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		number.add_theme_font_override("font", Accessibility.interface_font)
		number.add_theme_font_size_override("font_size", 32)
		number.add_theme_color_override("font_color", Color("#1e5c6c"))
		slot.add_child(number)
		number.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _dense() -> bool:
	return sandbox_mode or challenge_levels[current_level] > 6

func _hand_card_size() -> Vector2:
	return Vector2(210, 104) if _dense() else Vector2(152, 207)

func _layout_board() -> void:
	var dense := _dense()
	$Timeline.position = Vector2(24, 180 if dense else 198)
	$Timeline.size = Vector2(1104, 468 if dense else 451)
	$Timeline/HBoxContainer.size = Vector2(1104, 216 if dense else 207)
	$Timeline/Hand.position = Vector2(0, 252 if dense else 244)
	$Timeline/Hand.size = Vector2(1104, 216 if dense else 207)
	hand_hint.position.y = 408 if dense else 424

func generate_new_sequence() -> void:
	_set_phase(Phase.TEACHING)
	judges.dismiss()
	wrong_attempts = 0
	sequence.clear()
	setup_slots()
	var pool: Array = movements.keys()
	pool.shuffle()
	for i in range(challenge_levels[current_level]):
		sequence.append(pool[i])
	await show_sequence()
	await get_tree().create_timer(.3).timeout
	await setup_hand()
	await reveal_hand()
	_set_phase(Phase.ARRANGING)
	clear_movement_display()
	lesson.hide()
	$Timeline.show()
	$CardLayer.show()
	Accessibility.announce("GYM_CLICK_DRAG")
	if $Timeline/Hand.get_child_count() > 0:
		$Timeline/Hand.get_child(0).grab_focus()
	_show_first_round_hint()

func _show_first_round_hint() -> void:
	if not is_instance_valid(tutorial_hand) or current_level != 0 or wrong_attempts > 0:
		return
	var slot: Control = $Timeline/HBoxContainer.get_child(0)
	if slot.occupied:
		return
	for card in $Timeline/Hand.get_children():
		if card.movement_id != sequence[0]:
			continue
		var start: Vector2 = card.get_global_rect().get_center()
		var target := slot.get_global_rect().get_center()
		tutorial_hand.global_position = start
		tutorial_hand.show()
		if not Accessibility.options.reduced_motion:
			tutorial_motion = create_tween().set_loops()
			tutorial_motion.tween_interval(.55)
			tutorial_motion.tween_property(tutorial_hand, "global_position", target, .7)
			tutorial_motion.tween_interval(.55)
			tutorial_motion.tween_callback(tutorial_hand.set_global_position.bind(start))
		return

func _hide_first_round_hint() -> void:
	if not is_instance_valid(tutorial_hand):
		return
	if tutorial_motion and tutorial_motion.is_running():
		tutorial_motion.kill()
	tutorial_hand.hide()

func show_sequence() -> void:
	clear_movement_display()
	$Timeline.hide()
	$CardLayer.hide()
	lesson.show()
	for i in range(sequence.size()):
		await add_movement_display(sequence[i])

func organize_hand() -> void:
	var available: Array = []
	for card in $Timeline/Hand.get_children():
		if not card.locked:
			available.append(card)
	var columns: int = mini(5, available.size()) if _dense() else available.size()
	if columns == 0:
		return
	var card_size := _hand_card_size()
	var gap := 12.0 if _dense() else 16.0
	for i in range(available.size()):
		var row := int(i / float(columns))
		var row_count: int = mini(columns, available.size() - row * columns)
		var width: float = row_count * card_size.x + (row_count - 1) * gap
		var card = available[i]
		# A previous hover/return animation must never overwrite a new hand layout.
		card.stop_motion()
		card.position = Vector2((1104 - width) / 2.0 + (i % columns) * (card_size.x + gap), row * (card_size.y + 8))
		card.hand_position = card.position
		card.z_index = i
		card.hand_index = i

func check_sequence() -> void:
	if not can_play or phase != Phase.ARRANGING or sandbox_mode or _moving_card:
		return
	var slots = $Timeline/HBoxContainer.get_children()
	for i in sequence.size():
		if not slots[i].occupied:
			return
	_set_phase(Phase.CHECKING)
	await get_tree().create_timer(.3).timeout
	var first_wrong := -1
	for i in sequence.size():
		if not slots[i].occupied or not is_instance_valid(slots[i].card):
			_set_phase(Phase.ARRANGING)
			return
		var correct: bool = slots[i].card.movement_id == sequence[i]
		slots[i].show_feedback(correct)
		if not correct and first_wrong == -1:
			first_wrong = i
	UISounds.play_feedback(first_wrong == -1)
	if first_wrong != -1:
		wrong_attempts += 1
		arcade_errors += 1
		if endless_mode:
			endless_lives -= 1
			life_icons[endless_lives].texture = EMPTY_HEART
			if endless_lives == 0:
				await get_tree().create_timer(.85).timeout
				if is_queued_for_deletion():
					return
				_set_phase(Phase.COMPLETE)
				_queue_arcade_result()
				get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")
				return
		judges.give_hint(first_wrong, wrong_attempts, movements[sequence[first_wrong]])
		instruction.text = "GYM_CARD_RETURN"
		Accessibility.announce("GYM_CARD_RETURN")
		_set_phase(Phase.ARRANGING)
		return
	judges.dismiss()
	Accessibility.announce("GYM_SEQUENCE_CORRECT")
	await get_tree().create_timer(.85).timeout
	if Accessibility.caption.text == tr("GYM_SEQUENCE_CORRECT"):
		Accessibility.caption.text = ""
	_set_phase(Phase.PERFORMING)
	_set_editing_visible(false)
	await presentation.present(sequence, movements, _speak_movement)
	arcade_moves += sequence.size()
	arcade_sequences += 1
	_set_editing_visible(true)
	_set_phase(Phase.COMPLETE)
	clear_slots()
	if not endless_mode and arcade_sequences == NORMAL_CHECKPOINT_ROUND:
		_show_normal_checkpoint()
	elif current_level < challenge_levels.size() - 1:
		current_level += 1
		generate_new_sequence()
	elif endless_mode:
		generate_new_sequence()
	else:
		_queue_arcade_result()
		get_tree().change_scene_to_file("res://scenes/ginastica/awards.tscn")

func _show_normal_checkpoint() -> void:
	_queue_arcade_result()
	var paused_at := Time.get_ticks_msec()
	_set_editing_visible(false)
	$BackButton.hide()
	var checkpoint = preload("res://scenes/ginastica/victory_screen.tscn").instantiate()
	checkpoint.name = "NormalCheckpoint"
	checkpoint.normal_checkpoint_cards = challenge_levels[current_level + 1]
	checkpoint.normal_continued.connect(func():
		checkpoint.hide()
		checkpoint.queue_free()
		arcade_started += Time.get_ticks_msec() - paused_at
		current_level += 1
		$BackButton.show()
		_set_editing_visible(true)
		generate_new_sequence()
	, CONNECT_ONE_SHOT)
	add_child(checkpoint)

func _set_phase(next_phase: Phase) -> void:
	phase = next_phase
	can_play = phase == Phase.ARRANGING
	if not can_play:
		_hide_first_round_hint()
	if is_instance_valid(replay_button):
		replay_button.disabled = not can_play
		replay_button.visible = can_play and not sandbox_mode
	phase_changed.emit(phase)

func _repeat_lesson() -> void:
	if not can_play:
		return
	_dismiss_hint()
	_set_phase(Phase.TEACHING)
	_layout_board()
	await show_sequence()
	clear_movement_display()
	lesson.hide()
	$Timeline.show()
	$CardLayer.show()
	_set_phase(Phase.ARRANGING)
	_show_first_round_hint()
	replay_button.grab_focus()

func _set_editing_visible(enabled: bool) -> void:
	for node in [$Timeline, $CardLayer, replay_button, instruction, hand_hint, heading]:
		node.visible = enabled
	instruction.hide()
	hand_hint.hide()

func _dismiss_hint() -> void:
	judges.dismiss()
	instruction.text = "GYM_CLICK_DRAG"

func select_card(card) -> void:
	if not can_play:
		return
	if sandbox_mode:
		_play_sandbox_movement(card)
		return
	for slot in $Timeline/HBoxContainer.get_children():
		if slot.visible and not slot.occupied:
			move_card(card, slot)
			return

func move_card(card, slot) -> void:
	if not can_play or sandbox_mode or (slot.occupied and slot.card == card):
		return
	_dismiss_hint()
	_hide_first_round_hint()
	_moving_card = true
	var previous = card.current_slot
	var displaced = slot.card if slot.occupied else null
	if is_instance_valid(displaced):
		displaced.remove_from_slot()
	if is_instance_valid(previous):
		previous.remove_card()
	place_card_in_slot(card, slot)
	if is_instance_valid(displaced) and is_instance_valid(previous):
		place_card_in_slot(displaced, previous)
	_moving_card = false
	check_sequence()

func place_card_in_slot(card, slot) -> void:
	if slot.occupied or not slot.receive_card(card):
		return
	card.stop_motion()
	UISounds.play_click()
	card.current_slot = slot
	card.locked = true
	card.set_meta("spoken_label", tr(card.movement_name.text) + ". " + tr("GYM_CARD_RETURN"))
	card.reparent($CardLayer, true)
	card.scale = Vector2.ONE
	card.rotation = 0
	card.z_index = 10
	card.tween_handle = create_tween()
	card.tween_handle.tween_property(card, "global_position", slot.global_position, .18)
	organize_hand()
	if not _moving_card:
		check_sequence()

func clear_slots() -> void:
	for slot in $Timeline/HBoxContainer.get_children():
		if slot.occupied and is_instance_valid(slot.card):
			slot.card.queue_free()
		slot.remove_card()

func clear_movement_display() -> void:
	lesson_picture.texture = null
	lesson_name.text = ""

func add_movement_display(movement_id: String) -> void:
	clear_movement_display()
	var movement: Dictionary = movements[movement_id]
	var voice_duration := _speak_movement(movement_id)
	lesson_picture.texture = load(str(movement.image))
	lesson_name.text = str(movement.name)
	var reading_time := 5.0 if Accessibility.options.slow_teaching else 3.6
	await get_tree().create_timer(maxf(reading_time, voice_duration + 0.8)).timeout

func _speak_movement(movement_id: String) -> float:
	DisplayServer.tts_stop()
	movement_voice.stop()
	for bus_name in ["Master", "SFX"]:
		var bus := AudioServer.get_bus_index(bus_name)
		if AudioServer.is_bus_mute(bus) or AudioServer.get_bus_volume_db(bus) <= -40.0:
			return 0.0
	var language := TranslationServer.get_locale().left(2)
	var audio_path: String = movements[movement_id].audio
	if language in ["en", "es", "fr"]:
		audio_path = "res://audio/professora/%s/%s.wav" % [language, movement_id]
	if not ResourceLoader.exists(audio_path, "AudioStream"):
		return 0.0
	return Accessibility.play_voice_clip(movement_voice, audio_path)

func setup_hand() -> void:
	for card in $Timeline/Hand.get_children():
		card.queue_free()
	await get_tree().process_frame
	var order := sequence.duplicate()
	if not sandbox_mode:
		order.shuffle()
	for movement_id in order:
		var card = card_scene.instantiate()
		card.movement_id = movement_id
		card.custom_minimum_size = _hand_card_size()
		card.size = _hand_card_size()
		$Timeline/Hand.add_child(card)
		card.update_minimum_size()
		card.reset_size()
		card.size = _hand_card_size()
		card.original_size = _hand_card_size()
		card.setup_card_contents()
	organize_hand()

func reveal_hand() -> void:
	if Accessibility.options.reduced_motion:
		return
	for card in $Timeline/Hand.get_children():
		card.modulate.a = 0
		var tween := create_tween()
		tween.tween_property(card, "modulate:a", 1.0, .2)
		await get_tree().create_timer(.05).timeout

func setup_slots() -> void:
	_layout_board()
	var amount: int = challenge_levels[current_level]
	var columns: int = 5 if _dense() else amount
	var card_size := _hand_card_size()
	var gap := 12.0 if _dense() else 16.0
	var width: float = columns * card_size.x + (columns - 1) * gap
	for i in range($Timeline/HBoxContainer.get_child_count()):
		var slot = $Timeline/HBoxContainer.get_child(i)
		slot.visible = i < amount
		slot.custom_minimum_size = card_size
		slot.size = card_size
		slot.position = Vector2((1104 - width) / 2.0 + (i % columns) * (card_size.x + gap), int(i / float(columns)) * (card_size.y + 8))

func _start_sandbox() -> void:
	heading.text = "GYM_MODE_FREE"
	heading.size = Vector2(360, 46)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	lesson.hide()
	$Timeline/HBoxContainer.hide()
	replay_button.hide()
	$Timeline.position = Vector2(24, 405)
	$Timeline.size = Vector2(1104, 216)
	$Timeline/Hand.position = Vector2.ZERO
	$Timeline/Hand.size = Vector2(1104, 216)
	hand_hint.position.y = 400

	sandbox_athlete = preload("res://scenes/character/player.tscn").instantiate()
	add_child(sandbox_athlete)
	sandbox_athlete.position = Vector2(496, 166)
	sandbox_athlete.scale = Vector2(.30, .30)
	CharacterData.apply_to_player(sandbox_athlete)
	movement_card.reparent(self, false)
	movement_card.position = Vector2(785, 160)
	movement_card.scale = Vector2(0.5, 0.5)
	movement_card.hide()
	sequence.assign(movements.keys())
	await setup_hand()
	_set_phase(Phase.ARRANGING)

func _play_sandbox_movement(card) -> void:
	_set_phase(Phase.PERFORMING)
	for item in $Timeline/Hand.get_children():
		item.disabled = true
		item.modulate.a = 1.0 if item == card else .6
	var movement_id: String = card.movement_id
	lesson_picture.texture = load(str(movements[movement_id].image))
	movement_card.show()
	sandbox_played_movements.append(movement_id)
	var voice_end := get_tree().create_timer(_speak_movement(movement_id) + 0.08)
	UISounds.play_click()
	if Accessibility.options.reduced_motion:
		await get_tree().create_timer(1.0).timeout
	else:
		await sandbox_athlete.play_movement(movement_id)
	if voice_end.time_left > 0.0:
		await voice_end.timeout
	for item in $Timeline/Hand.get_children():
		item.disabled = false
		item.modulate.a = 1.0
	_set_phase(Phase.ARRANGING)
	card.grab_focus()

func _queue_arcade_result() -> void:
	var elapsed_ms := Time.get_ticks_msec() - arcade_started
	var points := arcade_moves * 100 + arcade_sequences * 200 - arcade_errors * 40 - int(elapsed_ms / 1000.0)
	ArcadeHistory.finish("gym_endless" if endless_mode else "gym_normal", points, elapsed_ms)

func _on_back_button_pressed() -> void:
	if endless_mode and endless_lives == 0:
		return
	GameData.endless_mode = false
	GameData.gym_sandbox_mode = false
	get_tree().change_scene_to_file("res://scenes/ginastica/victory_screen.tscn" if endless_mode else "res://scenes/ginastica/mode_select.tscn")

func _apply_gym_accessibility() -> void:
	# Every spoken movement and instruction already has its own visible label.
	Accessibility.caption.hide()

func _exit_tree() -> void:
	if is_instance_valid(movement_voice):
		movement_voice.stop()
		movement_voice.stream = null
	DisplayServer.tts_stop()
	if is_instance_valid(Accessibility.caption):
		Accessibility.caption.visible = bool(Accessibility.options.captions)
