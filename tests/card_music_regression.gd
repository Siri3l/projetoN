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
	var music = root.get_node("BackgroundMusic")
	music.music_player.stop()
	music.play_music()
	require(music.music_player.playing, "Menu must restart stopped music")
	require(music.music_player.stream.loop, "Menu music must loop")
	music.music_player.seek(maxf(0.0, music.music_player.stream.get_length() - .05))
	await create_timer(.25).timeout
	require(music.music_player.playing, "Track must keep playing after its end")
	music.stop_music()
	await create_timer(1.4).timeout
	require(music.music_player.stream_paused, "Leaving menu must pause music after fade")
	music.play_music()
	require(music.music_player.playing and not music.music_player.stream_paused, "Returning to menu must resume music")
	var access = root.get_node("Accessibility")
	var reduced: bool = access.options.reduced_motion
	access.options.reduced_motion = true
	change_scene_to_file("res://scenes/ginastica/GinasticaMinigame.tscn")
	await process_frame
	await process_frame
	var gym = current_scene
	for movement in gym.movements.values():
		movement.audio = "res://audio/missing_regression_audio.ogg"
	var deadline := Time.get_ticks_msec() + 15000
	while not gym.can_play and Time.get_ticks_msec() < deadline:
		await process_frame
	require(gym.can_play, "Lesson must reach card selection")
	var card = gym.get_node("Timeline/Hand").get_child(0)
	require(card.movement_image.get_viewport() == card.content_viewport, "Artwork must be rendered into the card surface")
	require(card.movement_name.get_viewport() == card.content_viewport, "Text must be rendered into the same card surface")
	require(card.card_texture.texture == card.content_viewport.get_texture(), "Perspective must use the composed card texture")
	require(card.content_viewport.size == Vector2i((card.size * card.render_density).round()) and card.render_density >= 2, "Card surface must render above display resolution for sharp text")
	var hand_size: Vector2 = card.size
	var first_slot: Control = gym.get_node("Timeline/HBoxContainer").get_child(0)
	require(first_slot.size == hand_size, "Slots and hand cards must have identical dimensions")
	card.grab_focus()
	card.show_feedback(false)
	var feedback: Panel = card.get_node("ContentViewport/Contents/FeedbackBorder")
	require(feedback.get_viewport() == card.content_viewport and card.focus_border.get_viewport() == card.content_viewport, "Feedback and keyboard focus must rotate with the composed card surface")
	require(card.get_theme_stylebox("focus") is StyleBoxEmpty, "Card must not draw a second flat focus outline")
	card.card_texture.material.set_shader_parameter("x_rot", 14.0)
	card.card_texture.material.set_shader_parameter("y_rot", -12.0)
	if "--capture" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute("res://tmp/review")
		var surface: Image = card.content_viewport.get_texture().get_image()
		require(not surface.is_empty() and surface.get_pixel(76, 90).a > 0.0, "Composed surface must contain visible artwork")
		surface.save_png("res://tmp/review/card_surface.png")
		root.get_texture().get_image().save_png("res://tmp/review/card_tilt.png")
	gym.select_card(card)
	await create_timer(.35).timeout
	require(card.size == hand_size and card.size == first_slot.size, "Placement must preserve the card size")
	require(is_zero_approx(first_slot.self_modulate.a) and not first_slot.get_node("Number").visible, "Occupied slot must not leave a border or number behind the card")
	require(card.content_viewport.size == Vector2i((card.size * card.render_density).round()), "Surface must resize when placing the card: %s / %s at %s" % [card.content_viewport.size, card.size, card.render_density])
	card.remove_from_slot()
	require(card.size == hand_size and first_slot.get_node("Number").visible and is_equal_approx(first_slot.self_modulate.a, 1.0), "Returning the card must restore the empty slot")
	require(card.content_viewport.size == Vector2i((card.original_size * card.render_density).round()), "Surface must restore its hand dimensions")
	access.options.reduced_motion = reduced
	current_scene.queue_free()
	Input.set_custom_mouse_cursor(null)
	music._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("CARD_MUSIC_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)
