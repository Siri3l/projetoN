extends Control

const LOOK = preload("res://scenes/menu/menu_look.gd")
var result: Dictionary = {}
var mode := "gym_normal"
var canvas: Control
var rows: VBoxContainer
var tabs: Dictionary = {}
var initials: LineEdit
var register_button: Button
var message: Label
var close_button: Button
var saved_focus_modes: Dictionary = {}
var previous_focus: Control
var page := 0
var previous_page: Button
var next_page: Button
var page_label: Label

static func offer_result(screen: Control) -> void:
	if ArcadeHistory.pending.is_empty():
		return
	var board = load("res://scenes/arcade_board.gd").new()
	board.result = ArcadeHistory.pending
	ArcadeHistory.pending = {}
	screen.add_child(board)

func _ready() -> void:
	name = "ArcadeBoard"
	z_index = 60
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	previous_focus = get_viewport().gui_get_focus_owner()
	for node in get_parent().find_children("*", "Control", true, false):
		if node != self and not is_ancestor_of(node) and node.focus_mode != Control.FOCUS_NONE:
			saved_focus_modes[node] = node.focus_mode
			node.focus_mode = Control.FOCUS_NONE
	canvas = LOOK.canvas(self)
	LOOK.label(canvas, "ARCADE_TITLE", Rect2(70, 52, 1012, 68), 48)
	if not result.is_empty():
		mode = result.mode
	var x := (1152 - (ArcadeHistory.MODES.size() * 210 - 12)) / 2.0
	for key in ArcadeHistory.MODES:
		var tab := _button(ArcadeHistory.MODES[key], Rect2(x, 140, 198, 58), Color("#e4edf1"))
		tab.add_theme_font_size_override("font_size", 21)
		tab.pressed.connect(_show_mode.bind(key))
		tabs[key] = tab
		x += 210
	var table := Panel.new()
	table.position = Vector2(130, 217)
	table.size = Vector2(892, 290)
	table.add_theme_stylebox_override("panel", LOOK.box(LOOK.PAPER))
	canvas.add_child(table)
	LOOK.label(table, "ARCADE_INITIALS", Rect2(156, 10, 188, 35), 20)
	LOOK.label(table, "ARCADE_POINTS", Rect2(354, 10, 248, 35), 20)
	LOOK.label(table, "ARCADE_TIME", Rect2(610, 10, 200, 35), 20)
	rows = VBoxContainer.new()
	rows.position = Vector2(22, 48)
	rows.size = Vector2(848, 228)
	rows.add_theme_constant_override("separation", 4)
	table.add_child(rows)
	close_button = _button("KEY_BACK", Rect2(470, 622, 212, 58), Color("#e4edf1"))
	LOOK.exit_button(close_button, "ARCADE_CONTINUE" if not result.is_empty() else "KEY_BACK")
	close_button.pressed.connect(_close)
	if not result.is_empty():
		_build_entry()
	else:
		previous_page = _button("", Rect2(386, 529, 88, 60), Color("#e4edf1"))
		previous_page.icon = preload("res://assets/ui/previous.svg")
		previous_page.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		previous_page.tooltip_text = "CUSTOM_PREVIOUS"
		next_page = _button("", Rect2(678, 529, 88, 60), Color("#e4edf1"))
		next_page.icon = preload("res://assets/ui/next.svg")
		next_page.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		next_page.tooltip_text = "CUSTOM_NEXT"
		page_label = LOOK.label(canvas, "", Rect2(478, 529, 196, 60), 25)
		previous_page.pressed.connect(_change_page.bind(-1))
		next_page.pressed.connect(_change_page.bind(1))
	_show_mode(mode)
	if is_instance_valid(initials):
		initials.grab_focus()
		initials.select_all()
	else:
		close_button.grab_focus()
	UISounds.connect_buttons(self)

func _build_entry() -> void:
	close_button.position.x = 810
	message = LOOK.label(canvas, "", Rect2(102, 515, 948, 49), 25)
	message.text = tr("ARCADE_RESULT") % [result.points, ArcadeHistory.time_text(result.time_ms)]
	initials = LineEdit.new()
	initials.name = "Initials"
	initials.position = Vector2(180, 622)
	initials.size = Vector2(168, 58)
	initials.placeholder_text = "ABC"
	initials.text = ArcadeHistory.last_initials
	initials.max_length = 3
	initials.alignment = HORIZONTAL_ALIGNMENT_CENTER
	initials.add_theme_font_size_override("font_size", 32)
	initials.add_theme_color_override("font_color", LOOK.INK)
	initials.add_theme_stylebox_override("normal", LOOK.box(Color.WHITE, 12))
	initials.add_theme_stylebox_override("focus", LOOK.box(Color("#fff0c9"), 12))
	canvas.add_child(initials)
	LOOK.label(canvas, "ARCADE_ENTER_INITIALS", Rect2(115, 571, 298, 44), 21)
	register_button = _button("ARCADE_SAVE", Rect2(375, 622, 330, 58), Color("#93d3b3"))
	register_button.pressed.connect(_register)
	initials.text_changed.connect(_initials_changed)
	initials.text_submitted.connect(func(_value): _register())
	_initials_changed(initials.text)

func _initials_changed(value: String) -> void:
	var cleaned := ArcadeHistory.clean_initials(value)
	if cleaned != value:
		initials.text = cleaned
		initials.caret_column = cleaned.length()
	register_button.disabled = cleaned.length() != 3

func _register() -> void:
	if register_button.disabled:
		return
	if ArcadeHistory.save_result(result, initials.text) != OK:
		message.text = "ARCADE_SAVE_ERROR"
		return
	message.text = tr("ARCADE_RESULT") % [result.points, ArcadeHistory.time_text(result.time_ms)]
	register_button.text = "ARCADE_SAVED"
	register_button.disabled = true
	initials.editable = false
	_show_mode(result.mode)
	close_button.grab_focus()

func _show_mode(key: String) -> void:
	mode = key
	page = 0
	for tab in tabs:
		LOOK.button(tabs[tab], Color("#f5ce71") if tab == key else Color("#e4edf1"), 16)
		tabs[tab].add_theme_font_size_override("font_size", 21)
	_draw_rows()

func _change_page(direction: int) -> void:
	page += direction
	_draw_rows()

func _draw_rows() -> void:
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	var entries := ArcadeHistory.entries(mode)
	if is_instance_valid(page_label):
		var page_count := maxi(1, ceili(entries.size() / 5.0))
		page = clampi(page, 0, page_count - 1)
		page_label.text = "%d / %d" % [page + 1, page_count]
		previous_page.disabled = page == 0
		next_page.disabled = page + 1 >= page_count
		for control in [page_label, previous_page, next_page]:
			control.visible = page_count > 1
	if entries.is_empty():
		LOOK.label(rows, "ARCADE_EMPTY", Rect2(0, 0, 848, 180), 24).custom_minimum_size = Vector2(848, 180)
	for i in range(page * 5, mini(entries.size(), (page + 1) * 5)):
		var entry: Dictionary = entries[i]
		var row := Panel.new()
		row.custom_minimum_size = Vector2(848, 41)
		row.add_theme_stylebox_override("panel", LOOK.box(Color("#e6f2ed") if i == 0 else Color("#f5efe5"), 10))
		rows.add_child(row)
		LOOK.label(row, str(i + 1), Rect2(22, 0, 100, 41), 23)
		LOOK.label(row, entry.initials, Rect2(134, 0, 188, 41), 26)
		LOOK.label(row, str(entry.points), Rect2(332, 0, 248, 41), 26)
		LOOK.label(row, ArcadeHistory.time_text(entry.time_ms), Rect2(588, 0, 200, 41), 23)

func _button(key: String, bounds: Rect2, color: Color) -> Button:
	var button := Button.new()
	button.text = key
	button.position = bounds.position
	button.size = bounds.size
	LOOK.button(button, color)
	canvas.add_child(button)
	return button

func _close() -> void:
	hide()
	queue_free()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()

func _exit_tree() -> void:
	for node in saved_focus_modes:
		if is_instance_valid(node):
			node.focus_mode = saved_focus_modes[node]
	if is_instance_valid(previous_focus) and previous_focus.is_inside_tree():
		previous_focus.grab_focus()
