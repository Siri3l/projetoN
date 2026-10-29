extends Control

const COLORS := [Color("#fffaf0"), Color("#f4cf63"), Color("#eaa05b"), Color("#78b68c"), Color("#69a6ce"), Color("#a18aca"), Color("#aa805f"), Color("#dc7d79"), Color("#344454")]
var level := 0
var caption: Label
var promotion := 0.0
var promotion_tween: Tween

func _ready() -> void:
	name = "BeltProgress"
	size = Vector2(292, 72)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption = Label.new()
	caption.position = Vector2(8, 0)
	caption.size = Vector2(112, 36)
	caption.add_theme_font_size_override("font_size", 22)
	caption.add_theme_color_override("font_color", Color("#30465a"))
	add_child(caption)
	GameData.combat_progress_changed.connect(refresh)
	refresh()

func refresh() -> void:
	var previous := level
	level = clampi(GameData.combat_belt_level, 0, 8)
	caption.text = tr("COMBAT_BELT_LEVEL") % level
	if level > previous and not Accessibility.options.reduced_motion:
		if promotion_tween and promotion_tween.is_running():
			promotion_tween.kill()
		promotion = 1.0
		promotion_tween = create_tween()
		promotion_tween.tween_method(_animate_promotion, 1.0, 0.0, .65)
	queue_redraw()

func _animate_promotion(value: float) -> void:
	promotion = value
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		caption.text = tr("COMBAT_BELT_LEVEL") % level

func _draw() -> void:
	var ink := Color("#30465a")
	var color: Color = COLORS[level]
	if promotion > 0:
		draw_circle(Vector2(199, 25), 30 + 10 * promotion, Color(1, .83, .42, promotion * .35))
	draw_style_box(preload("res://menu/menu_look.gd").box(color, 4), Rect2(130, 10, 132, 18))
	var tails := PackedVector2Array([Vector2(190, 21), Vector2(202, 23), Vector2(182, 47), Vector2(169, 39)])
	draw_colored_polygon(tails, color)
	draw_polyline(PackedVector2Array([tails[0], tails[1], tails[2], tails[3], tails[0]]), ink, 2, true)
	var other := PackedVector2Array([Vector2(197, 21), Vector2(208, 18), Vector2(227, 38), Vector2(215, 46)])
	draw_colored_polygon(other, color)
	draw_polyline(PackedVector2Array([other[0], other[1], other[2], other[3], other[0]]), ink, 2, true)
	draw_style_box(preload("res://menu/menu_look.gd").box(color, 3), Rect2(188, 7, 20, 25))
	for i in range(COLORS.size()):
		var point := Vector2(17 + i * 32, 62)
		draw_circle(point, 7.5 if i == level else 5.0, ink if i <= level else Color("#dbd8cf"))
		if i <= level:
			draw_circle(point, 5.5 if i == level else 3.5, COLORS[i])
