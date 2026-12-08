extends Node2D

const ART := preload("res://scripts/ui/svg_art.gd")
const STAR = preload("res://assets/ui/star.svg")

const LANDING := 620.0
const GROUND := Rect2(0, LANDING, 1152, 100)
const FIRST_DECK := Rect2(194, 549, 168, 18)
const SECOND_DECK := Rect2(414, 478, 172, 18)
const TOWER := Rect2(646, 342, 174, 22)
const SURFACES := [TOWER, SECOND_DECK, FIRST_DECK, GROUND]
const STAR_POSITION := Vector2(500, 438)
const SLIDE_ENTRANCE := Vector2(800, TOWER.position.y)
const SLIDE_EXIT := Vector2(1080, LANDING - 6)
var slide := Curve2D.new()
var collectible: Node2D

func _ready() -> void:
	ART.place(self, preload("res://assets/environments/playground/playground.svg"), Rect2(0, 0, 1152, 720))
	collectible = Node2D.new()
	collectible.position = STAR_POSITION
	add_child(collectible)
	ART.place(collectible, preload("res://assets/environments/playground/star_glow.svg"), Rect2(-26, -26, 52, 52))
	ART.place(collectible, STAR, Rect2(-21, -21, 42, 42))
	slide.add_point(SLIDE_ENTRANCE, Vector2.ZERO, Vector2(53, 0))
	slide.add_point(Vector2(937, 470), Vector2(-43, -88), Vector2(44, 89))
	slide.add_point(SLIDE_EXIT, Vector2(-82, 0))

func collect_star() -> void:
	collectible.hide()
