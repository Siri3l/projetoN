extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("run")

func require(value: bool, message: String) -> void:
	if not value:
		failures.append(message)
		push_error(message)

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	var access = root.get_node("Accessibility")
	var original: Dictionary = access.options.duplicate()
	change_scene_to_file("res://scenes/ginastica/GinasticaMinigame.tscn")
	await process_frame
	await process_frame
	var gym = current_scene
	if "--capture" in OS.get_cmdline_user_args():
		await create_timer(.3).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/review/gym_accessible.png")
	access.toggle_menu()
	require(paused, "Opening accessibility must pause the lesson")
	require(access.panel.visible and access.shade.visible, "Modal must be visible")
	for control in gym.find_children("*", "BaseButton", true, false):
		require(control.focus_mode == Control.FOCUS_NONE, "Focus must stay in menu")
	for window_size in [Vector2i(1024, 576), Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = window_size
		await process_frame
		require(Rect2(0, 0, 1152, 720).encloses(access.panel.get_global_rect()), "Accessibility panel must fit the canvas")
	access.update_option("contrast", true)
	access.update_option("large_text", true)
	access.update_option("captions", false)
	require(not access.caption.visible, "Captions must be optional")
	for palette in range(4):
		access.update_option("palette", palette)
		require(access.feedback_color(true) != access.feedback_color(false), "Results must use distinct colors")
	access.update_option("reduced_motion", true)
	access.update_option("slow_teaching", true)
	var config := ConfigFile.new()
	require(config.load("user://accessibility.cfg") == OK and config.get_value("accessibility", "slow_teaching", false), "Preferences must persist")
	if "--capture" in OS.get_cmdline_user_args():
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/review/accessibility_menu.png")
	access.toggle_menu()
	require(not paused, "Closing menu must resume the lesson")
	for key in original:
		access.update_option(key, original[key])
	var deadline := Time.get_ticks_msec() + 25000
	while gym.phase != gym.Phase.ARRANGING and Time.get_ticks_msec() < deadline:
		await process_frame
	require(gym.phase == gym.Phase.ARRANGING, "Lesson must resume and reach card selection")
	if gym.phase == gym.Phase.ARRANGING:
		if "--capture" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://tmp/review/gym_accessible.png")
		var card = gym.get_node("Timeline/Hand").get_child(0)
		card.grab_focus()
		var press := InputEventAction.new()
		press.action = "ui_accept"
		press.pressed = true
		Input.parse_input_event(press)
		await process_frame
		var release := InputEventAction.new()
		release.action = "ui_accept"
		release.pressed = false
		Input.parse_input_event(release)
		await create_timer(.4).timeout
		require(card.locked, "Keyboard acceptance must place a card")
		card.remove_from_slot()
		require(not card.locked, "Placed card must be removable")
	current_scene.queue_free()
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	await process_frame
	await process_frame
	print("ACCESSIBILITY_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)
