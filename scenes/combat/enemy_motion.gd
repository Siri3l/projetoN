extends Node2D
class_name CombatEnemyMotion

const PARTS := "res://assets/combat/enemies/animacao/"
const SUPPORTED := ["snake", "jellyfish", "dinosaur", "rato", "gosma", "galinha", "capoeirista"]
const FACES_RIGHT := ["snake", "dinosaur", "galinha"]

var kind: String
var portrait: Texture2D
var attacking := false
var phase := 0.0
var art := Node2D.new()
var wave: ShaderMaterial
var joints: Array[Node2D] = []


static func attach(sprite: Sprite2D, enemy_id: String, faces_left: bool) -> Node2D:
	if enemy_id == "bat":
		var wings := preload("res://scenes/combat/bat_wings.gd").new()
		sprite.self_modulate.a = 0.0
		sprite.add_child(wings)
		return wings
	if enemy_id not in SUPPORTED:
		return null
	var motion := CombatEnemyMotion.new()
	motion.kind = enemy_id
	motion.portrait = sprite.texture
	if (enemy_id in FACES_RIGHT) == faces_left and enemy_id not in ["jellyfish", "gosma"]:
		motion.scale.x = -1.0
	sprite.self_modulate.a = 0.0
	sprite.add_child(motion)
	return motion


func _ready() -> void:
	add_child(art)
	match kind:
		"snake":
			_mount_wave(_sprite(portrait, art))
		"jellyfish":
			_mount_wave(_part("tentacles"))
			_part("bell")
		"dinosaur":
			_joint("rear_arm", Vector2(237, 120))
			_part("body")
			_joint("front_arm", Vector2(184, 124))
		"rato":
			_part("body")
			_joint("front_foot", Vector2(138, 101))
			_joint("rear_foot", Vector2(194, 110))
		"gosma":
			_sprite(portrait, art)
		"galinha":
			_part("body")
			_joint("wing", Vector2(181, 243))
		"capoeirista":
			_joint("perna_traseira", Vector2(200, 242))
			_joint("braco_traseiro", Vector2(201, 159))
			_part("corpo")
			_joint("perna_frontal", Vector2(146, 252))
			_joint("braco_frontal", Vector2(129, 165))


func _sprite(texture: Texture2D, parent: Node2D) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	parent.add_child(sprite)
	return sprite


func _part(part_name: String) -> Sprite2D:
	return _sprite(load(PARTS + kind + "_" + part_name + ".svg"), art)


func _joint(part_name: String, anchor: Vector2) -> void:
	var pivot := Node2D.new()
	pivot.position = anchor - portrait.get_size() * 0.5
	art.add_child(pivot)
	var part := _sprite(load(PARTS + kind + "_" + part_name + ".svg"), pivot)
	part.position = -pivot.position
	joints.append(pivot)


func _mount_wave(sprite: Sprite2D) -> void:
	wave = ShaderMaterial.new()
	wave.shader = preload("res://assets/combat/effects/enemy_wave.gdshader")
	wave.set_shader_parameter("tentacles", kind == "jellyfish")
	sprite.material = wave


func _process(delta: float) -> void:
	var reduced: bool = Accessibility.options.reduced_motion
	var effort := 0.0 if reduced else 1.0
	phase = fmod(phase + delta * (10.0 if attacking else 3.6), TAU)
	var sway := sin(phase) * effort
	match kind:
		"snake", "jellyfish":
			var amplitude := 0.06 if kind == "snake" else 0.036
			wave.set_shader_parameter("phase", phase)
			wave.set_shader_parameter("amplitude", amplitude * effort * (1.35 if attacking else 1.0))
		"dinosaur":
			joints[0].rotation = sway * (0.48 if attacking else 0.24)
			joints[1].rotation = -sway * (0.60 if attacking else 0.3)
		"rato":
			joints[0].rotation = sway * (0.42 if attacking else 0.17)
			joints[1].rotation = -joints[0].rotation
			art.position.y = -absf(sway) * (12.0 if attacking else 3.0)
		"gosma":
			art.scale = Vector2(1.0 + sway * 0.16, 1.0 - sway * 0.19)
			art.position.y = (1.0 - art.scale.y) * portrait.get_height() * 0.5
		"galinha":
			joints[0].rotation = sway * (0.53 if attacking else 0.16)
		"capoeirista":
			joints[0].rotation = sway * 0.06
			joints[1].rotation = -sway * 0.22
			joints[2].rotation = maxf(sway, 0.0) * 0.60 if attacking else -sway * 0.07
			joints[3].rotation = sway * 0.27
			art.position.y = -absf(sway) * (10.0 if attacking else 3.0)
