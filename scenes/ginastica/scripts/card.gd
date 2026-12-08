extends Button

const ART := preload("res://scripts/ui/svg_art.gd")
const SVG_STYLE := preload("res://scripts/ui/svg_style.gd")

@export var angle_x_max: float = 15.0
@export var angle_y_max: float = 15.0
@onready var movement_image: TextureRect = $ContentViewport/Contents/MovementImage
@onready var movement_name: Label = $ContentViewport/Contents/MovementName
@onready var content_viewport: SubViewport = $ContentViewport
@export_category("Oscillator")

var hand_position: Vector2
var original_size: Vector2
var original_position: Vector2
var original_parent: Node
var current_slot = null
var locked := false

var tween_rot: Tween
var tween_hover: Tween
var tween_handle: Tween
var feedback_shake: Tween

var last_mouse_pos: Vector2
var mouse_velocity: Vector2
var dragging := false
var suppress_click_until := 0
var hand_index := 0
var render_density := 2.0

@export var movement_id: String = ""

@onready var card_texture: TextureRect = $CardTexture
@onready var surface: Control = $ContentViewport/Contents
var focus_border: Panel
@onready var collision_shape = $DestroyArea/CollisionShape2D


func _ready() -> void:
	get_tree().root.size_changed.connect(func(): setup_card_contents.call_deferred())
	resized.connect(func(): setup_card_contents.call_deferred())
	Accessibility.changed.connect(_refresh_accessible_feedback)
	angle_x_max = deg_to_rad(angle_x_max)
	angle_y_max = deg_to_rad(angle_y_max)

	original_position = position
	original_size = size
	collision_shape.set_deferred("disabled", true)

	pressed.connect(_activate_card)
	focus_border = Panel.new()
	focus_border.name = "FocusBorder"
	focus_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_border.add_theme_stylebox_override("panel", SVG_STYLE.new(Color.TRANSPARENT, Color("#ffdc70"), 5, 10))
	surface.add_child(focus_border)
	focus_border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	focus_border.hide()
	setup_movement()
	setup_card_contents()
	print("[Card] Pronta:", name, "| Movimento:", movement_id)
func setup_card_contents():
	card_texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_texture.texture = content_viewport.get_texture()
	# Render background, artwork and text together before applying perspective.
	var density_factor := 1.0 if preload("res://scenes/menu/menu_look.gd").uses_touch_layout() else 2.0
	render_density = density_factor * clampf(get_viewport().get_stretch_transform().get_scale().abs().x, 1.0, 2.0)
	content_viewport.size = Vector2i((size * render_density).round())
	$ContentViewport/Contents.size = size
	$ContentViewport/Contents.scale = Vector2.ONE * render_density
	card_texture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	card_texture.material.set_shader_parameter("rect_size", size)
	pivot_offset = size / 2.0

	movement_image.set_anchors_preset(Control.PRESET_TOP_LEFT)
	movement_image.position = Vector2(10, 10)
	movement_image.size = Vector2(
		size.x - 20,
		size.y - 106
	)

	movement_name.set_anchors_preset(Control.PRESET_TOP_LEFT)
	movement_name.position = Vector2(
		10,
		size.y - 84
	)
	movement_name.size = Vector2(
		size.x - 20,
		80
	)
	if size.x > size.y * 1.7:
		movement_image.position = Vector2(6, 8)
		movement_image.size = Vector2(88, size.y - 16)
		movement_name.position = Vector2(100, 4)
		movement_name.size = Vector2(size.x - 106, size.y - 8)
	if get_tree().current_scene.sandbox_mode:
		movement_name.hide()
		movement_image.position = Vector2(8, 6)
		movement_image.size = size - Vector2(16, 12)
func setup_movement():
	var game = get_tree().current_scene

	if not game.movements.has(movement_id):
		print("[Card] Movimento não encontrado:", movement_id)
		return

	var movement = game.movements[movement_id]

	movement_name.text = "GYM_CARD_" + movement_id.to_upper()
	set_meta("spoken_label", tr(str(movement["name"])))
	movement_name.add_theme_font_override("font", Accessibility.interface_font)
	movement_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var image_path: String = str(movement["image"])

	if ResourceLoader.exists(image_path):
		movement_image.texture = load(image_path)
		movement_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		movement_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

		print("[Card] Imagem carregada:", image_path)
func _activate_card() -> void:
	if dragging or Time.get_ticks_msec() < suppress_click_until:
		return
	if not get_tree().current_scene.can_play:
		return
	if locked:
		remove_from_slot()
	else:
		get_tree().current_scene.select_card(self)

func stop_motion() -> void:
	for tween in [tween_hover, tween_rot, tween_handle]:
		if tween and tween.is_running():
			tween.kill()
	scale = Vector2.ONE
	card_texture.material.set_shader_parameter("x_rot", 0.0)
	card_texture.material.set_shader_parameter("y_rot", 0.0)

func _get_drag_data(at_position: Vector2) -> Variant:
	var game = get_tree().current_scene
	if not game.can_play or game.sandbox_mode:
		return null
	stop_motion()
	dragging = true
	suppress_click_until = Time.get_ticks_msec() + 200
	var preview := Control.new()
	var face := TextureRect.new()
	preview.add_child(face)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.texture = content_viewport.get_texture()
	face.position = -at_position
	face.size = size
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_drag_preview(preview)
	modulate.a = .3
	return {"type": "gym_card", "card": self}

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and dragging:
		dragging = false
		modulate.a = 1.0
		suppress_click_until = Time.get_ticks_msec() + 100

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("type") == "gym_card" and is_instance_valid(data.get("card")) and data.card != self and get_tree().current_scene.can_play

func _drop_data(_position: Vector2, data: Variant) -> void:
	if locked:
		get_tree().current_scene.move_card(data.card, current_slot)
	elif data.card.locked:
		data.card.remove_from_slot()
func _on_gui_input(event: InputEvent) -> void:
	if Accessibility.options.reduced_motion:
		return

	if locked or dragging:
		return

	if preload("res://scenes/menu/menu_look.gd").uses_touch_layout() or not event is InputEventMouseMotion:
		return

	var mouse_pos: Vector2 = get_local_mouse_position()
	var _diff: Vector2 = (position + size) - mouse_pos

	var lerp_val_x: float = remap(mouse_pos.x, 0.0, size.x, 0, 1)
	var lerp_val_y: float = remap(mouse_pos.y, 0.0, size.y, 0, 1)

	var rot_x: float = rad_to_deg(
		lerp_angle(-angle_x_max, angle_x_max, lerp_val_x)
	)

	var rot_y: float = rad_to_deg(
		lerp_angle(angle_y_max, -angle_y_max, lerp_val_y)
	)

	card_texture.material.set_shader_parameter("x_rot", rot_y)
	card_texture.material.set_shader_parameter("y_rot", rot_x)

func _on_mouse_entered() -> void:
	if preload("res://scenes/menu/menu_look.gd").uses_touch_layout():
		return
	focus_border.show()
	if Accessibility.options.reduced_motion or locked or dragging or not get_tree().current_scene.can_play:
		return

	if tween_hover and tween_hover.is_running():
		tween_hover.kill()

	tween_hover = create_tween()
	tween_hover.set_ease(Tween.EASE_OUT)
	tween_hover.set_trans(Tween.TRANS_ELASTIC)
	tween_hover.set_parallel(true)

	tween_hover.tween_property(self, "scale", Vector2(1.06, 1.06), 0.2)
	tween_hover.tween_property(self, "position:y", hand_position.y - 12.0, 0.2)

	z_index = 100
func _on_mouse_exited() -> void:
	focus_border.hide()
	if locked:
		return
	stop_motion()

	if tween_rot and tween_rot.is_running():
		tween_rot.kill()

	tween_rot = create_tween()
	tween_rot.set_ease(Tween.EASE_OUT)
	tween_rot.set_trans(Tween.TRANS_BACK)
	tween_rot.set_parallel(true)

	tween_rot.tween_property(card_texture.material, "shader_parameter/x_rot", 0.0, 0.5)
	tween_rot.tween_property(card_texture.material, "shader_parameter/y_rot", 0.0, 0.5)

	if tween_hover and tween_hover.is_running():
		tween_hover.kill()

	tween_hover = create_tween()
	tween_hover.set_ease(Tween.EASE_OUT)
	tween_hover.set_trans(Tween.TRANS_ELASTIC)
	tween_hover.set_parallel(true)

	tween_hover.tween_property(self, "scale", Vector2.ONE, 0.4)
	tween_hover.tween_property(self, "position", hand_position, 0.4)

	z_index = hand_index
func remove_from_slot():
	if not get_tree().current_scene.can_play:
		return
	get_tree().current_scene._dismiss_hint()
	UISounds.play_slider()
	stop_motion()
	clear_feedback()
	dragging = false
	modulate = Color.WHITE
	print("[Card] Removendo do slot:", name)

	if current_slot != null:
		current_slot.remove_card()

	current_slot = null
	locked = false

	var hand = get_tree().current_scene.get_node("Timeline/Hand")

	reparent(hand, true)

	custom_minimum_size = original_size
	size = original_size
	setup_card_contents()
	resize_contents_to_card()
	scale = Vector2.ONE
	rotation = 0.0
	z_index = 0

	get_tree().current_scene.organize_hand()
	set_meta("spoken_label", tr(movement_name.text))

	print("[Card] Voltou para a mão:", name)


func show_feedback(correct: bool) -> void:
	clear_feedback()
	set_meta("feedback_correct", correct)
	var border := Panel.new()
	border.name = "FeedbackBorder"
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface.add_child(border)
	border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var color: Color = Accessibility.feedback_color(correct)
	var style := SVG_STYLE.new(Color.TRANSPARENT, color, 6, 10)
	border.add_theme_stylebox_override("panel", style)
	var badge := Panel.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border.add_child(badge)
	badge.position = Vector2(size.x - 36, 4)
	badge.size = Vector2(32, 32)
	badge.add_theme_stylebox_override("panel", SVG_STYLE.new(color, Color.TRANSPARENT, 0, 8))
	var symbol := preload("res://assets/ui/theme/confirm.svg") if correct else preload("res://assets/ui/theme/cross.svg")
	ART.background(badge, symbol)
	set_meta("spoken_label", tr(movement_name.text) + ". " + tr("GYM_CARD_RETURN"))
	if not correct:
		var return_picture := TextureRect.new()
		return_picture.name = "ReturnToHandHint"
		return_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		return_picture.texture = load("res://assets/ui/return_card.svg")
		return_picture.position = Vector2(4, 4)
		return_picture.size = Vector2(44, 34)
		return_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		return_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		return_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		border.add_child(return_picture)
		if not Accessibility.options.reduced_motion:
			feedback_shake = create_tween()
			for angle in [-.07, .07, -.035, 0.0]:
				feedback_shake.tween_property(self, "rotation", angle, .09)


func clear_feedback() -> void:
	if feedback_shake and feedback_shake.is_running():
		feedback_shake.kill()
		rotation = 0.0
	if has_meta("feedback_correct"):
		remove_meta("feedback_correct")
	var border := surface.get_node_or_null("FeedbackBorder")
	if border:
		surface.remove_child(border)
		border.queue_free()

func _refresh_accessible_feedback() -> void:
	if has_meta("feedback_correct"):
		show_feedback(bool(get_meta("feedback_correct")))
	if Accessibility.options.reduced_motion:
		if tween_hover and tween_hover.is_running():
			tween_hover.kill()
		scale = Vector2.ONE
		card_texture.material.set_shader_parameter("x_rot", 0.0)
		card_texture.material.set_shader_parameter("y_rot", 0.0)

func resize_contents_to_card():
	setup_card_contents()
