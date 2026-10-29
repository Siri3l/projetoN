extends Button

@export var angle_x_max: float = 15.0
@export var angle_y_max: float = 15.0
@export var max_offset_shadow: float = 50.0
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
var original_shadow_position: Vector2
var original_shadow_size: Vector2

var tween_rot: Tween
var tween_hover: Tween
var tween_destroy: Tween
var tween_handle: Tween

var last_mouse_pos: Vector2
var mouse_velocity: Vector2
var dragging := false
var suppress_click_until := 0
var hand_index := 0
var render_density := 2.0

@export var movement_id: String = ""

@onready var card_texture: TextureRect = $CardTexture
@onready var shadow = $Shadow
@onready var collision_shape = $DestroyArea/CollisionShape2D


func _ready() -> void:
	get_tree().root.size_changed.connect(func(): setup_card_contents.call_deferred())
	resized.connect(func(): setup_card_contents.call_deferred())
	Accessibility.changed.connect(_refresh_accessible_feedback)
	angle_x_max = deg_to_rad(angle_x_max)
	angle_y_max = deg_to_rad(angle_y_max)

	original_position = position
	original_size = size
	original_shadow_position = shadow.position
	original_shadow_size = shadow.size
	collision_shape.set_deferred("disabled", true)

	pressed.connect(_activate_card)
	setup_movement()
	setup_card_contents()
	print("[Card] Pronta:", name, "| Movimento:", movement_id)
func setup_card_contents():
	card_texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_texture.texture = content_viewport.get_texture()
	# Render background, artwork and text together before applying perspective.
	render_density = clampf(get_viewport().get_stretch_transform().get_scale().abs().x * 2.0, 2.0, 4.0)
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
		movement_image.size = Vector2(64, size.y - 16)
		movement_name.position = Vector2(76, 4)
		movement_name.size = Vector2(size.x - 82, size.y - 8)
func reset_shadow():
	shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shadow.offset_top = 24
	shadow.offset_bottom = 24
func setup_movement():
	var game = get_tree().current_scene

	if not game.movements.has(movement_id):
		print("[Card] Movimento não encontrado:", movement_id)
		return

	var movement = game.movements[movement_id]

	movement_name.text = "GYM_CARD_" + movement_id.to_upper()
	tooltip_text = tr(str(movement["name"]))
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

func _process(delta: float) -> void:
	handle_shadow(delta)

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
func destroy() -> void:
	card_texture.use_parent_material = true
	if tween_destroy and tween_destroy.is_running():
		tween_destroy.kill()
	tween_destroy = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween_destroy.tween_property(material, "shader_parameter/dissolve_value", 0.0, 2.0).from(1.0)
	tween_destroy.parallel().tween_property(shadow, "self_modulate:a", 0.0, 1.0)


func handle_shadow(_delta: float) -> void:
	if locked:
		shadow.position = original_shadow_position
		return

	var center: Vector2 = get_viewport_rect().size / 2.0
	var distance: float = global_position.x - center.x
	
	shadow.position.x = lerp(
		0.0,
		-sign(distance) * max_offset_shadow,
		abs(distance / center.x)
	)

func _on_gui_input(event: InputEvent) -> void:
	if Accessibility.options.reduced_motion:
		return

	if locked or dragging:
		return

	if not event is InputEventMouseMotion:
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
	reset_shadow()
	resize_contents_to_card()
	scale = Vector2.ONE
	rotation = 0.0
	z_index = 0

	get_tree().current_scene.organize_hand()
	tooltip_text = tr(movement_name.text)

	print("[Card] Voltou para a mão:", name)


func show_feedback(correct: bool) -> void:
	clear_feedback()
	set_meta("feedback_correct", correct)
	var border := Panel.new()
	border.name = "FeedbackBorder"
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(border)
	border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	style.bg_color = Color.TRANSPARENT
	style.border_color = Accessibility.feedback_color(correct)
	style.set_border_width_all(6)
	style.set_corner_radius_all(10)
	border.add_theme_stylebox_override("panel", style)
	var badge := Label.new()
	border.add_child(badge)
	badge.position = Vector2(size.x - 36, 4)
	badge.size = Vector2(32, 32)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.text = "✓" if correct else "×"
	tooltip_text = tr(movement_name.text) + ". " + tr("GYM_CARD_RETURN")
	badge.add_theme_font_size_override("font_size", 26)
	badge.add_theme_color_override("font_color", Color.WHITE)
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = style.border_color
	badge_style.set_corner_radius_all(8)
	badge.add_theme_stylebox_override("normal", badge_style)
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


func clear_feedback() -> void:
	if has_meta("feedback_correct"):
		remove_meta("feedback_correct")
	var border := get_node_or_null("FeedbackBorder")
	if border:
		remove_child(border)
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
