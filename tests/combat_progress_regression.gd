extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var data = root.get_node("GameData")
	var roster = load("res://scenes/combat/enemy_roster.gd")
	var saved_index: int = data.combat_current_enemy_index
	var saved_ids: Array[String] = data.combat_defeated_ids.duplicate()
	var saved_level: int = data.combat_belt_level
	var saved_locale := TranslationServer.get_locale()
	for locale in ["pt_BR", "en", "es", "fr"]:
		TranslationServer.set_locale(locale)
		for amount in [0, 4, 5, 6, 7]:
			data.reset_combat_run()
			for i in range(amount):
				data.record_combat_victory(roster.ENEMIES[i].id)
			# The counter must use actual victories, not the enemy index.
			data.combat_current_enemy_index = 7
			var screen = load("res://scenes/combat/combate_defeat_screen.tscn").instantiate()
			root.add_child(screen)
			await process_frame
			var expected := TranslationServer.translate("COMBAT_PROGRESS_FEEDBACK") % [amount, 8]
			if screen.get_node("ProgressScore").text != expected:
				failures.append("Incorrect retry progress in %s at %d victories" % [locale, amount])
			screen.free()
	data.combat_current_enemy_index = saved_index
	data.combat_defeated_ids.assign(saved_ids)
	data.combat_belt_level = saved_level
	TranslationServer.set_locale(saved_locale)
	for failure in failures:
		push_error(failure)
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("COMBAT_PROGRESS_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)
