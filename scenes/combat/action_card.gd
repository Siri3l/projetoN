extends Button

var action_id := "soco"
var accent := Color("#7dc8d5")
var caption: Label
var picture: TextureRect
var key_label: Label
var selected := false
var broken := false
var hover_tween: Tween
var hint_badge: TextureRect

const COLORS := {
	"soco": Color("#efaaa0"), "chute": Color("#f1cf82"),
	"defesa": Color("#9acfc1"), "esquiva": Color("#9dc8e2"),
	"agarre": Color("#c3b1df"), "pedra": Color("#bdc6d1"),
	"papel": Color("#f1da9e"), "tesoura": Color("#b4c7e6")
}

func _ready() -> void:
	text = ""
	custom_minimum_size = Vector2(176, 164)
	picture = TextureRect.new()
	add_child(picture)
	picture.position = Vector2(26, 2)
	picture.size = Vector2(124, 104)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption = Label.new()
	add_child(caption)
	caption.position = Vector2(8, 100)
	caption.size = Vector2(160, 58)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_font_size_override("font_size", 20)
	caption.add_theme_font_override("font", Accessibility.interface_font)

	caption.add_theme_color_override("font_color", Color("#26374b"))
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key_label = Label.new()
	add_child(key_label)
	key_label.position = Vector2(13, 5)
	key_label.add_theme_font_size_override("font_size", 16)
	key_label.add_theme_font_override("font", Accessibility.interface_font)

	key_label.add_theme_color_override("font_color", Color("#26374b"))
	key_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mouse_entered.connect(_hover.bind(true))
	mouse_exited.connect(_hover.bind(false))
	focus_entered.connect(_hover.bind(true))
	focus_exited.connect(_hover.bind(false))
	refresh_style()
	hint_badge = TextureRect.new()
	hint_badge.name = "PictureHint"
	hint_badge.position = Vector2(125, 5)
	hint_badge.size = Vector2(45, 38)
	hint_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hint_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hint_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint_badge)
	hint_badge.hide()

func set_hint(recommended: bool, safe_draw := false) -> void:
	hint_badge.visible = recommended or safe_draw
	if hint_badge.visible:
		hint_badge.texture = load("res://assets/combat/result_win.svg" if recommended else "res://assets/combat/result_draw.svg")
	tooltip_text = tr("COMBAT_STAR_HINT") if recommended else (tr("COMBAT_DRAW_SAFE") if safe_draw else tr(caption.text))


func configure(id: String, title: String, use_roster := false) -> void:
	action_id = id
	broken = false
	show()
	rotation = 0
	scale = Vector2.ONE
	modulate = Color.WHITE
	accent = COLORS[id]
	caption.text = preload("res://scenes/combat/card_theme.gd").title(id)
	preload("res://scenes/combat/avatar_art.gd").attach(picture, id, use_roster)
	set_selected(false)


func box(color: Color, border: Color, width := 3) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(18)
	return style


func refresh_style() -> void:
	var ink := Color("#26374b")
	add_theme_stylebox_override("normal", box(accent.lightened(.65), accent if not selected else ink, 3 if not selected else 5))
	add_theme_stylebox_override("hover", box(accent.lightened(.35), ink, 4))
	add_theme_stylebox_override("pressed", box(accent, ink, 5))
	add_theme_stylebox_override("disabled", box(accent.lightened(.65), accent if not selected else ink, 3 if not selected else 5))
	add_theme_stylebox_override("focus", box(Color.TRANSPARENT, ink, 4))


func set_selected(value: bool) -> void:
	selected = value
	refresh_style()


func set_locked(value: bool, dim := false) -> void:
	disabled = value
	if hover_tween and hover_tween.is_running():
		hover_tween.kill()
	scale = Vector2.ONE
	modulate = Color(1, 1, 1, .48 if dim and not selected else 1.0)


func _hover(inside: bool) -> void:
	if disabled or broken:
		return
	if hover_tween and hover_tween.is_running():
		hover_tween.kill()
	pivot_offset = size / 2.0
	hover_tween = create_tween()
	hover_tween.tween_property(self, "scale", Vector2.ONE * (1.045 if inside else 1.0), .12)


func shatter() -> void:
	broken = true
	set_locked(true)
	var crack := Line2D.new()
	add_child(crack)
	crack.width = 5
	crack.default_color = Color("#26374b")
	crack.points = PackedVector2Array([Vector2(90, 0), Vector2(65, 50), Vector2(115, 75), Vector2(65, 115), Vector2(90, 164)])
	var shake := create_tween()
	shake.tween_property(self, "rotation", -.07, .07)
	shake.tween_property(self, "rotation", .07, .07)
	shake.tween_property(self, "rotation", -.05, .07)
	shake.tween_property(self, "rotation", 0.0, .07)
	await shake.finished
	var burst := create_tween().set_parallel()
	burst.tween_property(self, "modulate:a", 0.0, .35)
	burst.tween_property(self, "scale", Vector2(.75, .75), .35)
	await burst.finished
	hide()
	crack.queue_free()
