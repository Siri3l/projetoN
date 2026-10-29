extends Control

func _ready() -> void:
	resized.connect(queue_redraw)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#fff3dc"))
	var factor := minf(size.x / 1152.0, size.y / 720.0)
	draw_set_transform((size - Vector2(1152, 720) * factor) / 2.0, 0, Vector2(factor, factor))
	draw_circle(Vector2(-40, 95), 225, Color("#cce6df"))
	draw_circle(Vector2(1190, 545), 235, Color("#f8c9b5"))
	draw_arc(Vector2(1060, 70), 118, .1, 4.7, 64, Color("#efd17d"), 24, true)
	draw_arc(Vector2(77, 635), 92, 3.2, 6.0, 48, Color("#8ac6ce"), 16, true)
	for point in [Vector2(113, 273), Vector2(1008, 280), Vector2(564, 604)]:
		draw_line(point - Vector2(8, 0), point + Vector2(8, 0), Color("#dc977b"), 4, true)
		draw_line(point - Vector2(0, 8), point + Vector2(0, 8), Color("#dc977b"), 4, true)
	for i in range(12):
		draw_circle(Vector2(470 + (i % 4) * 15, 305 + (i / 4) * 15), 2, Color("#d5cbb7"))
