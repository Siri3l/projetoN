@tool
extends StyleBox

const FILLS := [
	preload("res://assets/ui/theme/compact.svg"),
	preload("res://assets/ui/theme/rounded.svg"),
	preload("res://assets/ui/theme/circle.svg"),
	preload("res://assets/ui/theme/large_circle.svg"),
]
const OUTLINES := [
	preload("res://assets/ui/theme/compact_outline.svg"),
	preload("res://assets/ui/theme/rounded_outline.svg"),
	preload("res://assets/ui/theme/circle_outline.svg"),
	preload("res://assets/ui/theme/large_circle_outline.svg"),
]
const BOLD_OUTLINES := [
	preload("res://assets/ui/theme/compact_outline_bold.svg"),
	preload("res://assets/ui/theme/rounded_outline_bold.svg"),
	preload("res://assets/ui/theme/circle_outline_bold.svg"),
	preload("res://assets/ui/theme/large_circle_outline_bold.svg"),
]

@export var radius := 20
@export var fill_color := Color.TRANSPARENT
@export var border_color := Color.TRANSPARENT
@export var border_width := 3

var fill_layer: StyleBoxTexture
var border_layer: StyleBoxTexture

func _init(fill := Color.TRANSPARENT, outline := Color.TRANSPARENT, width := 3, corner := 20) -> void:
	fill_color = fill
	border_color = outline
	border_width = width
	radius = corner
	set_content_margin_all(0)

func _draw(canvas_item: RID, rect: Rect2) -> void:
	if fill_layer == null:
		fill_layer = StyleBoxTexture.new()
		border_layer = StyleBoxTexture.new()
	var variant := 0
	if radius >= 96:
		variant = 3
	elif radius >= 30:
		variant = 2
	elif radius > 14:
		variant = 1
	var slice: float = [10.0, 20.0, 0.0, 0.0][variant]
	if fill_color.a > 0.0:
		_draw_layer(fill_layer, canvas_item, rect, FILLS[variant], fill_color, slice)
	if border_color.a > 0.0 and border_width > 0:
		var textures := BOLD_OUTLINES if border_width >= 5 else OUTLINES
		_draw_layer(border_layer, canvas_item, rect, textures[variant], border_color, slice)

func _draw_layer(layer: StyleBoxTexture, canvas_item: RID, rect: Rect2, texture_: Texture2D, tint: Color, slice: float) -> void:
	layer.texture = texture_
	layer.modulate_color = tint
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		layer.set_texture_margin(side, slice)
	layer.draw(canvas_item, rect)
