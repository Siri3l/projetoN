extends SceneTree

var failures: Array[String] = []
var capture := false

func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	call_deferred("run")

func require(value: bool, message: String) -> void:
	if not value:
		failures.append(message)
		push_error(message)

func until(predicate: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 12000
	while not predicate.call() and Time.get_ticks_msec() < deadline:
		await process_frame
	require(predicate.call(), "Timed out waiting for combat")

func ready() -> bool:
	return current_scene.scene_file_path != "res://scenes/combate_minigame.tscn" or not current_scene.round_processing

func open_enemy(index: int) -> Node:
	root.get_node("GameData").combat_current_enemy_index = index
	change_scene_to_file("res://scenes/combate_minigame.tscn")
	await process_frame
	await process_frame
	await until(ready)
	return current_scene

func snapshot(label: String) -> void:
	if not capture:
		return
	await process_frame
	RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png("res://tmp/review/update_" + label + ".png")

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.size = Vector2i(1152, 720)
	TranslationServer.set_locale("pt_BR")
	Engine.time_scale = 25
	var data = root.get_node("GameData")
	var access = root.get_node("Accessibility")
	for entry in [["pt", "pt_BR"], ["es", "es"], ["fr", "fr"], ["en", "en"], ["ja", "en"]]:
		require(access.system_locale(entry[0]) == entry[1], "System language mapping failed")
	data.reset_combat_run()
	var game = await open_enemy(0)
	for attempt in range(2):
		game.player_health = 1
		game.choose_action("agarre")
		await until(func(): return current_scene != null and current_scene.scene_file_path == "res://scenes/combate_defeat_screen.tscn")
		await process_frame
		require(data.combat_help_active(0) == (attempt == 1), "Help should start only after two losses")
		var retry = current_scene.get_node("RetryButton")
		var picture = retry.get_node("RestartPicture")
		var caption = retry.get_node("RestartCaption")
		require(is_equal_approx(picture.position.x + picture.size.x / 2.0, retry.size.x / 2.0) and is_equal_approx(caption.position.x + caption.size.x / 2.0, retry.size.x / 2.0), "Restart picture and label must share the button center")
		await snapshot("defeat")
		current_scene.get_node("RetryButton").pressed.emit()
		await process_frame
		await process_frame
		await until(ready)
		game = current_scene
	require(not game.presentation.guidance.last_recommendations.is_empty(), "Retry must recommend a winning action")
	for action in game.presentation.guidance.last_recommendations:
		require(game.check_result(action, "soco") == "vitoria", "Recommended card must actually win")
	var character = root.get_node("CharacterData")
	character.skin_index = 5
	character.hair_index = 3
	game.setup_enemy_controls()
	game.presentation.guidance.update_turn()
	for card in game.presentation.cards:
		var viewport = card.picture.get_node("AvatarViewport")
		var avatar = viewport.get_child(0)
		require(avatar.skin_index == 5 and avatar.hair_index == 3 and avatar.shirt_index == character.shirt_index and avatar.pants_index == character.pants_index, "Card must preserve saved outfit")
	await snapshot("jiujitsu_help")
	for i in range(3):
		game.choose_action("chute")
		await until(ready)
	require(game.current_enemy_index == 1 and not data.combat_help_active(1), "Assistance must end when advancing")
	require(data.combat_bonus_cards == 1 and game.presentation.bonus_button.visible, "Flawless win must award a bonus card")
	await snapshot("bonus")
	var health: int = game.player_health
	game.use_bonus_card()
	require(game.bonus_armed and game.enemy_health == 3 and not game.round_processing and data.combat_bonus_cards == 1, "Arming bonus must not deal automatic damage or spend the card")
	game.use_bonus_card()
	require(not game.bonus_armed and data.combat_bonus_cards == 1, "Bonus selection should be cancellable before choosing a move")
	game.use_bonus_card()
	game.snake_copying = false
	game.planned_enemy_action = "agarre"
	game.choose_action("soco")
	game.choose_action("soco")
	require(game.enemy_health == 3 and data.combat_bonus_cards == 0, "Boosted damage must wait for contact and the card must be spent only once")
	await until(ready)
	require(game.enemy_health == 1 and game.player_health == health and not game.bonus_armed, "Bonus must deal exactly 2 damage only on a successful move")
	# Finish a damaged stage: no extra card, even with a remaining bonus finisher.
	game.took_damage = true
	game.snake_copying = false
	game.planned_enemy_action = "agarre"
	game.choose_action("soco")
	await until(ready)
	require(game.current_enemy_index == 2 and data.combat_bonus_cards == 0, "Damaged victory must not earn a bonus")
	game = await open_enemy(0)
	for action in ["agarre", "soco"]:
		data.combat_bonus_cards = 1
		var player_before: int = game.player_health
		game.use_bonus_card()
		game.choose_action(action)
		await until(ready)
		require(game.enemy_health == 3 and data.combat_bonus_cards == 0, "Losing and drawing boosted moves must cause no enemy damage")
		require(game.player_health == player_before - (1 if action == "agarre" else 0), "Boost must preserve normal defeat and draw rules")
	for index in range(7):
		game = await open_enemy(index)
		var action: String = game.planned_enemy_action
		for i in range(20):
			game._prepare_enemy_turn()
			require(game.planned_enemy_action == action, "Fixed-move enemy changed its attack")
		require(game.presentation.guidance.enemy_cards.size() == 1 and game.presentation.guidance.enemy_cards[0].action_id == action, "Fixed move must be shown as the matching card")
		await snapshot("enemy_%d" % index)
	for index in [1, 2, 5, 6, 7]:
		game = await open_enemy(index)
		var expected: int = 2 if index == 7 else 1
		require(game.presentation.guidance.enemy_cards.size() == expected, "Enemy must show all possible cards")
		for card in game.presentation.guidance.enemy_cards:
			require(card.position.x >= 576 and card.position.y >= 432 and card.position.x + card.size.x * card.scale.x <= 1140.1, "Enemy cards must sit on the right below the enemy")
		await snapshot("options_%d" % index)
	data.record_combat_loss(3)
	data.record_combat_loss(3)
	game = await open_enemy(3)
	for action in game.presentation.guidance.last_recommendations:
		require(game.check_result(action, game.planned_enemy_action) == "vitoria", "Help must respect the bat's inverted results")
	game = await open_enemy(0)
	game.choose_action("agarre")
	await until(func(): return game.player_health == 2)
	var lost = game.get_node("Arena/PlayerArea/PlayerLives/Heart3")
	require(lost.texture.resource_path.ends_with("heart_lost.svg"), "Damage must animate the official broken heart")
	await until(ready)
	data.combat_style = "capoeira"
	game = await open_enemy(4)
	var belt = load("res://scenes/combat/belt_progress.gd")
	require(belt.rank_colors(1)[0] != belt.rank_colors(1)[1], "Transitional capoeira cord must have two colors")
	var avatar = game.presentation.cards[0].picture.get_node("AvatarViewport").get_child(0)
	require(avatar.shirt_index == character.shirt_index and avatar.skin_index == 5, "Changing martial art must preserve the outfit")
	await snapshot("capoeira")
	data.combat_bonus_cards = 1
	game.enemy_health = 2
	game.took_damage = true
	game.use_bonus_card()
	game.choose_action("soco")
	await until(ready)
	require(game.current_enemy_index == 5 and data.combat_bonus_cards == 0, "Bonus finisher must advance to next enemy without earning a damaged-stage reward")
	data.combat_style = "jiujitsu"
	require(belt.rank_colors(8)[0] == Color("#344454"), "Jiu-jitsu campaign must finish with black belt")
	change_scene_to_file("res://menu/settings_menu.tscn")
	await process_frame
	await process_frame
	require(current_scene.fullscreen_check.size.x >= 300 and current_scene.fullscreen_check.size.y >= 60, "Fullscreen button should have a large target")
	await snapshot("settings")
	data.reset_combat_run()
	require(data.combat_losses.is_empty() and data.combat_bonus_cards == 0, "New campaign must clear aid and bonuses")
	current_scene.free()
	Engine.time_scale = 1
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("COMBAT_UPDATES_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)
