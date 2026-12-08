extends SceneTree

var failures: Array[String] = []
var final_events := 0
var boss_announcements := 0
var speech_stopped := false
var visited: Array[int] = []
var capture := false

func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	call_deferred("run")

func require(value: bool, message: String) -> void:
	if not value:
		failures.append(message)
		push_error(message)

func wait_until(predicate: Callable) -> bool:
	var deadline := Time.get_ticks_msec() + 15000
	while not predicate.call() and Time.get_ticks_msec() < deadline:
		await process_frame
	return predicate.call()

func snapshot(label: String) -> void:
	if capture:
		var speed := Engine.time_scale
		Engine.time_scale = 1
		DirAccess.make_dir_recursive_absolute("res://tmp/review")
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/review/campaign_" + label + ".png")
		Engine.time_scale = speed

func battle_ready() -> bool:
	return current_scene == null or current_scene.scene_file_path != "res://scenes/combat/combate_minigame.tscn" or not current_scene.round_processing

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(1152, 720)
	TranslationServer.set_locale("pt_BR")
	var data = root.get_node("GameData")
	var access = root.get_node("Accessibility")
	var narration: bool = access.options.narration
	access.update_option("narration", true)
	data.reset_combat_run()
	change_scene_to_file("res://scenes/combat/combate_minigame.tscn")
	await process_frame
	await process_frame
	var game = current_scene
	game.presentation.stage_changed.connect(func(stage: String):
		if stage == "announcement" and game.current_enemy_index == game.BOSS_INDEX:
			boss_announcements += 1)
	game.campaign_completed.connect(func():
		final_events += 1
		speech_stopped = not game.presentation.guidance.voice.playing)
	Engine.time_scale = 30
	var steps := 0
	while is_instance_valid(game) and current_scene == game and steps < 80:
		require(await wait_until(battle_ready), "Campaign stalled between rounds")
		if not is_instance_valid(game) or current_scene != game:
			break
		var index: int = game.current_enemy_index
		if index not in visited:
			visited.append(index)
			require(data.combat_belt_level == index and game.presentation.belt_hud.level == index, "Each new opponent must begin at the belt level earned so far")
			await snapshot("enemy_%d" % index)
		var permitted: Array = game.rps_actions if index == game.BOSS_INDEX else game.actions
		var chosen: String = permitted[0]
		for action in permitted:
			if game.check_result(action, game.planned_enemy_action) == "vitoria":
				chosen = action
				break
		var before: int = game.rounds_against_enemy
		game.choose_action(chosen)
		require(await wait_until(battle_ready), "Campaign stalled after a selected action")
		if is_instance_valid(game) and game.rounds_against_enemy == before:
			failures.append("Campaign rejected an available card")
			break
		steps += 1
	Engine.time_scale = 1
	await process_frame
	await process_frame
	require(visited == [0, 1, 2, 3, 4, 5, 6, 7], "All eight challengers must appear in campaign order")
	require(final_events == 1 and boss_announcements == 0 and speech_stopped, "Final victory must stop speech and enter awards once without overlapping announcements")
	require(data.combat_belt_level == 8 and data.combat_defeated_ids.size() == 8, "Final victory must award the black belt exactly once")
	require(current_scene.scene_file_path == "res://scenes/combat/combate_victory_screen.tscn", "Final boss must open the awards screen")
	var awards = current_scene.get_node("CombatAwards")
	require(await wait_until(func(): return awards.finished), "Medal animation must finish")
	require(not current_scene.has_node("ArcadeBoard") and root.get_node("ArcadeHistory").pending.is_empty(), "Victory must wait for the exit decision before offering the score")
	require(awards.medal.visible and not awards.flying_medal.visible, "Medal must attach to the winner after its presentation")
	require(awards.defeated_characters.size() == 8, "All defeated characters must appear with their normal SVGs behind the medalist")
	data.record_combat_victory("lion_king")
	require(data.combat_belt_level == 8 and data.combat_defeated_ids.size() == 8, "A repeated victory callback must not award another belt")
	await snapshot("awards")
	for locale in ["pt_BR", "en", "es", "fr"]:
		TranslationServer.set_locale(locale)
		await process_frame
		var title: Label = current_scene.get_node("Title")
		require(title.get_global_rect().end.y < 180, "Awards title must remain above the characters")
	TranslationServer.set_locale("pt_BR")
	current_scene.get_node("MenuButton").pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path == "res://scenes/menu/main_menu.tscn" and current_scene.has_node("ArcadeBoard"), "Closing victory must show the record on the main menu")
	var board = current_scene.get_node("ArcadeBoard")
	require(board.result.mode == "combat_" + data.combat_style, "Record must belong to the completed campaign")
	for index in [0, 1, 2]:
		board.letter_keys[index].pressed.emit()
	require(not board.entering_record and board.mode == "combat_" + data.combat_style and board.rows != null, "Three initials must open the leaderboard for the completed combat style")
	board.close_button.pressed.emit()
	await process_frame
	require(not current_scene.has_node("ArcadeBoard"), "Dismissing the record must reveal the main menu")
	var reduced: bool = access.options.reduced_motion
	access.update_option("reduced_motion", true)
	change_scene_to_file("res://scenes/combat/combate_victory_screen.tscn")
	await process_frame
	await process_frame
	var static_awards = current_scene.get_node("CombatAwards")
	require(static_awards.finished and static_awards.medal.visible, "Reduced motion must show the complete medal ceremony immediately")
	access.update_option("reduced_motion", reduced)
	current_scene.get_node("ReplayButton").pressed.emit()
	await process_frame
	await process_frame
	require(data.combat_belt_level == 0 and data.combat_defeated_ids.is_empty(), "Replay must start a new white-belt campaign")
	current_scene.free()
	access.update_option("narration", narration)
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("COMBAT_CAMPAIGN_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)
