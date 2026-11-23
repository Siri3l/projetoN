extends Node2D

const BODY := preload("res://assets/combat/enemies/gato_morcego/body.svg")
const LEFT_WING := preload("res://assets/combat/enemies/gato_morcego/left_wing.svg")
const RIGHT_WING := preload("res://assets/combat/enemies/gato_morcego/right_wing.svg")

# Coordinates measured in the original drawing. All three layers share its crop.
const ART_CENTER := Vector2(1285, 985)
const LEFT_JOINT := Vector2(1252, 985)
const RIGHT_JOINT := Vector2(1380, 998)

var left_pivot: Node2D
var right_pivot: Node2D
var wingbeat := 0.0
var attacking := false

func _ready() -> void:
	left_pivot = _mount_wing(LEFT_WING, LEFT_JOINT)
	right_pivot = _mount_wing(RIGHT_WING, RIGHT_JOINT)
	var body := Sprite2D.new()
	body.texture = BODY
	add_child(body)

func _mount_wing(texture: Texture2D, joint: Vector2) -> Node2D:
	var pivot := Node2D.new()
	pivot.position = joint - ART_CENTER
	add_child(pivot)
	var wing := Sprite2D.new()
	wing.texture = texture
	wing.position = -pivot.position
	pivot.add_child(wing)
	return pivot

func _process(delta: float) -> void:
	if Accessibility.options.reduced_motion:
		left_pivot.rotation = 0.0
		right_pivot.rotation = 0.0
		return
	wingbeat = fmod(wingbeat + delta * TAU * (5.6 if attacking else 2.8), TAU)
	var angle := sin(wingbeat) * (.58 if attacking else .37)
	left_pivot.rotation = angle
	right_pivot.rotation = -angle
