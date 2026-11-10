extends Control

const SHAPES = preload("res://scripts/ui_shapes.gd")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	Accessibility.changed.connect(queue_redraw)

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, size / Vector2(1152, 720))
	var wall := Color("#e7f0ee") if not Accessibility.options.contrast else Color("#102536")
	draw_rect(Rect2(0, 0, 1152, 720), wall)
	draw_rect(Rect2(0, 80, 1152, 180), Color("#bfd6d8"))
	for i in range(9):
		draw_rect(Rect2(24 + i * 132, 88, 100, 120), Color("#f7e4af"))
		draw_line(Vector2(74 + i * 132, 88), Vector2(74 + i * 132, 208), Color("#8ba9af"), 4)
	draw_rect(Rect2(0, 240, 1152, 480), Color("#b78e68"))
	for y in range(260, 720, 40):
		draw_line(Vector2(0, y), Vector2(1152, y), Color("#967452"), 2)
	var mat := PackedVector2Array([Vector2(120, 270), Vector2(1032, 270), Vector2(1140, 655), Vector2(12, 655)])
	draw_colored_polygon(mat, Color("#317d86"))
	mat.append(mat[0])
	draw_polyline(mat, Color("#fff0cc"), 8, true)
	draw_texture_rect(SHAPES.RING, Rect2(37, 25, 46, 46), false, Color("#347990"))
	draw_texture_rect(SHAPES.RING, Rect2(68, 25, 46, 46), false, Color("#c59b3d"))
	for x in [1050, 1095]:
		draw_line(Vector2(x, 20), Vector2(x, 120), Color("#5d7782"), 4)
		draw_texture_rect(SHAPES.RING, Rect2(x - 17, 118, 34, 34), false, Color("#cfaa61"))
