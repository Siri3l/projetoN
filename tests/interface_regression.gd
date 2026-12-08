extends SceneTree

# Run with: godot --headless --path . --script res://tests/interface_regression.gd
# Add -- --capture with a graphical renderer to save review images.
var failures: Array[String] = []
var capture := false
var paths := [
	"res://scenes/menu/main_menu.tscn", "res://scenes/menu/settings_menu.tscn",
	"res://scenes/character/character_creator.tscn", "res://scenes/combat/style_select.tscn",
	"res://scenes/combat/fighter_select.tscn",
	"res://scenes/menu/minigame_select.tscn", "res://scenes/combat/combate_minigame.tscn",
	"res://scenes/ginastica/victory_screen.tscn", "res://scenes/combat/combate_defeat_screen.tscn",
	"res://scenes/combat/combate_victory_screen.tscn", "res://scenes/ginastica/mode_select.tscn",
	"res://scenes/ginastica/awards.tscn", "res://scenes/credits/credits.tscn"
]

func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	call_deferred("run_checks")

func require(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)

func open_scene(path: String) -> Node:
	if current_scene:
		current_scene.free()
	var packed = load(path)
	require(packed is PackedScene, "Scene failed to load: " + path)
	if not packed is PackedScene:
		return null
	var scene = packed.instantiate()
	root.add_child(scene)
	current_scene = scene
	await process_frame
	await process_frame
	return scene

func save_preview(label: String) -> void:
	if capture:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/review/" + label + ".png")


func wait_for_phase(gym: Node, expected: int, seconds := 15.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000)
	while gym.phase != expected and Time.get_ticks_msec() < deadline:
		await process_frame
	return gym.phase == expected

func check_bounds(scene: Node, path: String) -> void:
	var canvas := Rect2(Vector2.ZERO, Vector2(1152, 720)).grow(1)
	for child in scene.find_children("*", "Control", true, false):
		if not child.is_visible_in_tree():
			continue
		# Scrollable choices are visible only inside their clipping ancestors.
		var visible_rect: Rect2 = child.get_global_rect()
		var ancestor: Node = child.get_parent()
		while ancestor != null:
			if ancestor is Control and ancestor.clip_contents:
				visible_rect = visible_rect.intersection(ancestor.get_global_rect())
			ancestor = ancestor.get_parent()
		if not visible_rect.has_area():
			continue
		if child is BaseButton or child is Slider:
			require(canvas.encloses(visible_rect), path + ": control outside canvas: " + str(child.get_path()) + " " + str(visible_rect))
		if child is Label or child is Button:
			var font: Font = child.get_theme_font("font")
			var access = root.get_node("Accessibility")
			var expected: Font = access.readable_font if access.options.readable_font else access.interface_font
			require(font == expected, "Unexpected interface font: " + str(child.get_path()))

func run_checks() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	if capture:
		DirAccess.make_dir_recursive_absolute("res://tmp/review")
	for window_size in [Vector2i(1024, 576), Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = window_size
		for locale in ["pt_BR", "en", "es", "fr"]:
			TranslationServer.set_locale(locale)
			for path in paths:
				var scene = await open_scene(path)
				if scene:
					check_bounds(scene, path)
					if path.ends_with("character_creator.tscn"):
						var editor = scene.get_node("KidsCustomization")
						for page_index in range(4):
							editor.show_page(page_index)
							await process_frame
							check_bounds(scene, path + " page %d" % page_index)
							if window_size == Vector2i(1280, 720) and locale == "pt_BR":
								await save_preview("custom_page_%d" % page_index)
					if window_size == Vector2i(1280, 720) and locale == "pt_BR":
						await save_preview(path.get_file().get_basename())
	TranslationServer.set_locale("pt_BR")
	var combat = await open_scene("res://scenes/combat/combate_minigame.tscn")
	for a in combat.actions:
		for b in combat.actions:
			var ab: String = combat.check_result(a, b)
			var ba: String = combat.check_result(b, a)
			require((a == b and ab == "empate") or (a != b and ab != ba), "Combat rules are inconsistent")
	combat.current_enemy_index = combat.BOSS_INDEX
	combat.enemy_max_health = combat.get_enemy_max_health()
	combat.enemy_health = combat.enemy_max_health
	combat.setup_enemy_controls()
	combat.update_health()
	require(combat.enemy_max_health == 3 and combat.get_node("Arena/EnemyArea/EnemyLives").get_child_count() == 3, "Boss must show only three hearts")
	await save_preview("combat_boss")
	var gym = await open_scene("res://scenes/ginastica/GinasticaMinigame.tscn")
	for movement in gym.movements.values():
		movement["audio"] = "res://audio/missing_regression_audio.ogg"
	# Speed up the presentation, while exercising its actual audio/timer flow.
	Engine.time_scale = 30.0
	var deadline := Time.get_ticks_msec() + 15000
	while not gym.can_play and Time.get_ticks_msec() < deadline:
		await process_frame
	Engine.time_scale = 1.0
	require(gym.can_play, "Gym presentation never unlocked play")
	if gym.can_play:
		require(not gym.has_node("Verificar"), "Manual verification button still exists")
		var hand = gym.get_node("Timeline/Hand")
		require(hand.get_child_count() == gym.sequence.size(), "Wrong hand size")
		var card = hand.get_child(0)
		gym.select_card(card)
		card.remove_from_slot()
		await create_timer(0.35).timeout
		require(card.get_parent() == hand and not card.locked, "Card failed to return to hand")
		require(card.position == card.hand_position, "Placement tween moved returned card")
		gym.current_level = 1
		gym.sequence.assign(["cambalhota", "estrela", "giro"])
		gym.setup_slots()
		await gym.setup_hand()
		# One correct and two incorrect cards, with no manual check.
		for movement_id in ["cambalhota", "giro", "estrela"]:
			for candidate in hand.get_children():
				if candidate.movement_id == movement_id:
					gym.select_card(candidate)
					break
		await create_timer(.45).timeout
		require(gym.phase == gym.Phase.ARRANGING, "Wrong sequence did not allow correction")
		require(gym.presentation.played_movements.is_empty(), "Wrong sequence started a performance")
		var slots = gym.get_node("Timeline/HBoxContainer").get_children()
		for i in range(3):
			var border = slots[i].card.get_node_or_null("ContentViewport/Contents/FeedbackBorder")
			require(border != null, "Card has no automatic feedback border")
			if border:
				var color: Color = border.get_theme_stylebox("panel").border_color
				require(color.g > color.r if i == 0 else color.r > color.g, "Feedback color does not match correctness")
		await save_preview("gym_automatic_feedback")
		require(gym.judges.visible and gym.judges.hint_count == 1, "A wrong sequence must show a subtle judge hint")
		var performed_sequence: Array = gym.sequence.duplicate()
		for slot in slots:
			if slot.occupied:
				slot.card.remove_from_slot()
		for movement_id in gym.sequence:
			for candidate in hand.get_children():
				if candidate.movement_id == movement_id:
					gym.select_card(candidate)
					break
		require(not gym.can_play and gym.phase == gym.Phase.CHECKING, "Full slots did not start automatic checking")
		gym.check_sequence()
		await create_timer(.45).timeout
		await save_preview("gym_all_correct")
		Engine.time_scale = 15.0
		require(await wait_for_phase(gym, gym.Phase.PERFORMING), "Correct sequence did not start the floor routine")
		require(not gym.get_node("Timeline").visible and not gym.get_node("CardLayer").visible and gym.get_node("BackButton").visible, "Editing interface remained visible during the performance")
		Engine.time_scale = 1.0
		await create_timer(.8).timeout
		await save_preview("gym_floor_routine")
		Engine.time_scale = 15.0
		require(await wait_for_phase(gym, gym.Phase.ARRANGING), "Next round did not unlock after the routine")
		require(gym.get_node("Timeline").visible and not gym.presentation.visible, "Editing interface did not return after the routine")
		require(gym.presentation.played_movements == performed_sequence, "Athlete did not perform the selected order")
		require(gym.current_level == 2 and gym.judges.hint_count == 1 and not gym.judges.visible, "Correct play must advance once without a judge interruption")
		Engine.time_scale = 1.0
		gym._set_phase(gym.Phase.COMPLETE)
		gym._set_editing_visible(false)
		gym.presentation.show()
		gym.presentation.modulate.a = 1.0
		# Exercise every animation and ensure each restores the original joints.
		var athlete = gym.presentation.athlete
		var baseline: Transform2D = athlete.get_node("Skeleton2D/Body").transform
		for movement_id in gym.movements:
			athlete.play_movement(movement_id)
			Engine.time_scale = 1.0 if capture else 20.0
			await create_timer(.65).timeout
			gym.presentation.movement_label.text = gym.movements[movement_id]["name"]
			await save_preview("pose_" + movement_id)
			await athlete.movement_finished
			require(athlete.get_node("Skeleton2D/Body").transform.is_equal_approx(baseline), "Animation did not restore joints: " + movement_id)
			await process_frame
		Engine.time_scale = 1.0
		# Complete the remaining rounds, including six slots and the final victory.
		gym.presentation.hide()
		gym._set_editing_visible(true)
		gym._set_phase(gym.Phase.ARRANGING)
		Engine.time_scale = 30.0
		var finish_deadline := Time.get_ticks_msec() + 20000
		while is_instance_valid(gym) and Time.get_ticks_msec() < finish_deadline:
			var checkpoint := gym.get_node_or_null("NormalCheckpoint") as Control
			if checkpoint != null:
				var checkpoint_record = checkpoint.get_node_or_null("ArcadeBoard")
				if checkpoint_record != null:
					checkpoint_record.close_button.pressed.emit()
				else:
					checkpoint.get_node("CenterContainer/VBoxContainer/EndlessButton").pressed.emit()
			if gym.can_play:
				for movement_id in gym.sequence:
					for candidate in gym.get_node("Timeline/Hand").get_children():
						if candidate.movement_id == movement_id:
							gym.select_card(candidate)
							break
			await process_frame
		await process_frame
		require(current_scene != null and current_scene.scene_file_path == "res://scenes/ginastica/awards.tscn", "Completing normal mode must reach the podium ceremony")
		var awards_deadline := Time.get_ticks_msec() + 3000
		while (current_scene == null or current_scene.scene_file_path != "res://scenes/ginastica/victory_screen.tscn") and Time.get_ticks_msec() < awards_deadline:
			await process_frame
		require(current_scene.scene_file_path == "res://scenes/ginastica/victory_screen.tscn", "Ceremony must lead to infinite or menu choices")
		Engine.time_scale = 1.0
	# Customization: every selector, garment and color reaches the live SVG avatar.
	var creator = await open_scene("res://scenes/character/character_creator.tscn")
	var editor = creator.get_node("KidsCustomization")
	for part in ["hair", "eyes", "mouth", "nose", "shirt", "pants", "shoe"]:
		var counts := {"hair": 4, "eyes": 3, "mouth": 3, "nose": 2, "shirt": editor.player.SHIRT_STYLE_COUNT, "pants": editor.player.PANTS_STYLE_COUNT, "shoe": editor.player.SHOE_STYLE_COUNT}
		var count: int = counts[part]
		for i in range(count):
			editor._cycle(part, 1, count)
			require(editor.player.get(part + "_index") >= (0 if part == "shoe" else 1), "Invalid customization index")
	editor.player.change_shoe(0)
	editor._refresh()
	require(not editor.player.shoe_l.visible and editor.player.foot_l.visible, "Barefoot option still shows shoes")
	editor._choose_color("skin", 2)
	require(editor.player.foot_l.modulate == editor.player.leg_l_skin.modulate, "Bare feet do not match skin color")
	editor.show_page(3)
	await save_preview("custom_barefoot")
	editor._cycle("shoe", 1, editor.player.SHOE_STYLE_COUNT)
	require(editor.player.shoe_index == 1 and editor.player.shoe_l.visible and not editor.player.foot_l.visible, "Barefoot-to-shoe transition failed")
	editor._cycle("shoe", -1, editor.player.SHOE_STYLE_COUNT)
	require(editor.player.shoe_index == 0, "Previous shoe option does not return to barefoot")
	# Every hairstyle must touch the head and use the selected color shader.
	for style_index in range(1, 5):
		editor.player.change_hair(style_index)
		var hair = editor.player.hair
		var head = editor.player.head_skin
		var hair_rect := Rect2(hair.position - hair.texture.get_size() * hair.scale / 2.0, hair.texture.get_size() * hair.scale)
		var head_rect := Rect2(head.position - head.texture.get_size() / 2.0, head.texture.get_size())
		require(hair_rect.intersects(head_rect), "Hair floats above the head")
		editor.player.set_hair_color(5)
		require(hair.material.get_shader_parameter("hair_color") == editor.player.hair_colors[5], "Hair color did not apply to a style")
		editor.show_page(1)
		await save_preview("hair_style_%d" % style_index)
	# Inspect all six wardrobe combinations with their attached sleeves and waist.
	for style_index in range(1, 7):
		editor.player.change_shirt(style_index)
		editor.player.change_pants(style_index)
		editor.player.change_shoe(style_index)
		var fabric: Image = editor.player.pants_l.texture.get_image()
		# Shorts share the full leg canvas; its midpoint can be below their hem.
		require(fabric.get_pixel(fabric.get_width() / 2, fabric.get_height() / 4).a > .9, "Pants SVG must cover the upper leg: %d" % style_index)
		for pair in [[editor.player.shirt_sleeve_l, editor.player.get_node("Skeleton2D/Body/Arm_L")], [editor.player.shirt_sleeve_r, editor.player.get_node("Skeleton2D/Body/Arm_R")]]:
			var sleeve: Sprite2D = pair[0]
			var shoulder: Node2D = pair[1]
			if sleeve.visible:
				require(sleeve.get_rect().has_point(sleeve.to_local(shoulder.global_position)), "Sleeve does not reach the shoulder: %d" % style_index)
		editor.show_page(3)
		await save_preview("wardrobe_style_%d" % style_index)
	editor.player.change_shoe(0)
	editor._choose_color("shirt", 4)
	require(editor.player.shirt_body.modulate == editor.player.CLOTHING_COLORS[4], "Shirt color did not apply")
	require(editor.player.shirt_sleeve_l.texture != null and editor.player.shoe_l.texture != null, "Missing sleeve or shoe SVG")
	var data = root.get_node("CharacterData")
	var saved: Dictionary = {}
	for key in ["skin_index", "hair_index", "hair_color_index", "eyes_index", "mouth_index", "nose_index", "shirt_index", "pants_index", "shoe_index", "shirt_color_index", "pants_color_index", "shoe_color_index"]:
		saved[key] = data.get(key)
	data.save_character(editor.player)
	var preview_player = load("res://scenes/character/player.tscn").instantiate()
	root.add_child(preview_player)
	data.apply_to_player(preview_player)
	require(preview_player.shirt_color_index == 4 and preview_player.shirt_body.texture == editor.player.shirt_body.texture, "Saved outfit did not transfer to another avatar")
	require(preview_player.shoe_index == 0 and preview_player.foot_l.visible and not preview_player.shoe_l.visible, "Saved barefoot option did not transfer")
	preview_player.free()
	for key in saved:
		data.set(key, saved[key])
	current_scene.free()
	# Release the cursor before the graphical renderer shuts down.
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(0.3).timeout
	await process_frame
	await process_frame
	print("INTERFACE_REGRESSION: ", failures.size(), " failure(s); ", paths.size() * 12, " scene/locale/size combinations and gameplay checks")
	quit(0 if failures.is_empty() else 1)
