extends SceneTree

const MENU := "res://scenes/menu/main_menu.tscn"
const LEVEL := "res://scenes/parquinho/parquinho.tscn"
const PLAYGROUND = preload("res://scenes/parquinho/playground.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func require(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func click_title(title: Control) -> void:
	var center := title.get_global_transform_with_canvas() * (title.size / 2.0)
	var motion := InputEventMouseMotion.new()
	motion.position = center
	root.push_input(motion, true)
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.position = center
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		root.push_input(click, true)
	await process_frame
	await process_frame

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func move_right_to(level: Node, target: float, jump := false) -> void:
	key(KEY_RIGHT, true)
	if jump:
		key(KEY_SPACE, true)
	for i in range(180):
		await physics_frame
		if level.feet.x >= target:
			break
	key(KEY_RIGHT, false)
	if jump:
		key(KEY_SPACE, false)

func wait_for_landing(level: Node) -> void:
	for i in range(100):
		await physics_frame
		if level.grounded:
			return

func capture(label: String) -> void:
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/playground_" + label + ".png")

func run() -> void:
	root.size = Vector2i(1152, 720)
	TranslationServer.set_locale("pt_BR")
	change_scene_to_file(MENU)
	await process_frame
	await process_frame
	var title: Control = current_scene.title
	for i in range(2):
		await click_title(title)
		require(current_scene.scene_file_path == MENU, "The secret must stay closed before the third click")
	await click_title(title)
	require(current_scene.scene_file_path == LEVEL, "The third click must open the playground")
	if current_scene.scene_file_path != LEVEL:
		quit(1)
		return

	var level := current_scene
	var avatar: Node2D = level.avatar
	var small_scale: float = avatar.scale.x
	await capture("start")
	await move_right_to(level, 148)
	await move_right_to(level, 260, true)
	await wait_for_landing(level)
	require(level.feet.y == PLAYGROUND.FIRST_DECK.position.y, "The first deck must be reachable at normal size")
	await move_right_to(level, 347)
	await move_right_to(level, 502, true)
	await wait_for_landing(level)
	require(level.feet.y == PLAYGROUND.SECOND_DECK.position.y, "The second deck must be reachable at normal size")
	require(level.grown and avatar.scale.x > small_scale, "Picking up the star must grow the avatar")
	await capture("grown")
	await move_right_to(level, 556)
	await move_right_to(level, 737, true)
	await wait_for_landing(level)
	require(level.feet.y == PLAYGROUND.TOWER.position.y, "The higher jump must reach the tower")
	await move_right_to(level, 884)
	require(level.slide_progress >= 0.0, "Walking into the slide must start the ride")
	await capture("slide")
	await create_timer(2.0).timeout
	require(current_scene.scene_file_path == MENU, "Finishing the slide must return to the main menu")
	if current_scene.scene_file_path == MENU:
		await click_title(current_scene.title)
		require(current_scene.scene_file_path == MENU, "Returning to the menu must reset the click count")
	current_scene.free()
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.3).timeout
	print("PARQUINHO_REGRESSION: %d failure(s)" % failures)
	quit(0 if failures == 0 else 1)
