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

func open(path: String) -> Node:
	change_scene_to_file(path)
	await process_frame
	await process_frame
	return current_scene

func until_ready(scene: Node) -> void:
	Engine.time_scale = 30
	var deadline := Time.get_ticks_msec() + 12000
	while is_instance_valid(scene) and (scene.round_processing if "round_processing" in scene else not scene.can_play) and Time.get_ticks_msec() < deadline:
		await process_frame
	Engine.time_scale = 1

func snapshot(label: String) -> void:
	if capture:
		DirAccess.make_dir_recursive_absolute("res://tmp/review")
		var fullscreen := "--fullscreen-capture" in OS.get_cmdline_user_args() and label in ["menu", "combat_capoeira", "gym_hand"]
		if fullscreen:
			root.mode = Window.MODE_FULLSCREEN
			await process_frame
			await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/review/refresh_" + label + ".png")
		if fullscreen:
			root.mode = Window.MODE_WINDOWED
			root.size = Vector2i(1152, 720)
			await process_frame

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(1152, 720)
	TranslationServer.set_locale("pt_BR")
	var data = root.get_node("GameData")
	var font: FontFile = load("res://assets/fonts/NDCFont.otf")
	require(font.oversampling >= 3.0, "Project font must render above screen resolution to remain sharp at fullscreen scale")
	var roster = load("res://scenes/combat/enemy_roster.gd")
	require(roster.ENEMIES.size() == 8 and roster.BOSS_INDEX == 7, "Reserve three challengers before the final lion")
	for index in [4, 5, 6]:
		require(roster.ENEMIES[index].enabled and not roster.ENEMIES[index].texture.is_empty(), "New challengers must have artwork and active fights")
	var menu = await open("res://scenes/menu/main_menu.tscn")
	require(menu.language_buttons.size() == 4, "Main menu needs all four circular language choices")
	await snapshot("menu")
	var settings = await open("res://scenes/menu/settings_menu.tscn")
	require(settings.find_children("Language", "OptionButton", true, false).is_empty() and settings.find_children("ReducedMotion", "CheckButton", true, false).is_empty(), "Settings should contain neither language nor animation options")
	await snapshot("settings")
	var pick = await open("res://scenes/menu/minigame_select.tscn")
	pick._on_combate_button_pressed()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://scenes/combat/style_select.tscn", "Combat entry must open martial-art selection")
	await snapshot("combat_styles")
	var baseline: Array[String] = []
	for style in ["jiujitsu", "capoeira"]:
		var selector = await open("res://scenes/combat/style_select.tscn")
		selector._select(style)
		await process_frame
		await process_frame
		require(current_scene.scene_file_path == "res://scenes/combat/fighter_select.tscn", "Style selection must lead to the fighter mural")
		var mural = current_scene
		require(mural.choices.size() == 9, "Fighter mural must include the avatar and eight rivals")
		if style == "capoeira":
			for character in "UNLOCKEDALL":
				var key := InputEventKey.new()
				key.pressed = true
				key.unicode = character.unicode_at(0)
				data._input(key)
		mural._select(5 if style == "capoeira" else -1)
		await snapshot("fighter_mural_" + style)
		mural._start()
		await process_frame
		await process_frame
		var game = current_scene
		await until_ready(game)
		require(is_instance_valid(game.presentation.fighter_sprite) == (style == "capoeira"), "The selected roster fighter must appear in the arena")
		require(data.combat_style == style, "Style selection must persist")
		for card in game.presentation.cards:
			require(card.caption.text.begins_with("COMBAT_" + style.to_upper() + "_"), "The player cards must use the selected style names")
		for a in game.actions:
			for b in game.actions:
				var outcome: String = game.check_result(a, b)
				if style == "jiujitsu":
					baseline.append(outcome)
				else:
					require(outcome == baseline[game.actions.find(a) * 5 + game.actions.find(b)], "Changing art must not change combat rules")
		await snapshot("combat_" + style)
	data.combat_fighter = -1
	data.combat_current_enemy_index = 7
	var boss = await open("res://scenes/combat/combate_minigame.tscn")
	await until_ready(boss)
	require(boss.presentation.enemy.texture.resource_path.ends_with("lion_king.svg"), "The final boss must use the crowned lion artwork")
	var boss_name: Label = boss.get_node("Arena/EnemyArea/EnemyName")
	require(boss_name.tr(boss_name.text) == tr("COMBAT_ENEMY_LION_KING"), "Final boss name must match the lion king")
	await snapshot("lion_king")
	for locale in ["pt_BR", "en", "es", "fr"]:
		TranslationServer.set_locale(locale)
		for result in ["vitoria", "derrota", "empate"]:
			var duration: float = boss.presentation.guidance.play_result(result)
			require(duration > .1 and boss.presentation.guidance.voice.stream.resource_path.contains("/" + locale + "/"), "All results must have local spoken clips in each language")
	TranslationServer.set_locale("pt_BR")
	data.endless_mode = true
	var gym = await open("res://scenes/ginastica/GinasticaMinigame.tscn")
	await until_ready(gym)
	require(gym.can_play and not gym.instruction.visible and not gym.hand_hint.visible, "Gym should have a single concise instruction")
	require(gym.movement_voice.stream != null and gym.movement_voice.stream.resource_path.contains("/pt_BR/"), "Movement lessons must play recorded teaching speech in the active language")
	require(gym.replay_button.icon.resource_path.ends_with("speaker.svg"), "Replay must show a speaker")
	var hand: Control = gym.get_node("Timeline/Hand")
	var slot = gym.get_node("Timeline/HBoxContainer").get_child(0)
	for repeat in range(16):
		var card = hand.get_child(0)
		card._on_mouse_entered()
		gym.move_card(card, slot)
		card.remove_from_slot()
		gym.organize_hand()
	await create_timer(.6).timeout
	var cards := hand.get_children()
	for i in range(cards.size()):
		require(cards[i].position.is_equal_approx(cards[i].hand_position), "Stale animation must not move a returned card")
		require(cards[i].size == cards[i].original_size and cards[i].scale == Vector2.ONE, "Returned cards must restore hand size")
		for j in range(i + 1, cards.size()):
			require(not cards[i].get_rect().intersects(cards[j].get_rect()), "Returned cards must never overlap")
	await snapshot("gym_hand")
	gym.judges.give_hint(1, 2, gym.movements[gym.sequence[1]])
	var hint_pictures: Array[Node] = gym.judges.find_children("*", "TextureRect", true, false)
	var has_pointer := hint_pictures.any(func(picture: TextureRect) -> bool:
		return picture.texture != null and picture.texture.resource_path.ends_with("/point_to_slot.svg"))
	require(has_pointer and gym.judges.advice.text == "2" and gym.judges.has_node("HintPanel/PointToSlot"), "Judge feedback must point to a slot visually and be interactive")
	await snapshot("gym_judge")
	current_scene.free()
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("GAMEPLAY_REFRESH_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)
