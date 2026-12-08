extends SceneTree

var failures: Array[String] = []
var capture := false

func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	call_deferred("run_checks")

func require(value: bool, message: String) -> void:
	if not value:
		failures.append(message)
		push_error(message)

func until(predicate: Callable, seconds := 12.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000)
	while not predicate.call() and Time.get_ticks_msec() < deadline:
		await process_frame
	return predicate.call()

func snapshot(name: String) -> void:
	if capture:
		# Force one frame so an obscured test window cannot stall the capture.
		RenderingServer.force_draw(false)
		root.get_texture().get_image().save_png("res://tmp/review/" + name + ".png")

func open_enemy(index: int) -> Node:
	if current_scene:
		current_scene.free()
	root.get_node("GameData").combat_current_enemy_index = index
	var scene = load("res://scenes/combat/combate_minigame.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await process_frame
	await process_frame
	return scene

func ready(scene: Node) -> void:
	Engine.time_scale = 20.0
	require(await until(func(): return is_instance_valid(scene) and not scene.round_processing), "Enemy intro did not unlock cards")
	Engine.time_scale = 1.0
	require(scene.presentation.guidance.power_panel.visible, "A short power hint must remain visible")
	require(not scene.presentation.guidance.has_node("NextEnemyMove"), "Never reveal the next move")
	require(scene.presentation.guidance.last_recommendations.is_empty(), "Do not recommend winning cards")
	for card in scene.presentation.cards:
		require(not card.hint_badge.visible, "Cards must not reveal winning choices")

func play_round(scene: Node, action: String, name := "") -> void:
	# Pause acceleration at observable stages, even during a slow first render.
	var observe_stage := func(stage: String):
		if stage in ["windup", "feedback"]:
			Engine.time_scale = 1.0
	scene.presentation.stage_changed.connect(observe_stage)
	var rounds: int = scene.rounds_against_enemy
	var before_player: int = scene.player_health
	var before_enemy: int = scene.enemy_health
	var previewed_action: String = scene.planned_enemy_action
	scene.choose_action(action)
	require(scene.last_round["enemy_action"] == previewed_action, "Enemy changed its internally planned move")
	require(scene.last_round.get("player_action", "") == action, "Card triggered a different action")
	require(not scene.last_round.get("applied", true), "Damage was applied before the clash")
	require(scene.player_health == before_player and scene.enemy_health == before_enemy, "Health changed before contact")
	var frozen: Dictionary = scene.last_round.duplicate()
	scene.choose_action(action)
	require(scene.rounds_against_enemy == rounds + 1, "Rapid second click created another round")
	require(scene.last_round == frozen, "Repeated input changed the predetermined outcome")
	for card in scene.presentation.cards:
		if card.visible:
			require(card.disabled, "Card remained active during a clash")
	Engine.time_scale = 1.0 if capture else 10.0
	require(await until(func(): return scene.presentation.current_stage == "windup"), "Fighters did not approach the middle")
	Engine.time_scale = 1.0
	await process_frame
	await process_frame
	require(scene.presentation.hero.position.x > scene.presentation.hero_home.x + 240, "Player stayed at the edge")
	require(scene.presentation.enemy.position.x < scene.presentation.enemy_home.x - 240, "Opponent stayed at the edge")
	if not name.is_empty():
		await snapshot("combat_clash_" + name)
	Engine.time_scale = 1.0 if capture else 10.0
	require(await until(func(): return scene.presentation.current_stage == "feedback"), "Result feedback never appeared")
	Engine.time_scale = 1.0
	var result: String = frozen["result"]
	require(not scene.presentation.status_detail.visible, "Feedback must contain only the result picture and title")
	require(scene.presentation.result_picture.visible, "Result must have a large picture")
	require(scene.presentation.comparison_cards[0].get_node("WinnerStar").visible == (result == "vitoria"), "Only a winning player card gets a star")
	require(scene.presentation.comparison_cards[1].get_node("WinnerStar").visible == (result == "derrota"), "Only a winning opponent card gets a star")
	require(scene.presentation.guidance.last_spoken_key == {"vitoria": "win", "empate": "draw", "derrota": "lose"}[result], "Spoken result does not match the round")
	require(scene.presentation.guidance.voice.stream != null and scene.presentation.guidance.voice.stream.resource_path.ends_with("/%s.wav" % scene.presentation.guidance.last_spoken_key), "Result must use the recorded spoken clip")
	if result == "empate":
		require(scene.presentation.last_result_sound == scene.presentation.DRAW_SOUND, "Draw must have its own sound")
		require(scene.presentation.result_picture.texture.resource_path.ends_with("result_draw.svg"), "Draw must show the equals symbol")
	require(scene.player_health == before_player - (1 if result == "derrota" else 0), "Wrong player damage")
	require(scene.enemy_health == before_enemy - (1 if result == "vitoria" else 0), "Wrong opponent damage")
	require(scene.last_round["result"] == result and scene.last_round["applied"], "Outcome changed during animation")
	if not name.is_empty():
		await snapshot("combat_result_" + name)
	await ready(scene)
	scene.presentation.stage_changed.disconnect(observe_stage)
	require(scene.presentation.hero.position.is_equal_approx(scene.presentation.hero_home), "Player did not return after a clash")
	for card in scene.presentation.cards:
		if card.visible:
			require(not card.disabled, "Cards did not unlock after a round")

func run_checks() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(1152, 720)
	TranslationServer.set_locale("pt_BR")
	if capture:
		DirAccess.make_dir_recursive_absolute("res://tmp/review")
	var jelly = await open_enemy(0)
	await ready(jelly)
	for folder in ["pt_BR", "en", "es", "fr"]:
		for key in ["win", "draw", "lose"]:
			var clip: AudioStream = load("res://audio/combat/%s/%s.wav" % [folder, key])
			require(clip != null and clip.get_length() > .1, "Recorded combat speech missing: " + folder + "/" + key)
	var access = root.get_node("Accessibility")
	var original_narration: bool = access.options.narration
	access.update_option("narration", false)
	require(jelly.presentation.guidance.speak("win") > 0.0, "Recorded result speech must play independently of screen narration")
	access.update_option("narration", original_narration)
	await snapshot("combat_action_cards")
	await play_round(jelly, "chute", "win")
	await play_round(jelly, "soco", "draw")
	await play_round(jelly, "agarre", "lose")
	var snake = await open_enemy(1)
	await ready(snake)
	for i in range(60):
		snake._prepare_enemy_turn()
		require(snake.planned_enemy_action == "agarre", "Snake must keep its single fixed grab")
	await play_round(snake, "soco", "snake")
	await play_round(snake, "chute")
	await play_round(snake, "defesa")
	var dino = await open_enemy(2)
	await ready(dino)
	await play_round(dino, "soco", "dinosaur")
	require(dino.last_round["enemy_action"] == "chute", "Dinosaur used an unsupported action")
	var bat = await open_enemy(3)
	await ready(bat)
	require(bat.presentation.card_order != [0, 1, 2, 3, 4], "Bat did not shuffle on entry")
	await snapshot("combat_bat_cards")
	var order: Array = bat.presentation.card_order.duplicate()
	var clicked = bat.presentation.cards[order[0]]
	var expected_action: String = clicked.action_id
	clicked.pressed.emit()
	require(bat.last_round["player_action"] == expected_action, "Shuffled card used the action of another position")
	Engine.time_scale = 15.0
	require(await until(func(): return bat.presentation.current_stage == "shuffle"), "Bat did not shuffle between rounds")
	Engine.time_scale = 1.0
	await create_timer(.15).timeout
	await snapshot("combat_bat_shuffle")
	await ready(bat)
	require(bat.presentation.card_order != order, "Bat kept the same order after shuffling")
	for i in range(5):
		require(bat.presentation.cards[i].action_id == bat.actions[i], "Shuffle changed a card's identity")
	var boss = await open_enemy(7)
	require(boss.enemy_max_health == 3 and boss.enemy_health == 3, "Final boss should have three hearts")
	require(await until(func(): return boss.presentation.current_stage == "boss_break"), "Lion King did not start the roar and vortex")
	require(boss.round_processing, "Boss accepted input during its entrance")
	await create_timer(.65).timeout
	await snapshot("combat_mufasa_break")
	await ready(boss)
	var visible := 0
	for card in boss.presentation.cards:
		if card.visible:
			visible += 1
	require(visible == 3 and boss.boss_intro_done, "Lion King did not leave exactly three cards")
	var advertised: Array = boss.presentation.guidance.enemy_cards.map(func(card): return card.action_id)
	require(advertised.size() == 2 and advertised == boss.boss_actions, "Lion King must show the two moves selected for the fight")
	for i in range(20):
		boss._prepare_enemy_turn()
		require(boss.planned_enemy_action in advertised, "Boss must only use the two advertised moves")
	for i in range(3):
		require(boss.presentation.cards[i].action_id == boss.rps_actions[i], "Lion King has wrong remaining actions")
	boss.choose_action("esquiva")
	require(boss.last_round.is_empty(), "Destroyed action can still start a boss round")
	await snapshot("combat_mufasa_three_cards")
	# Verify the unchanged RPS rules without exposing any recommendation in the UI.
	Engine.time_scale = 30.0
	for attempt in range(3):
		if not is_instance_valid(boss):
			break
		var hint_action: String = {"pedra": "papel", "papel": "tesoura", "tesoura": "pedra"}[boss.planned_enemy_action]
		boss.choose_action(hint_action)
		require(boss.last_round["result"] == "vitoria", "The winning RPS action must keep the original rules")
		await until(func(): return not is_instance_valid(boss) or not boss.round_processing or current_scene != boss)
	await process_frame
	require(current_scene != null and current_scene.scene_file_path == "res://scenes/combat/combate_victory_screen.tscn", "Final boss did not open the victory screen")
	Engine.time_scale = 1.0
	require(await until(func(): return current_scene.get_node("CombatAwards").finished), "Victory presentation did not finish before replay")
	await snapshot("combat_final_victory")
	if current_scene.has_node("ReplayButton"):
		current_scene.get_node("ReplayButton").pressed.emit()
		await process_frame
		await process_frame
		require(root.get_node("GameData").combat_current_enemy_index == 0, "Replay did not restart from Jellyfish")
	var defeat = await open_enemy(0)
	await ready(defeat)
	defeat.player_health = 1
	defeat.update_health()
	Engine.time_scale = 20.0
	defeat.choose_action("agarre")
	require(await until(func(): return current_scene != null and current_scene.scene_file_path == "res://scenes/combat/combate_defeat_screen.tscn"), "Defeat screen did not open")
	Engine.time_scale = 1.0
	await create_timer(.45).timeout
	await snapshot("combat_final_defeat")
	require(current_scene.has_node("RetryButton"), "Defeat lost its retry control")
	var history = root.get_node("ArcadeHistory")
	require(history.pending.is_empty() and not current_scene.has_node("ArcadeBoard"), "Defeat must wait for the exit decision")
	current_scene.get_node("RetryButton").pressed.emit()
	await process_frame
	await process_frame
	require(current_scene != null and current_scene.scene_file_path == "res://scenes/combat/combate_minigame.tscn", "Retry did not reopen combat")
	var exit_test = current_scene
	await ready(exit_test)
	await play_round(exit_test, "chute")
	exit_test.choose_action("soco")
	exit_test.get_node("TopBar/BackButton").pressed.emit()
	await process_frame
	await process_frame
	require(current_scene != null and current_scene.scene_file_path == "res://scenes/menu/main_menu.tscn", "Leaving during a clash failed")
	require(history.pending.is_empty() and not current_scene.has_node("ArcadeBoard"), "Leaving a fight must not offer a score, even after a completed round")
	defeat = await open_enemy(0)
	await ready(defeat)
	defeat.player_health = 1
	Engine.time_scale = 20.0
	defeat.choose_action("agarre")
	require(await until(func(): return current_scene != null and current_scene.scene_file_path == "res://scenes/combat/combate_defeat_screen.tscn"), "Second defeat screen did not open")
	current_scene.get_node("MenuButton").pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://scenes/menu/main_menu.tscn" and current_scene.has_node("ArcadeBoard"), "Exiting from defeat must offer the score at the main menu")
	Engine.time_scale = 1.0
	current_scene.free()
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.4).timeout
	print("COMBAT_REGRESSION: ", failures.size(), " failure(s); predetermined results, five enemies, shuffling, boss destruction, victory, defeat, replay and exit")
	quit(0 if failures.is_empty() else 1)
