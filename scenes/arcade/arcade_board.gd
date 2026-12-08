extends Control

signal dismissed

const LOOK = preload("res://scenes/menu/menu_look.gd")
var result: Dictionary = {}
var mode := "gym_normal"
var canvas: Control
var rows: VBoxContainer
var tabs: Dictionary = {}
var initials := ""
var letter_slots: Array[Label] = []
var letter_keys: Array[Button] = []
var erase_key: Button
var entering_record := false
var message: Label
var close_button: Button
var saved_focus_modes: Dictionary = {}
var previous_focus: Control
var page := 0
var previous_page: Button
var next_page: Button
var page_label: Label

static func offer_result(screen: Control) -> Control:
	if ArcadeHistory.pending.is_empty():
		return null
	var board = load("res://scenes/arcade/arcade_board.gd").new()
	board.result = ArcadeHistory.pending
	ArcadeHistory.pending = {}
	screen.add_child(board)
	return board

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
	if not result.is_empty():
		mode = result.mode
		entering_record = true
		_build_entry()
		UISounds.connect_buttons(self)
		return
	_build_records()

func _build_records() -> void:
	LOOK.label(canvas, "ARCADE_TITLE", Rect2(70, 52, 1012, 68), 48)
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
	LOOK.exit_button(close_button)
	close_button.pressed.connect(_close)
	previous_page = _button("", Rect2(386, 529, 88, 60), Color("#e4edf1"))
	previous_page.icon = preload("res://assets/ui/previous.svg")
	previous_page.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	previous_page.set_meta("spoken_label", "CUSTOM_PREVIOUS")
	next_page = _button("", Rect2(678, 529, 88, 60), Color("#e4edf1"))
	next_page.icon = preload("res://assets/ui/next.svg")
	next_page.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	next_page.set_meta("spoken_label", "CUSTOM_NEXT")
	page_label = LOOK.label(canvas, "", Rect2(478, 529, 196, 60), 25)
	previous_page.pressed.connect(_change_page.bind(-1))
	next_page.pressed.connect(_change_page.bind(1))
	_show_mode(mode)
	close_button.grab_focus()
	UISounds.connect_buttons(self)

func _build_entry() -> void:
	LOOK.label(canvas, ArcadeHistory.MODES[mode], Rect2(70, 39, 1012, 60), 44)
	LOOK.label(canvas, tr("ARCADE_RESULT") % [result.points, ArcadeHistory.time_text(result.time_ms)], Rect2(102, 102, 948, 55), 35)
	message = LOOK.label(canvas, "ARCADE_ENTER_INITIALS", Rect2(176, 174, 800, 52), 30)
	for i in 3:
		var slot := Panel.new()
		slot.position = Vector2(429 + i * 102, 235)
		slot.size = Vector2(90, 66)
		canvas.add_child(slot)
		var letter_slot := LOOK.label(slot, "", Rect2(0, 0, 90, 66), 40)
		letter_slots.append(letter_slot)
	for i in 26:
		var letter := String.chr(65 + i)
		var key := _button(letter, _key_bounds(i), LOOK.PAPER)
		key.add_theme_font_size_override("font_size", 34)
		key.pressed.connect(_add_letter.bind(letter))
		letter_keys.append(key)
	erase_key = _icon_button(preload("res://assets/ui/erase.svg"), _key_bounds(26), Color("#e4edf1"))
	erase_key.set_meta("spoken_label", "ARCADE_ERASE")
	erase_key.pressed.connect(_erase_letter)
	close_button = _button("ARCADE_SKIP", Rect2(400, 606, 352, 66), Color("#e4edf1"))
	close_button.pressed.connect(_close)
	_refresh_initials()
	letter_keys[0].grab_focus()

func _key_bounds(index: int) -> Rect2:
	return Rect2(114 + (index % 9) * 104, 324 + floori(index / 9.0) * 86, 92, 72)

func _icon_button(texture: Texture2D, bounds: Rect2, color: Color) -> Button:
	var button := _button("", bounds, color)
	button.icon = texture
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_constant_override("icon_max_width", 38)
	return button

func _add_letter(letter: String) -> void:
	if not entering_record or initials.length() >= 3:
		return
	initials += letter
	if initials.length() == 3:
		_register()
	else:
		_refresh_initials()

func _erase_letter() -> void:
	if not entering_record or initials.is_empty():
		return
	initials = initials.left(-1)
	message.text = "ARCADE_ENTER_INITIALS"
	_refresh_initials()

func _refresh_initials() -> void:
	for i in letter_slots.size():
		var slot := letter_slots[i].get_parent() as Panel
		letter_slots[i].text = initials[i] if i < initials.length() else ""
		var fill := Color("#ffe6a6") if i == initials.length() else LOOK.PAPER
		slot.add_theme_stylebox_override("panel", LOOK.box(fill, 12))
	for key in letter_keys:
		key.disabled = initials.length() == 3
	erase_key.disabled = initials.is_empty()

func _register() -> void:
	if ArcadeHistory.save_result(result, initials) != OK:
		message.text = "ARCADE_SAVE_ERROR"
		_refresh_initials()
		erase_key.grab_focus()
		return
	entering_record = false
	UISounds.play_feedback(true)
	for child in canvas.get_children():
		canvas.remove_child(child)
		child.queue_free()
	letter_keys.clear()
	letter_slots.clear()
	_build_records()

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
	dismissed.emit()
	queue_free()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
	elif entering_record and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_BACKSPACE:
			_erase_letter()
			get_viewport().set_input_as_handled()
		elif event.unicode > 0:
			var letter := ArcadeHistory.clean_initials(String.chr(event.unicode))
			if letter.length() == 1:
				_add_letter(letter)
				get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	for node in saved_focus_modes:
		if is_instance_valid(node):
			node.focus_mode = saved_focus_modes[node]
	if is_instance_valid(previous_focus) and previous_focus.is_inside_tree():
		previous_focus.grab_focus()
