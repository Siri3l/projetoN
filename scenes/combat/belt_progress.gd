extends Control

const SHAPES = preload("res://scripts/ui_shapes.gd")

# Each victory advances within the selected art's initial ranks.
# Jiu-jitsu uses intermediate degrees to fit white through black into 8 wins.
const JIU := ["#fffaf0", "#fffaf0", "#69a6ce", "#69a6ce", "#a18aca", "#a18aca", "#aa805f", "#aa805f", "#344454"]
# ABADÁ: crua through verde, including the transitional two-color cords.
const CORDS := [["#eee4cc", "#eee4cc"], ["#eee4cc", "#f4cf63"], ["#f4cf63", "#f4cf63"], ["#f4cf63", "#eaa05b"], ["#eaa05b", "#eaa05b"], ["#eaa05b", "#69a6ce"], ["#69a6ce", "#69a6ce"], ["#69a6ce", "#78b68c"], ["#78b68c", "#78b68c"]]

static func rank_colors(at_level: int) -> Array[Color]:
	var index := clampi(at_level, 0, 8)
	if GameData.combat_style == "capoeira":
		return [Color(CORDS[index][0]), Color(CORDS[index][1])]
	return [Color(JIU[index]), Color(JIU[index])]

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
		refresh()

func _draw() -> void:
	var ink := Color("#30465a")
	var color: Color = rank_colors(level)[0]
	var second: Color = rank_colors(level)[1]
	if promotion > 0:
		var glow := Vector2.ONE * (60 + 20 * promotion)
		draw_texture_rect(SHAPES.DISK, Rect2(Vector2(199, 25) - glow / 2.0, glow), false, Color(1, .83, .42, promotion * .35))
	draw_style_box(preload("res://menu/menu_look.gd").box(color, 4), Rect2(130, 10, 132, 18))
	if GameData.combat_style == "capoeira":
		draw_style_box(preload("res://menu/menu_look.gd").box(second, 4), Rect2(202, 10, 60, 18))
		for i in range(14):
			draw_line(Vector2(132 + i * 9, 12), Vector2(138 + i * 9, 26), ink.lightened(.55), 1.5, true)
	else:
		draw_rect(Rect2(233, 11, 24, 16), ink)
		if level % 2 == 1:
			for i in range(2):
				draw_rect(Rect2(236 + i * 8, 12, 4, 14), Color.WHITE)
	var tails := PackedVector2Array([Vector2(190, 21), Vector2(202, 23), Vector2(182, 47), Vector2(169, 39)])
	draw_colored_polygon(tails, color)
	draw_polyline(PackedVector2Array([tails[0], tails[1], tails[2], tails[3], tails[0]]), ink, 2, true)
	var other := PackedVector2Array([Vector2(197, 21), Vector2(208, 18), Vector2(227, 38), Vector2(215, 46)])
	draw_colored_polygon(other, second)
	draw_polyline(PackedVector2Array([other[0], other[1], other[2], other[3], other[0]]), ink, 2, true)
	draw_style_box(preload("res://menu/menu_look.gd").box(color, 3), Rect2(188, 7, 20, 25))
	for i in range(9):
		var point := Vector2(17 + i * 32, 62)
		var outer := Vector2.ONE * (15.0 if i == level else 10.0)
		draw_texture_rect(SHAPES.DISK, Rect2(point - outer / 2.0, outer), false, ink if i <= level else Color("#dbd8cf"))
		if i <= level:
			var inner := Vector2.ONE * (11.0 if i == level else 7.0)
			draw_texture_rect(SHAPES.DISK, Rect2(point - inner / 2.0, inner), false, rank_colors(i)[0])
