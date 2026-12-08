extends SceneTree

var failures: Array[String] = []
var capture := false
var last_mouse := Vector2.ZERO

func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	call_deferred("run")

func require(value: bool, message: String) -> void:
	if not value:
		failures.append(message)
		push_error(message)

func until(predicate: Callable, seconds := 15.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000)
	while not predicate.call() and Time.get_ticks_msec() < deadline:
		await process_frame
	return predicate.call()

func snapshot(name: String) -> void:
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/review/gym_modes_" + name + ".png")

func wait_ready(gym: Node) -> void:
	Engine.time_scale = 40.0
	require(await until(func(): return gym.can_play), "Gym did not unlock the next round")
	Engine.time_scale = 1.0
	await process_frame
	await process_frame

func motion(position: Vector2, held: bool) -> void:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.global_position = position
	event.relative = position - last_mouse
	last_mouse = position
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	Input.parse_input_event(event)
	await process_frame
	await process_frame

func mouse(position: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = position
	event.global_position = position
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	Input.parse_input_event(event)
	await process_frame
	await process_frame

func drag(card: Control, destination: Vector2) -> void:
	card.stop_motion()
	var start := card.get_global_rect().get_center()
	await motion(start, false)
	card.stop_motion()
	start = card.get_global_rect().get_center()
	await mouse(start, true)
	await motion(start + Vector2(35, 20), true)
	require(root.gui_is_dragging(), "Holding and moving a card must start native drag")
	await motion(destination, true)
	await mouse(destination, false)
	await create_timer(.25).timeout

func fill(gym: Node, order: Array) -> void:
	var hand = gym.get_node("Timeline/Hand")
	for movement_id in order:
		for card in hand.get_children():
			if card.movement_id == movement_id:
				gym.select_card(card)
				break

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(1152, 720)
	TranslationServer.set_locale("pt_BR")
	if capture:
		DirAccess.make_dir_recursive_absolute("res://tmp/review")
	change_scene_to_file("res://scenes/ginastica/victory_screen.tscn")
	await process_frame
	await process_frame
	var options = current_scene.get_node("CenterContainer/VBoxContainer")
	require(options.get_node("EndlessButton").get_meta("start_count") == 10, "Infinite mode must start at ten movements")
	require(not options.has_node("SandboxButton"), "Post-award choices must offer only infinite or menu")
	await snapshot("choices")
	options.get_node("EndlessButton").pressed.emit()
	await process_frame
	await process_frame
	var gym = current_scene
	var access = root.get_node("Accessibility")
	var original_large: bool = access.options.large_text
	for movement in gym.movements.values():
		movement.audio = "res://audio/missing_regression_audio.ogg"
	var stages: Array[int] = []
	gym.phase_changed.connect(func(value: int): stages.append(value))
	await wait_ready(gym)
	require(gym.get_node("BackButton").icon.resource_path.ends_with("mode_back.svg"), "The exit must use a large back arrow")
	require(gym.endless_lives == 3 and gym.life_icons.size() == 3, "Infinite mode must start with three visible lives")
	for round_index in range(2):
		require(gym.endless_mode and gym.sequence.size() == 10, "Infinite must generate new sequences of ten movements")
		var slots: Array = gym.get_node("Timeline/HBoxContainer").get_children()
		var canvas := Rect2(0, 0, 1152, 720)
		for window_size in [Vector2i(1024, 576), Vector2i(1280, 720), Vector2i(1920, 1080)]:
			root.size = window_size
			await process_frame
			for slot in slots:
				if slot.visible:
					require(canvas.encloses(slot.get_global_rect()), "Every slot must fit on screen")
					require(slot.size == gym._hand_card_size(), "Dense slots must match the hand card dimensions")
			for card in gym.get_node("Timeline/Hand").get_children():
				require(canvas.encloses(card.get_global_rect()), "Every hand card must fit on screen")
		root.size = Vector2i(1152, 720)
		await snapshot("ten_cards_round_%d" % round_index)
		if round_index == 0:
			for locale in ["pt_BR", "en", "es", "fr"]:
				TranslationServer.set_locale(locale)
				for enlarged in [false, true]:
					access.update_option("large_text", enlarged)
					await process_frame
					await process_frame
					for card in gym.get_node("Timeline/Hand").get_children():
						var face := Rect2(Vector2.ZERO, Vector2(card.content_viewport.size))
						require(face.encloses(Rect2(card.movement_name.position, card.movement_name.size)), "Card caption must remain inside its surface: " + locale)
			TranslationServer.set_locale("pt_BR")
			access.update_option("large_text", original_large)
			var wrong: Array = gym.sequence.duplicate()
			var first: String = wrong[0]
			wrong[0] = wrong[1]
			wrong[1] = first
			fill(gym, wrong)
			await create_timer(.4).timeout
			require(gym.endless_lives == 2 and gym.life_icons[2].texture.resource_path.ends_with("heart_empty.svg"), "An incorrect sequence must cost exactly one life")
			require(gym.judges.visible and gym.judges.hint_position == 0 and gym.judges.hint_count == 1, "Wrong placement must summon a subtle position hint")
			require(slots[0].card.has_node("ContentViewport/Contents/FeedbackBorder/ReturnToHandHint"), "Wrong cards must show how to return to the hand")
			await snapshot("judge_hint")
			var wrong_card = slots[0].card
			await drag(wrong_card, gym.get_node("Timeline/Hand").get_global_rect().get_center())
			require(not wrong_card.locked and not slots[0].occupied, "Dropping a wrong card onto the hand must remove it")
			await drag(wrong_card, slots[0].get_global_rect().get_center())
			require(wrong_card.locked and slots[0].card == wrong_card, "Dropping a hand card onto a slot must place it")
			await create_timer(.4).timeout
			require(gym.endless_lives == 1, "Another completed incorrect attempt must cost one more life")
			for slot in slots:
				if slot.occupied:
					slot.card.remove_from_slot()
		var expected: Array = gym.sequence.duplicate()
		fill(gym, expected)
		await wait_ready(gym)
		require(gym.presentation.played_movements == expected, "Routine must preserve the selected movement order")
		require(not gym.judges.visible and not stages.has(gym.Phase.JUDGING), "Correct play must continue without judge interruption")
		require(gym.endless_lives == 1 and current_scene == gym, "Clearing a sequence must preserve the remaining life")
	var wrong: Array = gym.sequence.duplicate()
	wrong.reverse()
	fill(gym, wrong)
	require(await until(func(): return current_scene != null and current_scene.has_node("ArcadeBoard")), "The last mistake must end the game and offer the record")
	var board = current_scene.get_node("ArcadeBoard")
	require(board.result.mode == "gym_endless" and board.result.points > 0, "Infinite mode must have its own scored record")
	board.close_button.pressed.emit()
	await process_frame
	require(root.get_node("ArcadeHistory").entries("gym_endless").is_empty(), "Skipping must leave the infinite record unsaved")
	change_scene_to_file("res://scenes/ginastica/mode_select.tscn")
	await process_frame
	await process_frame
	current_scene.get_node("CenterContainer/VBoxContainer/SandboxButton").pressed.emit()
	await process_frame
	await process_frame
	var sandbox = current_scene
	await wait_ready(sandbox)
	require(sandbox.sandbox_mode and sandbox.get_node("Timeline/Hand").get_child_count() == sandbox.movements.size(), "Free play must offer every movement")
	await snapshot("sandbox")
	var cards: Array = sandbox.get_node("Timeline/Hand").get_children()
	for index in [0, 0, 1]:
		var card = cards[index]
		Engine.time_scale = 40.0
		sandbox.select_card(card)
		require(not sandbox.can_play, "Free-play animation must prevent overlapping input")
		await wait_ready(sandbox)
		require(not card.locked and card.get_parent() == sandbox.get_node("Timeline/Hand"), "Free-play cards must remain reusable")
	require(sandbox.sandbox_played_movements.size() == 3 and sandbox.sandbox_played_movements[0] == sandbox.sandbox_played_movements[1], "Same free-play card must work repeatedly")
	check_movement_landings(sandbox.sandbox_athlete)
	sandbox._on_back_button_pressed()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://scenes/ginastica/mode_select.tscn", "Free play must return to the entry mode choices")
	require(not current_scene.has_node("ArcadeBoard"), "Free play must end without a score")
	current_scene.free()
	access.update_option("large_text", original_large)
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("GYM_MODES_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)


func check_movement_landings(athlete) -> void:
	var body: Node2D = athlete.get_node("Skeleton2D/Body")
	var rest := body.transform
	var pose_time: float = athlete.MOVEMENT_POSE_TIME
	var pose_counts := {"cambalhota": 4, "estrela": 5, "rolamento_lateral": 4}
	for movement_id in pose_counts:
		athlete.play_movement(movement_id)
		var tween: Tween = athlete.movement_tween
		tween.pause()
		tween.custom_step(pose_counts[movement_id] * pose_time)
		for frame in range(7):
			tween.custom_step(.04)
			require(absf(angle_difference(rest.get_rotation(), body.rotation)) < .02, "Landing must remain upright after " + movement_id)
		tween.custom_step(.12)
		require(body.transform.is_equal_approx(rest), "Landing must restore the resting pose after " + movement_id)

	athlete.play_movement("parada_tres_apoios")
	var balance: Tween = athlete.movement_tween
	balance.pause()
	balance.custom_step(3 * pose_time)
	var inverted_angle := body.rotation
	balance.custom_step(pose_time / 2.0)
	require(angle_difference(inverted_angle, body.rotation) > 0, "The balance must lower back down without rolling forward")
	balance.custom_step(2.0)
	require(body.transform.is_equal_approx(rest), "The balance must finish upright")

	athlete.play_movement("giro")
	var turn: Tween = athlete.movement_tween
	turn.pause()
	turn.custom_step(4 * pose_time + .25)
	require(is_equal_approx(body.scale.x, rest.get_scale().x), "The turn must stop before the recovery begins")
	turn.custom_step(.2)
