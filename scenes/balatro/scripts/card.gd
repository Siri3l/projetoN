extends Button

@export var angle_x_max: float = 15.0
@export var angle_y_max: float = 15.0
@export var max_offset_shadow: float = 50.0
@onready var movement_image: TextureRect = $MovementImage
@onready var movement_name: Label = $MovementName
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

@export var movement_id: String = ""

@onready var card_texture: TextureRect = $CardTexture
@onready var shadow = $Shadow
@onready var collision_shape = $DestroyArea/CollisionShape2D


func _ready() -> void:
	angle_x_max = deg_to_rad(angle_x_max)
	angle_y_max = deg_to_rad(angle_y_max)

	original_position = position
	original_size = size
	original_shadow_position = shadow.position
	original_shadow_size = shadow.size
	collision_shape.set_deferred("disabled", true)

	setup_movement()
	setup_card_contents()
	print("[Card] Pronta:", name, "| Movimento:", movement_id)
func setup_card_contents():
	card_texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	movement_image.set_anchors_preset(Control.PRESET_TOP_LEFT)
	movement_image.position = Vector2(10, 10)
	movement_image.size = Vector2(
		size.x - 20,
		size.y - 90
	)

	movement_name.set_anchors_preset(Control.PRESET_TOP_LEFT)
	movement_name.position = Vector2(
		10,
		size.y - 75
	)
	movement_name.size = Vector2(
		size.x - 20,
		65
	)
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

	movement_name.text = str(movement["name"])

	var image_path: String = str(movement["image"])

	if ResourceLoader.exists(image_path):
		movement_image.texture = load(image_path)
		movement_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		movement_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

		print("[Card] Imagem carregada:", image_path)
func _process(delta: float) -> void:
	handle_shadow(delta)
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

func handle_mouse_click(event: InputEventMouseButton):
	if event.button_index != MOUSE_BUTTON_LEFT:
		return

	if not event.is_pressed():
		return

	if not get_tree().current_scene.can_play:
		print("[Card] Aguarde a professora.")
		return

	if locked:
		remove_from_slot()
		return

	print("[Card] Clicou:", name)

	get_tree().current_scene.select_card(self)
func return_to_hand():
	print("[Card] Voltando para a mão:", name)

	locked = false
	current_slot = null

	var hand = get_tree().current_scene.get_node("Timeline/Hand")

	reparent(hand, false)

	size = original_size
	custom_minimum_size = original_size
	scale = Vector2.ONE
	rotation = 0.0
	z_index = 0

	get_tree().current_scene.organize_hand()

	print("[Card] Voltou para a mão:", name)
func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		handle_mouse_click(event)
		return

	if locked:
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
	if locked or not get_tree().current_scene.can_play:
		return

	if tween_hover and tween_hover.is_running():
		tween_hover.kill()

	tween_hover = create_tween()
	tween_hover.set_ease(Tween.EASE_OUT)
	tween_hover.set_trans(Tween.TRANS_ELASTIC)
	tween_hover.set_parallel(true)

	tween_hover.tween_property(self, "scale", Vector2(1.2, 1.2), 0.4)
	tween_hover.tween_property(self, "position:y", hand_position.y - 60.0, 0.4)

	z_index = 100
func _on_mouse_exited() -> void:
	if locked:
		return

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

	z_index = 0
func place_card_in_slot(card, slot):
	if slot.occupied:
		return

	if not slot.receive_card(card):
		return

	if card.tween_hover and card.tween_hover.is_running():
		card.tween_hover.kill()

	if card.tween_rot and card.tween_rot.is_running():
		card.tween_rot.kill()

	card.current_slot = slot
	card.locked = true

	card.reparent($Timeline/CardLayer, true)

	card.size = slot.size
	card.custom_minimum_size = slot.size
	card.setup_card_contents()
	
	card.scale = Vector2.ONE
	card.rotation = 0.0
	card.z_index = 10

	var target_position: Vector2 = slot.global_position

	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)

	tween.tween_property(
		card,
		"global_position",
		target_position,
		0.25
	)

	await tween.finished

	if card.current_slot == slot and card.locked:
		card.global_position = target_position
		card.rotation = 0.0
		card.scale = Vector2.ONE

	print("[CardLayer] Carta fixada:", card.name, "->", slot.name)
func is_mouse_over_hand() -> bool:
	var hand = get_tree().current_scene.get_node("Timeline/Hand")
	var rect = Rect2(hand.global_position, hand.size)

	return rect.has_point(get_global_mouse_position())
func remove_from_slot():
	if not get_tree().current_scene.can_play:
		return
	if tween_handle and tween_handle.is_running():
		tween_handle.kill()
	print("[Card] Removendo do slot:", name)

	if current_slot != null:
		current_slot.remove_card()

	current_slot = null
	locked = false

	var hand = get_tree().current_scene.get_node("Timeline/Hand")

	reparent(hand, false)

	size = original_size
	custom_minimum_size = original_size
	setup_card_contents()
	reset_shadow()
	resize_contents_to_card()
	scale = Vector2.ONE
	rotation = 0.0
	z_index = 0

	get_tree().current_scene.organize_hand()

	print("[Card] Voltou para a mão:", name)


func show_feedback(correct: bool) -> void:
	clear_feedback()
	var border := Panel.new()
	border.name = "FeedbackBorder"
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(border)
	border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	style.bg_color = Color.TRANSPARENT
	style.border_color = Color("#24945c") if correct else Color("#d84343")
	style.set_border_width_all(6)
	style.set_corner_radius_all(10)
	border.add_theme_stylebox_override("panel", style)
	var badge := Label.new()
	border.add_child(badge)
	badge.position = Vector2(size.x - 36, 4)
	badge.size = Vector2(32, 32)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.text = "✓" if correct else "×"
	badge.add_theme_font_size_override("font_size", 26)
	badge.add_theme_color_override("font_color", Color.WHITE)
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = style.border_color
	badge_style.set_corner_radius_all(8)
	badge.add_theme_stylebox_override("normal", badge_style)


func clear_feedback() -> void:
	var border := get_node_or_null("FeedbackBorder")
	if border:
		remove_child(border)
		border.queue_free()
func resize_contents_to_card():
	card_texture.position = Vector2.ZERO
	card_texture.size = size

	movement_image.position = Vector2(10, 10)
	movement_image.size = Vector2(
		size.x - 20,
		size.y - 90
	)

	movement_name.position = Vector2(
		10,
		size.y - 75
	)

	movement_name.size = Vector2(
		size.x - 20,
		65
	)

	shadow.position.y = size.y - 5
