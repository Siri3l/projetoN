extends Button

@export var angle_x_max: float = 15.0
@export var angle_y_max: float = 15.0
@export var max_offset_shadow: float = 50.0

@export_category("Oscillator")
@export var spring: float = 150.0
@export var damp: float = 10.0
@export var velocity_multiplier: float = 2.0

var displacement: float = 0.0 
var oscillator_velocity: float = 0.0

var tween_rot: Tween
var tween_hover: Tween
var tween_destroy: Tween
var tween_handle: Tween

var last_mouse_pos: Vector2
var mouse_velocity: Vector2
var following_mouse: bool = false
var last_pos: Vector2
var velocity: Vector2
@export var movement_id: String = ""

var original_position: Vector2
var original_parent: Node
var current_slot = null
var locked := false


@onready var card_texture: TextureRect = $CardTexture
@onready var shadow = $Shadow
@onready var collision_shape = $DestroyArea/CollisionShape2D


func _ready() -> void:
	angle_x_max = deg_to_rad(angle_x_max)
	angle_y_max = deg_to_rad(angle_y_max)

	original_position = position
	original_parent = get_parent()

	collision_shape.set_deferred("disabled", true)

	print("[Card] Pronta:", name, "| Movimento:", movement_id)
func _process(delta: float) -> void:
	rotate_velocity(delta)
	follow_mouse(delta)
	handle_shadow(delta)
	
func destroy() -> void:
	card_texture.use_parent_material = true
	if tween_destroy and tween_destroy.is_running():
		tween_destroy.kill()
	tween_destroy = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween_destroy.tween_property(material, "shader_parameter/dissolve_value", 0.0, 2.0).from(1.0)
	tween_destroy.parallel().tween_property(shadow, "self_modulate:a", 0.0, 1.0)

func rotate_velocity(delta: float) -> void:
	if not following_mouse: return
	var center_pos: Vector2 = global_position - (size/2.0)
	# Compute the velocity
	velocity = (position - last_pos) / delta
	last_pos = position
	
	oscillator_velocity += velocity.normalized().x * velocity_multiplier
	
	# Oscillator stuff
	var force = -spring * displacement - damp * oscillator_velocity
	oscillator_velocity += force * delta
	displacement += oscillator_velocity * delta
	
	rotation = displacement

func handle_shadow(_delta: float) -> void:
	# Y position is enver changed.
	# Only x changes depending on how far we are from the center of the screen
	var center: Vector2 = get_viewport_rect().size / 2.0
	var distance: float = global_position.x - center.x
	
	shadow.position.x = lerp(0.0, -sign(distance) * max_offset_shadow, abs(distance/(center.x)))

func follow_mouse(_delta: float) -> void:
	if not following_mouse:
		return

	var mouse_pos: Vector2 = get_global_mouse_position()
	global_position = mouse_pos - (size / 2.0)

func handle_mouse_click(event: InputEventMouseButton):
	if not get_tree().current_scene.can_play:
		print("[Card] Aguarde a professora.")
		return

	if locked:
		if event.is_pressed():
			remove_from_slot()
		return

	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.is_pressed():
		following_mouse = true

		original_parent = get_parent()

		reparent(get_tree().current_scene, true)

		z_index = 100

		print("[Card] Pegou:", name)

	else:
		following_mouse = false

		var slot = find_slot_under_mouse()

		if slot != null and not slot.occupied:
			place_in_slot(slot)
		else:
			if slot != null and slot.occupied:
				print("[Card] Slot ocupado:", slot.name)

			return_to_hand()

		if tween_handle and tween_handle.is_running():
			tween_handle.kill()

	tween_handle = create_tween()
	tween_handle.set_ease(Tween.EASE_IN_OUT)
	tween_handle.set_trans(Tween.TRANS_CUBIC)
	tween_handle.tween_property(self, "rotation", 0.0, 0.3)
func return_to_hand():
	print("[Card] Voltando para a mão:", name)

	locked = false
	current_slot = null

	var hand = get_tree().current_scene.get_node("Hand")

	reparent(hand, false)

	z_index = 0
	rotation = 0.0
	scale = Vector2.ONE

	get_tree().current_scene.organize_hand()

	print("[Card] Voltou para a mão:", name)
func _on_gui_input(event: InputEvent) -> void:
	
	if event is InputEventMouseButton:
		handle_mouse_click(event)
	
	# Don't compute rotation when moving the card
	if following_mouse: return
	if not event is InputEventMouseMotion: return
	
	# Handles rotation
	# Get local mouse pos
	var mouse_pos: Vector2 = get_local_mouse_position()
	#print("Mouse: ", mouse_pos)
	#print("Card: ", position + size)
	var _diff: Vector2 = (position + size) - mouse_pos

	var lerp_val_x: float = remap(mouse_pos.x, 0.0, size.x, 0, 1)
	var lerp_val_y: float = remap(mouse_pos.y, 0.0, size.y, 0, 1)
	#print("Lerp val x: ", lerp_val_x)
	#print("lerp val y: ", lerp_val_y)

	var rot_x: float = rad_to_deg(lerp_angle(-angle_x_max, angle_x_max, lerp_val_x))
	var rot_y: float = rad_to_deg(lerp_angle(angle_y_max, -angle_y_max, lerp_val_y))
	#print("Rot x: ", rot_x)
	#print("Rot y: ", rot_y)
	
	card_texture.material.set_shader_parameter("x_rot", rot_y)
	card_texture.material.set_shader_parameter("y_rot", rot_x)

func _on_mouse_entered() -> void:
	if tween_hover and tween_hover.is_running():
		tween_hover.kill()
	tween_hover = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween_hover.tween_property(self, "scale", Vector2(1.2, 1.2), 0.5)

func _on_mouse_exited() -> void:
	# Reset rotation
	if tween_rot and tween_rot.is_running():
		tween_rot.kill()
	tween_rot = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_parallel(true)
	tween_rot.tween_property(card_texture.material, "shader_parameter/x_rot", 0.0, 0.5)
	tween_rot.tween_property(card_texture.material, "shader_parameter/y_rot", 0.0, 0.5)
	
	# Reset scale
	if tween_hover and tween_hover.is_running():
		tween_hover.kill()
	tween_hover = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween_hover.tween_property(self, "scale", Vector2.ONE, 0.55)
func find_slot_under_mouse():
	var mouse_pos := get_global_mouse_position()

	for slot in get_tree().get_nodes_in_group("movement_slots"):
		var rect := Rect2(slot.global_position, slot.size)

		if rect.has_point(mouse_pos):
			return slot

	return null
func place_in_slot(slot):
	if not slot.receive_card(self):
		return_to_hand()
		return

	current_slot = slot
	locked = true

	reparent(slot, false)

	position = Vector2.ZERO
	size = slot.size
	scale = Vector2.ONE
	rotation = 0.0
	z_index = 1

	print("[Card]", name, "encaixada em", slot.name)

	get_tree().current_scene.replenish_card(movement_id)
func is_mouse_over_hand() -> bool:
	var hand = get_tree().current_scene.get_node("Hand")
	var rect = Rect2(hand.global_position, hand.size)

	return rect.has_point(get_global_mouse_position())
func remove_from_slot():
	print("[Card] Removendo:", name)
	print("[Card] Movimento:", movement_id)

	if current_slot != null:
		current_slot.remove_card()

	queue_free()
