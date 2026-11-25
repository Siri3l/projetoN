extends Control

const LOOK = preload("res://scenes/menu/menu_look.gd")
const PLAYGROUND = preload("res://scenes/parquinho/playground.gd")
const PLAYER = preload("res://scenes/character/player.tscn")
const MAIN_MENU := "res://scenes/menu/main_menu.tscn"
const SPEED := 255.0
const GRAVITY := 1050.0
const JUMP := 440.0
const BIG_JUMP := 625.0
const SLIDE_SPEED := 370.0
const AVATAR_ORIGIN := Vector2(282, 630)
const REST_POSE := [0, 0, 0, 0, 0, 0, 0]

var playground: Node2D
var avatar: Node2D
var hint: Label
var feet := Vector2(92, PLAYGROUND.LANDING)
var fall_speed := 0.0
var grounded := true
var grown := false
var jump_requested := false
var stride := 0.0
var slide_progress := -1.0
var leaving := false

func _ready() -> void:
	var canvas := LOOK.canvas(self)
	canvas.clip_contents = true
	playground = PLAYGROUND.new()
	canvas.add_child(playground)
	avatar = PLAYER.instantiate()
	playground.add_child(avatar)
	CharacterData.apply_to_player(avatar)
	avatar.get_node("AnimationPlayer").stop()
	_update_avatar(0)

	var heading := LOOK.label(canvas, "PLAYGROUND_TITLE", Rect2(156, 24, 840, 68), 52)
	heading.name = "Title"
	var instructions := LOOK.label(canvas, "PLAYGROUND_TOUCH" if LOOK.uses_touch_layout() else "PLAYGROUND_CONTROLS", Rect2(132, 96, 888, 42), 25)
	instructions.name = "Controls"
	hint = LOOK.label(canvas, "PLAYGROUND_FIND_STAR", Rect2(132, 141, 888, 42), 25)
	hint.name = "Hint"
	var back := Button.new()
	back.position = Vector2(1064, 24)
	LOOK.close_button(back, "KEY_BACK_TO_MENU")
	back.pressed.connect(_return_to_menu)
	canvas.add_child(back)
	if LOOK.uses_touch_layout():
		_add_touch_button(canvas, Vector2(22, 626), 0, "ui_left")
		_add_touch_button(canvas, Vector2(140, 626), 180, "ui_right")
		var jump := _add_touch_button(canvas, Vector2(1024, 626), 90, "")
		jump.pressed.connect(func(): jump_requested = true)
	UISounds.connect_buttons(self)

func _add_touch_button(canvas: Control, at: Vector2, angle: float, action: String) -> TouchScreenButton:
	var button := TouchScreenButton.new()
	button.position = at
	button.action = action
	var hit := RectangleShape2D.new()
	hit.size = Vector2(104, 88)
	button.shape = hit
	button.shape_centered = false
	button.position += hit.size / 2
	canvas.add_child(button)
	var plate := Panel.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.position = -hit.size / 2
	plate.size = hit.size
	plate.add_theme_stylebox_override("panel", LOOK.box(LOOK.PAPER))
	button.add_child(plate)
	var arrow := TextureRect.new()
	arrow.texture = preload("res://assets/ui/mode_back.svg")
	arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arrow.size = Vector2(56, 56)
	arrow.pivot_offset = arrow.size / 2
	arrow.position = (plate.size - arrow.size) / 2
	arrow.rotation_degrees = angle
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(arrow)
	button.pressed.connect(func(): plate.modulate = Color("#f5ce71"))
	button.released.connect(func(): plate.modulate = Color.WHITE)
	return button

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_return_to_menu()
	elif event.keycode in [KEY_SPACE, KEY_UP, KEY_W]:
		jump_requested = true
		get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	if leaving:
		return
	if slide_progress >= 0.0:
		_ride_slide(delta)
		return

	var left := Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A)
	var right := Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D)
	var direction := float(right) - float(left)
	feet.x = clampf(feet.x + direction * SPEED * delta, 23, 1129)
	if jump_requested and grounded:
		fall_speed = -BIG_JUMP if grown else -JUMP
	jump_requested = false
	_land_on_surface(delta)
	if not grown and Rect2(feet - Vector2(26, 82), Vector2(52, 87)).has_point(PLAYGROUND.STAR_POSITION):
		grown = true
		playground.collect_star()
		hint.text = "PLAYGROUND_REACH_SLIDE"
		UISounds.play_feedback(true)
	if grounded and feet.y == PLAYGROUND.TOWER.position.y and feet.x >= PLAYGROUND.SLIDE_ENTRANCE.x:
		slide_progress = 0.0
		hint.text = "PLAYGROUND_SLIDING"
		UISounds.play_feedback(true)

	stride += delta * 15.0 * direction
	_update_avatar(sin(stride) * .34 if grounded and direction != 0 else 0.0)

func _land_on_surface(delta: float) -> void:
	fall_speed += GRAVITY * delta
	var next_y := feet.y + fall_speed * delta
	grounded = false
	if fall_speed >= 0.0:
		for deck: Rect2 in PLAYGROUND.SURFACES:
			var top := deck.position.y
			if feet.x >= deck.position.x and feet.x <= deck.end.x and feet.y <= top and next_y >= top:
				feet.y = top
				fall_speed = 0.0
				grounded = true
				return
	feet.y = next_y

func _update_avatar(step: float) -> void:
	var avatar_size := .142 if grown else .093
	avatar.scale = Vector2.ONE * avatar_size
	avatar.position = feet - AVATAR_ORIGIN * avatar_size
	if Accessibility.options.reduced_motion:
		step = 0.0
	if slide_progress >= 0.0:
		avatar._blend_pose(1.0, REST_POSE, [-.28, -.42, .55, -.5, -.64, 32, 42], "slide")
	elif not grounded:
		avatar._blend_pose(1.0, REST_POSE, [0, .55, -.55, -.22, .22, 0, 0], "jump")
	else:
		avatar._blend_pose(1.0, REST_POSE, [0, step, -step, -step, step, 0, 0], "walk")

func _ride_slide(delta: float) -> void:
	var track: Curve2D = playground.slide
	slide_progress = minf(track.get_baked_length(), slide_progress + SLIDE_SPEED * delta)
	feet = track.sample_baked(slide_progress)
	_update_avatar(0)
	if slide_progress >= track.get_baked_length():
		_return_to_menu()

func _return_to_menu() -> void:
	if leaving:
		return
	leaving = true
	get_tree().change_scene_to_file(MAIN_MENU)
