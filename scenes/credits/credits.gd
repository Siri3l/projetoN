extends Control

const DATA = preload("res://scenes/credits/credits_data.gd")
const LOOK = preload("res://scenes/menu/menu_look.gd")
var static_scroll: ScrollContainer

func _ready() -> void:
	Accessibility.caption.text = ""
	BackgroundMusic.play_music()
	var canvas := LOOK.canvas(self)
	LOOK.label(canvas, "CREDITS_TITLE", Rect2(226, 65, 700, 80), 54)
	var paper := Panel.new()
	paper.position = Vector2(176, 170)
	paper.size = Vector2(800, 436)
	paper.add_theme_stylebox_override("panel", LOOK.box(LOOK.PAPER))
	canvas.add_child(paper)
	static_scroll = ScrollContainer.new()
	static_scroll.name = "ReadableCredits"
	static_scroll.position = Vector2(200, 190)
	static_scroll.size = Vector2(752, 394)
	static_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	static_scroll.follow_focus = true
	canvas.add_child(static_scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 16)
	static_scroll.add_child(column)
	var index := 0
	for block in DATA.BLOCKS:
		var tile := PanelContainer.new()
		var style := LOOK.box(Color("#e0eee7") if index % 2 == 0 else Color("#fff0cc"), 16)
		style.border_width = 0
		style.set_content_margin_all(22)
		tile.add_theme_stylebox_override("panel", style)
		column.add_child(tile)
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 12)
		tile.add_child(content)
		_add_text(content, block.title, 32)
		for line in block.lines:
			_add_text(content, line, 26)
		index += 1
	var back := Button.new()
	back.name = "BackButton"
	back.text = "KEY_BACK"
	back.position = Vector2(446, 630)
	back.size = Vector2(260, 60)
	LOOK.button(back, Color("#f5c75b"))
	canvas.add_child(back)
	back.pressed.connect(_back)
	UISounds.connect_buttons(self)
	back.grab_focus()

func _add_text(parent: Control, text: String, font_size: int) -> void:
	var label := Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(0, 44)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", LOOK.INK)
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()

func _back() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")
