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
	Color("#a9b0bd")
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

func _ready():
	change_skin(skin_index)
	change_shirt(shirt_index)
	change_pants(pants_index)
	change_shoe(shoe_index)
	change_hair(hair_index)
	change_eyes(eyes_index)
	change_mouth(mouth_index)
	set_hair_color(hair_color_index)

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

func set_hair_color(index: int):
	if index < 0 or index >= hair_colors.size():
		return

	hair_color_index = index
	hair.modulate = hair_colors[index]

func change_shirt(index: int):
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
	hair_index = index

	var path := "res://character/hair/hair_%02d.svg" % index
	var texture := load_texture_if_exists(path)

	if texture != null:
		hair.texture = texture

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
