extends Control

const LOOK = preload("res://scenes/menu/menu_look.gd")
var volume_sliders: Dictionary = {}
var fullscreen_check: CheckButton

func _ready() -> void:
	LOOK.load_audio()
	var canvas := LOOK.canvas(self)
	LOOK.label(canvas, "KEY_SETTINGS", Rect2(226, 65, 700, 80), 52)
	var panel := Panel.new()
	panel.position = Vector2(176, 200)
	panel.size = Vector2(800, 314)
	panel.add_theme_stylebox_override("panel", LOOK.box(LOOK.PAPER))
	canvas.add_child(panel)
	var row := 0
	for entry in [["Master", "MENU_VOLUME"], ["Music", "KEY_MUSIC"], ["SFX", "KEY_SFX"]]:
		_row_label(panel, entry[1], row)
		var slider := HSlider.new()
		slider.name = entry[0] + "Volume"
		slider.position = Vector2(410, 25 + row * 64)
		slider.size = Vector2(310, 42)
		slider.min_value = 0
		slider.max_value = 100
		slider.step = 1
		slider.set_meta("spoken_label", entry[1])
		for state in ["slider", "grabber_area", "grabber_area_highlight"]:
			var color := Color("#d0dcd5") if state == "slider" else Color("#78bdb3")
			var style := LOOK.SVG_STYLE.new(color, Color.TRANSPARENT, 0, 6)
			style.content_margin_top = 6
			style.content_margin_bottom = 6
			slider.add_theme_stylebox_override(state, style)
		for state in ["grabber", "grabber_highlight"]:
			slider.add_theme_icon_override(state, load("res://assets/ui/menu_slider.svg"))
		var bus := AudioServer.get_bus_index(entry[0])
		slider.value = 0.0 if AudioServer.is_bus_mute(bus) else db_to_linear(AudioServer.get_bus_volume_db(bus)) * 100.0
		panel.add_child(slider)
		volume_sliders[entry[0]] = slider
		slider.value_changed.connect(_volume_changed.bind(entry[0]))
		row += 1
	_row_label(panel, "KEY_FULLSCREEN", row)
	fullscreen_check = _switch(panel, "Fullscreen", row)
	fullscreen_check.set_pressed_no_signal(DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN])
	fullscreen_check.toggled.connect(func(enabled: bool): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED))
	var back := Button.new()
	back.name = "BackButton"
	back.text = "KEY_BACK"
	back.position = Vector2(446, 550)
	back.size = Vector2(260, 60)
	LOOK.button(back, Color("#f5c75b"))
	canvas.add_child(back)
	back.pressed.connect(_on_back_pressed)
	UISounds.connect_buttons(self)
	UISounds.connect_sliders(self)
	back.grab_focus()

func _row_label(panel: Control, key: String, row: int) -> void:
	var label := LOOK.label(panel, key, Rect2(32, 23 + row * 64, 350, 48), 27)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

func _switch(panel: Control, node_name: String, row: int) -> CheckButton:
	var check := CheckButton.new()
	check.name = node_name
	check.position = Vector2(620, 25 + row * 64)
	check.position.x = 410
	check.size = Vector2(310, 64)
	check.add_theme_constant_override("h_separation", 20)
	for state in ["checked", "unchecked", "checked_disabled", "unchecked_disabled"]:
		check.add_theme_icon_override(state, load("res://assets/ui/fullscreen_%s.svg" % ("on" if state.begins_with("checked") else "off")))
	LOOK.button(check, Color("#d5e8df"))
	check.set_meta("spoken_label", "KEY_FULLSCREEN" if node_name == "Fullscreen" else "MENU_MOTION")
	panel.add_child(check)
	return check

func _volume_changed(value: float, bus_name: String) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_mute(bus, value <= 0)
	if value > 0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(value / 100.0))
	var config := ConfigFile.new()
	for key in volume_sliders:
		config.set_value("audio", key, volume_sliders[key].value)
	config.save("user://menu_settings.cfg")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
