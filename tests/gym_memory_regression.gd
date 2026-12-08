extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func require(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func wait_for_state(check: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while not check.call() and Time.get_ticks_msec() < deadline:
		await process_frame
	if not check.call():
		push_error("Memory game timed out waiting for the expected state")
		quit(1)

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.size = Vector2i(1152, 720)
	change_scene_to_file("res://scenes/ginastica/mode_select.tscn")
	await process_frame
	await process_frame
	current_scene.find_child("MemoryButton", true, false).pressed.emit()
	await process_frame
	await process_frame
	var game = current_scene
	require(game.scene_file_path.ends_with("memory_game.tscn"), "The gym menu must launch Memory")
	if not game.scene_file_path.ends_with("memory_game.tscn"):
		quit(1)
		return
	var first: Button = game.board.get_child(0)
	for card: Button in game.board.get_children():
		var move: String = card.get_meta("movement_id")
		require(card.icon == load(game.MOVEMENTS[move].image), "All movement images must be visible when the game opens")
	var other: Button
	for card in game.board.get_children():
		if card.get_meta("movement_id") != first.get_meta("movement_id"):
			other = card
			break
	first.pressed.emit()
	require(game.locked and game.first_card == null and game.matched == 0, "Cards cannot be selected during the preview")
	Engine.time_scale = 8
	await wait_for_state(func(): return not game.locked)
	require(first.icon == game.CARD_BACK, "The preview must turn the cards face down automatically")
	Engine.time_scale = .25
	first.pressed.emit()
	first.pressed.emit()
	require(game.first_card == first and game.locked and game.matched == 0, "The same card must not count twice during a flip")
	await wait_for_state(func(): return first.scale.x < 1.0)
	require(first.scale.x < 1.0 and first.scale.x > 0.0, "The card must fold horizontally during the flip")
	Engine.time_scale = 8
	await wait_for_state(func(): return not game.locked)
	require(not game.locked and first.scale.x == 1.0 and first.icon != game.CARD_BACK, "The first card must open fully after the flip")
	other.pressed.emit()
	require(game.locked and game.matched == 0, "Different cards must remain visible briefly")
	await wait_for_state(func(): return not game.locked)
	require(not game.locked and first.icon == game.CARD_BACK and other.icon == game.CARD_BACK, "Different cards must turn back over")
	for count in range(3, 11):
		require(game.board.get_child_count() == count * 2, "Every round must have exactly twice as many cards as pairs")
		var pairs := {}
		for card: Button in game.board.get_children():
			var move: String = card.get_meta("movement_id")
			pairs.get_or_add(move, []).append(card)
			require(Rect2(0, 0, 1152, 720).encloses(card.get_global_rect()), "Cards must fit at every stage")
			if count > 3:
				require(game.locked and card.icon == load(game.MOVEMENTS[move].image), "Every new round must begin with all movement images visible")
		require(pairs.size() == count, "Each pair must represent a different movement")
		await wait_for_state(func(): return not game.locked)
		for card: Button in game.board.get_children():
			require(card.icon == game.CARD_BACK, "All cards must turn face down before play")
		for move in pairs:
			var cards: Array = pairs[move]
			require(cards.size() == 2, "Each movement must have two matching cards")
			cards[0].pressed.emit()
			await wait_for_state(func(): return not game.locked)
			cards[1].pressed.emit()
			await wait_for_state(func(): return cards[1].disabled)
			require(cards[0].disabled and cards[1].disabled, "Matched cards must stay open and disable further clicks")
		if count == 7:
			await wait_for_state(func(): return game.board.has_node("ContinueButton"))
			require(game.board.has_node("Medal") and game.matched == 7, "Completing round five must show the medal")
			require(game.board.has_node("LeaveButton") and game.pair_count == 7 and game.locked, "The medal screen must wait for the player to leave or continue")
			game.board.get_node("ContinueButton").pressed.emit()
			require(game.pair_count == 8, "Continuing must start round six with eight pairs")
		elif count < 10:
			await wait_for_state(func(): return game.pair_count != count)
		else:
			await wait_for_state(func(): return game.board.has_node("ReplayButton"))
	require(game.board.has_node("Medal") and game.matched == 10, "Matching ten pairs must show the medal and restart choice")
	game.board.get_node("ReplayButton").pressed.emit()
	require(game.pair_count == 3 and game.board.get_child_count() == 6, "Restart must reset the challenge to three pairs")
	Engine.time_scale = 1
	game.find_child("BackButton", true, false).pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path.ends_with("mode_select.tscn"), "Back must return to gym selection")
	current_scene.free()
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("GYM_MEMORY_REGRESSION: %d failure(s)" % failures)
	quit(0 if failures == 0 else 1)
