extends Node2D

# Pele
@onready var body_skin: Sprite2D = $Skeleton2D/Body/BodySkin
@onready var head_skin: Sprite2D = $Skeleton2D/Body/Head/HeadSkin
@onready var arm_l_skin: Sprite2D = $Skeleton2D/Body/Arm_L/Bone2D/ArmSkin_L
@onready var arm_r_skin: Sprite2D = $Skeleton2D/Body/Arm_R/Bone2D/ArmSkin_R
@onready var leg_l_skin: Sprite2D = $Skeleton2D/Body/quadril/Leg_L/LegSkin_L
@onready var leg_r_skin: Sprite2D = $Skeleton2D/Body/quadril/Leg_R/LegSkin_R

# Roupas
@onready var shirt_body: Sprite2D = $Skeleton2D/Body/ShirtBody
@onready var shirt_sleeve_l: Sprite2D = $Skeleton2D/Body/Arm_L/Bone2D/ShirtSleeve_L
@onready var shirt_sleeve_r: Sprite2D = $Skeleton2D/Body/Arm_R/Bone2D/ShirtSleeve_R
@onready var pants_l: Sprite2D = $Skeleton2D/Body/quadril/Leg_L/Pants_L
@onready var pants_r: Sprite2D = $Skeleton2D/Body/quadril/Leg_R/Pants_R
@onready var shoe_l: Sprite2D = $Skeleton2D/Body/quadril/Leg_L/Shoe_L
@onready var shoe_r: Sprite2D = $Skeleton2D/Body/quadril/Leg_R/Shoe_R

# Rosto
@onready var eyes: Sprite2D = $Skeleton2D/Body/Head/Eyes
@onready var mouth: Sprite2D = $Skeleton2D/Body/Head/Mouth

# Cabelo
@onready var hair: Sprite2D = $Skeleton2D/Body/Head/Hair

# Cores da pele
var skin_colors := [
	Color("#ffe6ca"),
	Color("#974e32"),
	Color("#d68567"),
	Color("#facba3"),
	Color("#e3967a"),
	Color("#693422"),
	Color("#ffe5ce"),
	Color("#faa05c"),
	Color("#ffe6cc"),
	Color("#fcbe91"),
	Color("#fab786"),
	Color("#984647"),
	Color("#b56656"),
	Color("#87cbf3"),
	Color("#9ece6b")
]

# Cores do cabelo
var hair_colors := [
	Color("#171717"),
	Color("#3b2418"),
	Color("#6b3f22"),
	Color("#9a6338"),
	Color("#d6a85f"),
	Color("#f2d58a"),
	Color("#b94732"),
	Color("#7a261b"),
	Color("#4b73c2"),
	Color("#7052b8"),
	Color("#c95caa"),
	Color("#6aa85c"),
	Color("#e8e8e8"),
	Color("#a9b0bd"),
	Color("#ef9cc4"), Color("#9b7ace"), Color("#46b7ac"), Color("#d27845"),
	Color("#f4e0ba"), Color("#772944")
]

# Índices
var skin_index := 0
var shirt_index := 1
var pants_index := 1
var shoe_index := 1
var hair_index := 1
var hair_color_index := 0
var eyes_index := 1
var mouth_index := 1
var nose_index := 1
var shirt_color_index := 0
var pants_color_index := 1
var shoe_color_index := 2
var face_accessory_index := 0
var hair_accessory_index := 0
var accessory_color_index := 6
var face_accessory: Sprite2D
var hair_accessory: Sprite2D
const HAT_COUNT := 3
const EYES_COUNT := 8
const MOUTH_COUNT := 8
const NOSE_COUNT := 7
const HAT_OFFSET_Y := -150.0
const HAT_BRIM_Y := 66.0
var hat_index := 0
var hat: Sprite2D
var skirt: Sprite2D

const CLOTHING_COLORS: Array[Color] = [
	Color("#53b9d5"), Color("#424c87"), Color("#ef766e"),
	Color("#ffd46d"), Color("#a88ad5"), Color("#70bf9b"),
	Color("#ef93bf"), Color("#c64e92"), Color("#ac3d6b"),
	Color("#743b9a"), Color("#2f9694"), Color("#2976be"),
	Color("#e77b38"), Color("#944f36"), Color("#f7f2e7"),
	Color("#25364e"), Color("#a5d7f2"), Color("#b7d36d")
]
const HAIR_STYLE_COUNT := 12
const FACE_ACCESSORY_COUNT := 4
const HAIR_ACCESSORY_COUNT := 3
const SHIRT_STYLE_COUNT := 10
const PANTS_STYLE_COUNT := 10
const SHOE_STYLE_COUNT := 6
var waistband: Sprite2D
var foot_l: Sprite2D
var foot_r: Sprite2D
var movement_tween: Tween
var _rest_transforms: Dictionary = {}
var current_movement := ""
signal movement_started(movement_id: String)
signal movement_finished(movement_id: String)

func _ready():
	_create_accessories()
	# Explicit layers keep the waist and legs behind the torso and arms.
	shirt_body.z_index = 4
	$Skeleton2D/Body/Arm_L.z_index = 5
	$Skeleton2D/Body/Arm_R.z_index = 5
	shirt_sleeve_l.z_index = 1
	shirt_sleeve_r.z_index = 1
	pants_l.z_index = 1
	pants_r.z_index = 1
	shoe_l.z_index = 2
	shoe_r.z_index = 2
	waistband.z_index = 3
	$Skeleton2D/Body/Head.z_index = 10
	change_skin(skin_index)
	change_shirt(shirt_index)
	change_pants(pants_index)
	change_shoe(shoe_index)
	change_hair(hair_index)
	change_eyes(eyes_index)
	change_mouth(mouth_index)
	set_hair_color(hair_color_index)
	change_nose(nose_index)
	change_face_accessory(face_accessory_index)
	change_hair_accessory(hair_accessory_index)
	set_accessory_color(accessory_color_index)
	set_clothing_color("shirt", shirt_color_index)
	set_clothing_color("pants", pants_color_index)
	set_clothing_color("shoe", shoe_color_index)
	for path in ["Skeleton2D/Body", "Skeleton2D/Body/Arm_L", "Skeleton2D/Body/Arm_R", "Skeleton2D/Body/quadril/Leg_L", "Skeleton2D/Body/quadril/Leg_R"]:
		_rest_transforms[path] = get_node(path).transform

func load_texture_if_exists(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null

	return load(path)

func change_skin(index: int):
	if index < 0 or index >= skin_colors.size():
		return

	skin_index = index

	var color: Color = skin_colors[index]

	body_skin.modulate = color
	head_skin.modulate = color
	arm_l_skin.modulate = color
	arm_r_skin.modulate = color
	leg_l_skin.modulate = color
	leg_r_skin.modulate = color
	if is_instance_valid(foot_l):
		foot_l.modulate = color
		foot_r.modulate = color

func set_hair_color(index: int):
	if index < 0 or index >= hair_colors.size():
		return

	hair_color_index = index
	hair.modulate = Color.WHITE
	if hair.material is ShaderMaterial:
		hair.material.set_shader_parameter("hair_color", hair_colors[index])

func change_shirt(index: int):
	var uniform := load_texture_if_exists("res://character/wardrobe/top_%02d.svg" % index)
	if uniform != null:
		shirt_index = index
		shirt_body.texture = uniform
		shirt_body.position = body_skin.position
		shirt_body.scale = Vector2.ONE
		var sleeve_path := "res://character/wardrobe/sleeve_long.svg" if index in [4, 6, 8] else "res://character/wardrobe/sleeve.svg"
		var sleeve := load_texture_if_exists(sleeve_path)
		for pair in [[shirt_sleeve_l, arm_l_skin], [shirt_sleeve_r, arm_r_skin]]:
			var piece: Sprite2D = pair[0]
			var skin: Sprite2D = pair[1]
			piece.texture = sleeve
			piece.position = skin.position
			piece.rotation = skin.rotation
			piece.scale = Vector2.ONE
			piece.visible = index not in [3, 7, 9]
		set_clothing_color("shirt", shirt_color_index)
		if is_instance_valid(skirt):
			skirt.visible = index in [9, 10]
		return
	shirt_index = index

	var body_path := "res://character/clothes/shirt/shirt_%02d_body.svg" % index
	var sleeve_l_path := "res://character/clothes/shirt/shirt_%02d_sleeve_l.svg" % index
	var sleeve_r_path := "res://character/clothes/shirt/shirt_%02d_sleeve_r.svg" % index

	var body_texture := load_texture_if_exists(body_path)
	var sleeve_l_texture := load_texture_if_exists(sleeve_l_path)
	var sleeve_r_texture := load_texture_if_exists(sleeve_r_path)

	if body_texture != null:
		shirt_body.texture = body_texture

	if sleeve_l_texture != null:
		shirt_sleeve_l.texture = sleeve_l_texture

	if sleeve_r_texture != null:
		shirt_sleeve_r.texture = sleeve_r_texture

func change_pants(index: int):
	var uniform := load_texture_if_exists("res://character/wardrobe/bottom_%02d.svg" % index)
	if uniform != null:
		pants_index = index
		for pair in [[pants_l, leg_l_skin], [pants_r, leg_r_skin]]:
			var piece: Sprite2D = pair[0]
			var skin: Sprite2D = pair[1]
			piece.texture = uniform
			piece.position = skin.position
			piece.scale = Vector2.ONE
		if is_instance_valid(waistband):
			var hip := waistband.get_parent() as Node2D
			var waist_center := body_skin.global_position
			waistband.position = hip.to_local(waist_center)
			waistband.rotation = body_skin.global_rotation - hip.global_rotation
		set_clothing_color("pants", pants_color_index)
		return
	pants_index = index

	var left_path := "res://character/clothes/pants/pants_%02d_l.svg" % index
	var right_path := "res://character/clothes/pants/pants_%02d_r.svg" % index

	var left_texture := load_texture_if_exists(left_path)
	var right_texture := load_texture_if_exists(right_path)

	if left_texture != null:
		pants_l.texture = left_texture

	if right_texture != null:
		pants_r.texture = right_texture

func change_shoe(index: int):
	if index < 0 or index > SHOE_STYLE_COUNT:
		return
	shoe_index = index
	shoe_l.visible = index != 0
	shoe_r.visible = index != 0
	if is_instance_valid(foot_l):
		foot_l.visible = index == 0
		foot_r.visible = index == 0
	if index == 0:
		return
	var uniform := load_texture_if_exists("res://character/wardrobe/shoe_%02d.svg" % index)
	if uniform != null:
		shoe_index = index
		for pair in [[shoe_l, leg_l_skin], [shoe_r, leg_r_skin]]:
			var piece: Sprite2D = pair[0]
			var skin: Sprite2D = pair[1]
			piece.texture = uniform
			piece.flip_h = piece == shoe_l
			_fit_footwear(piece, skin)
		set_clothing_color("shoe", shoe_color_index)
		return
	shoe_index = index

	var left_path := "res://character/clothes/shoes/shoe_%02d_l.svg" % index
	var right_path := "res://character/clothes/shoes/shoe_%02d_r.svg" % index

	var left_texture := load_texture_if_exists(left_path)
	var right_texture := load_texture_if_exists(right_path)

	if left_texture != null:
		shoe_l.texture = left_texture

	if right_texture != null:
		shoe_r.texture = right_texture

func change_hair(index: int):
	var path := "res://character/hair/hair_%02d.svg" % index
	var texture := load_texture_if_exists(path)

	if texture != null:
		hair_index = index
		hair.texture = texture
		# The attachment point is the forehead, not the center of the texture.
		var widths: Array[float] = [370.0, 320.0, 320.0, 330.0, 330.0, 330.0, 330.0, 330.0, 360.0, 340.0, 320.0, 330.0]
		var hairlines: Array[float] = [.88, .60, .60, .56, .50, .40, .40, .50, .40, .40, .60, .60]
		var profile := clampi(index - 1, 0, widths.size() - 1)
		var factor := widths[profile] / texture.get_width()
		hair.scale = Vector2(factor, factor)
		var anchor := texture.get_size() * Vector2(.5, hairlines[profile])
		hair.position = head_skin.position + Vector2(0, -72) - (anchor - texture.get_size() / 2.0) * factor
		if hair.material == null:
			var tint := ShaderMaterial.new()
			tint.shader = preload("res://character/hair/hair_tint.gdshader")
			hair.material = tint
		set_hair_color(hair_color_index)
		_update_hat_hairline()

func change_eyes(index: int):
	eyes_index = index

	var path := "res://character/face/eyes/eyes_%02d.svg" % index
	var texture := load_texture_if_exists(path)

	if texture != null:
		eyes.texture = texture

func change_mouth(index: int):
	mouth_index = index

	var path := "res://character/face/mouth/mouth_%02d.svg" % index
	var texture := load_texture_if_exists(path)

	if texture != null:
		mouth.texture = texture
		_fit_piece(mouth, Vector2(136, 55 if index > 1 else 25))


func change_nose(index: int) -> void:
	var texture := load_texture_if_exists("res://character/face/nose/nose_%02d.svg" % index)
	if texture:
		nose_index = index
		get_node("Skeleton2D/Body/Head/Nose").texture = texture


func _fit_piece(piece: Sprite2D, dimensions: Vector2) -> void:
	if piece.texture:
		piece.scale = dimensions / piece.texture.get_size()


func _fit_footwear(piece: Sprite2D, skin: Sprite2D) -> void:
	# Footwear is authored on the same 96 x 260 canvas as the leg.
	piece.scale = Vector2.ONE
	piece.position = skin.position


func set_clothing_color(part: String, index: int) -> void:
	index = clampi(index, 0, CLOTHING_COLORS.size() - 1)
	var pieces: Array = []
	match part:
		"shirt":
			shirt_color_index = index
			pieces = [shirt_body, shirt_sleeve_l, shirt_sleeve_r]
			if is_instance_valid(skirt):
				pieces.append(skirt)
		"pants":
			pants_color_index = index
			pieces = [pants_l, pants_r]
			if is_instance_valid(waistband):
				pieces.append(waistband)
		"shoe":
			shoe_color_index = index
			pieces = [shoe_l, shoe_r]
	for piece in pieces:
		piece.modulate = CLOTHING_COLORS[index]


func _create_accessories() -> void:
	skirt = Sprite2D.new()
	skirt.name = "Skirt"
	$Skeleton2D/Body.add_child(skirt)
	skirt.texture = load("res://character/wardrobe/skirt.svg")
	# The skirt starts at the middle of the belly, above the hip joints.
	skirt.position = body_skin.position + Vector2(0, 110)
	skirt.z_index = 4
	skirt.visible = false
	face_accessory = Sprite2D.new()
	face_accessory.name = "FaceAccessory"
	$Skeleton2D/Body/Head.add_child(face_accessory)
	face_accessory.position = eyes.position
	face_accessory.z_index = 4
	hair_accessory = Sprite2D.new()
	hair_accessory.name = "HairAccessory"
	$Skeleton2D/Body/Head.add_child(hair_accessory)
	hair_accessory.z_index = 5
	hat = Sprite2D.new()
	hat.name = "Hat"
	$Skeleton2D/Body/Head.add_child(hat)
	hat.position = head_skin.position + Vector2(0, HAT_OFFSET_Y)
	hat.z_index = 6
	hat.hide()
	# New layers share the existing bones; original drawings and animations stay intact.
	waistband = Sprite2D.new()
	waistband.name = "Waistband"
	$Skeleton2D/Body/quadril.add_child(waistband)
	waistband.texture = load("res://character/wardrobe/waistband.svg")
	for side in ["L", "R"]:
		var foot := Sprite2D.new()
		foot.name = "BareFoot_" + side
		var skin: Sprite2D = leg_l_skin if side == "L" else leg_r_skin
		skin.get_parent().add_child(foot)
		foot.texture = load("res://character/wardrobe/foot.svg")
		_fit_footwear(foot, skin)
		foot.z_index = 2
		foot.flip_h = side == "L"
		if side == "L":
			foot_l = foot
		else:
			foot_r = foot


# Poses animate the existing joints. All SVG layers inherit their bone's motion.
func change_face_accessory(index: int) -> void:
	face_accessory_index = clampi(index, 0, FACE_ACCESSORY_COUNT)
	face_accessory.visible = face_accessory_index != 0
	if face_accessory_index != 0:
		face_accessory.texture = load_texture_if_exists("res://character/accessories/face_%02d.svg" % face_accessory_index)

func change_hair_accessory(index: int) -> void:
	hair_accessory_index = clampi(index, 0, HAIR_ACCESSORY_COUNT)
	hair_accessory.visible = hair_accessory_index != 0
	if hair_accessory_index != 0:
		hair_accessory.texture = load_texture_if_exists("res://character/accessories/hair_%02d.svg" % hair_accessory_index)
		hair_accessory.position = Vector2(105, -91) if index == 1 else (Vector2(-105, -76) if index == 2 else Vector2(0, -108))
		_fit_piece(hair_accessory, Vector2(280, 100) if index == 3 else Vector2(108, 88))
	set_accessory_color(accessory_color_index)

func change_hat(index: int) -> void:
	hat_index = clampi(index, 0, HAT_COUNT)
	hat.visible = hat_index > 0
	if hat.visible:
		hat.texture = load_texture_if_exists("res://character/accessories/hat_%02d.svg" % hat_index)
		hat.scale = Vector2.ONE * (head_skin.texture.get_width() / float(hat.texture.get_width()))
	_update_hat_hairline()

func _update_hat_hairline() -> void:
	if not is_instance_valid(hat) or not hair.material is ShaderMaterial:
		return
	var cutoff := 0.0
	if hat.visible:
		var hair_height := hair.texture.get_height() * hair.scale.y
		var brim_y := hat.position.y + HAT_BRIM_Y * hat.scale.y
		cutoff = clampf((brim_y - hair.position.y) / hair_height + 0.5, 0.0, 1.0)
	hair.material.set_shader_parameter("hat_hairline", cutoff)

func set_accessory_color(index: int) -> void:
	accessory_color_index = clampi(index, 0, CLOTHING_COLORS.size() - 1)
	if is_instance_valid(hair_accessory):
		hair_accessory.modulate = CLOTHING_COLORS[accessory_color_index]

# Values: body angle, left/right arm, left/right leg, horizontal/vertical offset.
func play_movement(movement_id: String) -> void:
	reset_pose()
	current_movement = movement_id
	movement_started.emit(movement_id)
	var poses: Array = []
	match movement_id:
		"cambalhota":
			poses = [[0, .8, -.8, -.7, .7, 0, 25], [-PI / 2, 2, -2, -1.4, 1.4, 80, -70], [-PI, 2, -2, -1.4, 1.4, 160, -80], [-TAU, 0, 0, 0, 0, 230, 0]]
		"estrela":
			poses = [[0, 2.5, -2.5, -.4, .4, 0, 0], [-PI / 2, 2.9, -2.9, -1, 1, 100, -80], [-PI, 2.9, -2.9, -1, 1, 180, -110], [-3 * PI / 2, 2.5, -2.5, -.7, .7, 240, -80], [-TAU, 0, 0, 0, 0, 300, 0]]
		"equilibrio":
			poses = [[0, 1.5, -1.5, 0, -1.1, 0, 0], [-.08, 1.6, -1.4, 0, -1.2, 0, 0], [.08, 1.4, -1.6, 0, -1.1, 0, 0], [0, 1.5, -1.5, 0, -1.1, 0, 0]]
		"giro":
			poses = [[0, 1.5, -1.5, -.2, .2, 0, 0], [0, 2.5, -2.5, 0, 0, 0, -20], [0, 2.5, -2.5, 0, 0, 0, -20], [0, 1.5, -1.5, 0, 0, 0, 0]]
		"salto_dois_pes":
			poses = [[.1, .5, -.5, -.35, .35, 0, 35], [0, 2.8, -2.8, 0, 0, 0, -210], [0, 2, -2, -.2, .2, 0, -150], [0, 0, 0, 0, 0, 0, 0]]
		"salto_um_pe":
			poses = [[0, 1.4, -1.4, 0, -1.1, 0, 0], [0, 2.4, -2.4, 0, -1.1, 70, -170], [0, 1.4, -1.4, 0, -1.1, 130, 0]]
		"ponte":
			poses = [[-.4, 2.7, -2.7, -.5, .5, 0, 20], [-1.35, 2.8, -2.8, -1, .8, 0, 90], [-1.35, 2.8, -2.8, -1, .8, 0, 90], [-.4, 2.7, -2.7, -.5, .5, 0, 20]]
		"parada_tres_apoios":
			poses = [[-.7, 2.8, -2.8, -.6, .6, 0, 20], [-PI, 2.9, -2.9, -.15, .15, 0, -140], [-PI, 2.9, -2.9, -.15, .15, 0, -140], [-TAU, 0, 0, 0, 0, 0, 0]]
		"rolamento_lateral":
			poses = [[.5, 1, -1, -.9, .9, 0, 40], [PI / 2, 1.8, -1.8, -1.1, 1.1, 90, 30], [PI, 1.8, -1.8, -1.1, 1.1, 160, -40], [TAU, 0, 0, 0, 0, 240, 0]]
		"corrida_salto":
			poses = [[.15, .7, -.7, -.8, .8, -100, 0], [.15, -.7, .7, .8, -.8, -30, -10], [.15, .7, -.7, -.8, .8, 40, 0], [0, 2.5, -2.5, -1, 1, 130, -180], [0, 0, 0, 0, 0, 200, 0]]
		"celebracao":
			poses = [[0, 2.7, -2.7, 0, 0, 0, -20], [0, 2.3, -2.3, 0, 0, 0, 0], [0, 2.7, -2.7, 0, 0, 0, -20]]
		_:
			poses = [[0, 1.5, -1.5, 0, 0, 0, 0]]
	var from: Array = [0, 0, 0, 0, 0, 0, 0]
	movement_tween = create_tween()
	for target in poses:
		movement_tween.tween_method(_blend_pose.bind(from.duplicate(), target.duplicate(), movement_id), 0.0, 1.0, .42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		from = target
	movement_tween.tween_method(_blend_pose.bind(from.duplicate(), [0, 0, 0, 0, 0, 0, 0], movement_id), 0.0, 1.0, .35)
	await movement_tween.finished
	reset_pose()
	movement_finished.emit(movement_id)


func _blend_pose(weight: float, from: Array, target: Array, movement_id: String) -> void:
	var values: Array[float] = []
	for i in range(7):
		values.append(lerpf(float(from[i]), float(target[i]), weight))
	var paths := ["Skeleton2D/Body", "Skeleton2D/Body/Arm_L", "Skeleton2D/Body/Arm_R", "Skeleton2D/Body/quadril/Leg_L", "Skeleton2D/Body/quadril/Leg_R"]
	for i in range(paths.size()):
		var joint := get_node(paths[i]) as Node2D
		var rest: Transform2D = _rest_transforms[paths[i]]
		joint.transform = rest
		joint.rotation = rest.get_rotation() + values[i]
	var body := get_node("Skeleton2D/Body") as Node2D
	var pivot := Vector2(0, 120)
	body.position += Vector2(values[5], values[6]) + pivot - pivot.rotated(values[0])
	if movement_id == "giro":
		var angle := movement_tween.get_total_elapsed_time() * TAU / 1.7
		body.scale.x = cos(angle)


func reset_pose() -> void:
	if movement_tween and movement_tween.is_running():
		movement_tween.kill()
	for path in _rest_transforms:
		get_node(path).transform = _rest_transforms[path]
	current_movement = ""
