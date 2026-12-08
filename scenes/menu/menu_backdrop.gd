extends Control

const ART := preload("res://scripts/ui/svg_art.gd")
const SHAPES = preload("res://scripts/ui/ui_shapes.gd")

enum { LEFT_DISK, RIGHT_DISK, RING, CURVE, STAR, HEART, PENTAGON, DOTS }

class Drift:
	var start: Vector2
	var heading: Vector2
	var speed: float

var animated := false
var elapsed := 0.0
var layout_scale := 1.0
var layout_origin := Vector2.ZERO
var drifts: Array[Drift] = []

func _ready() -> void:
	var base := ART.background(self)
	base.self_modulate = Color("#fff3dc")
	base.show_behind_parent = true
	resized.connect(queue_redraw)
	if animated:
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		for i in range(DOTS + 1):
			var drift := Drift.new()
			drift.start = Vector2(rng.randf_range(-72.0, 72.0), rng.randf_range(-48.0, 48.0))
			drift.heading = Vector2.from_angle(rng.randf_range(0.0, TAU))
			drift.speed = rng.randf_range(.27, .49)
			drifts.append(drift)
	set_process(animated)

func _process(delta: float) -> void:
	if not Accessibility.options.reduced_motion:
		elapsed += delta
		queue_redraw()

func _draw() -> void:
	layout_scale = minf(size.x / 1152.0, size.y / 720.0)
	layout_origin = (size - Vector2(1152, 720) * layout_scale) / 2.0
	_shape(SHAPES.DISK, Vector2(-35, 92), Vector2(450, 450), Color("#cce6df"), LEFT_DISK)
	_shape(SHAPES.DISK, Vector2(1184, 565), Vector2(470, 470), Color("#f8c9b5"), RIGHT_DISK)
	_shape(SHAPES.RING, Vector2(1068, 65), Vector2(232, 236), Color("#efd17d"), RING)
	_shape(SHAPES.CURVE, Vector2(75, 642), Vector2(210, 64), Color("#8ac6ce"), CURVE)
	_shape(SHAPES.STAR, Vector2(112, 273), Vector2(27, 24), Color("#dc977b"), STAR)
	_shape(SHAPES.HEART, Vector2(1008, 280), Vector2(22, 24), Color("#dc977b"), HEART)
	_shape(SHAPES.PENTAGON, Vector2(564, 604), Vector2(19, 24), Color("#dc977b"), PENTAGON)
	for i in range(12):
		var point := Vector2(470 + (i % 4) * 15, 305 + int(i / 4.0) * 15)
		_shape(SHAPES.DISK, point, Vector2(4, 4), Color("#d5cbb7"), DOTS, 0.35)
	draw_set_transform(Vector2.ZERO)

func _shape(texture: Texture2D, center: Vector2, extent: Vector2, color: Color, index: int, travel := 1.0) -> void:
	var offset := Vector2.ZERO
	var angle := 0.0
	if animated:
		var drift := drifts[index]
		var t := elapsed * drift.speed
		offset = (drift.start + drift.heading * sin(t) * 24.0) * travel
		angle = drift.heading.x * sin(t * .7) * .055
	draw_set_transform(layout_origin + (center + offset) * layout_scale, angle, Vector2.ONE * layout_scale)
	draw_texture_rect(texture, Rect2(-extent / 2.0, extent), false, color)
