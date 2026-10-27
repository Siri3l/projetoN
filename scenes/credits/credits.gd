extends Control

const DATA = preload("res://scenes/credits/credits_data.gd")
var elapsed := 0.0
var paused := false
var static_view := false
var crawl: TextureRect
var viewport: SubViewport
var static_scroll: ScrollContainer
var pause_button: Button
var static_button: Button
var stars: Array[Vector3] = []
var content_column: VBoxContainer

func _ready() -> void:
	Accessibility.caption.text = ""
	BackgroundMusic.play_music()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1218
	for i in range(96):
		stars.append(Vector3(rng.randf_range(0, 1152), rng.randf_range(80, 720), rng.randf_range(.4, 1.4)))
	viewport = SubViewport.new()
	viewport.name = "CrawlViewport"
	viewport.transparent_bg = true
	viewport.gui_disable_input = true
	viewport.size = Vector2i(920, 2200)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var column := VBoxContainer.new()
	content_column = column
	column.position = Vector2(40, 12)
	column.size = Vector2(840, 2176)
	column.add_theme_constant_override("separation", 32)
	viewport.add_child(column)
	_fill(column, 840, true)
	crawl = TextureRect.new()
	crawl.name = "PerspectiveCrawl"
	crawl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crawl.texture = viewport.get_texture()
	crawl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	crawl.position = Vector2(126, 96)
	crawl.size = Vector2(900, 554)
	var material_ := ShaderMaterial.new()
	material_.shader = preload("res://scenes/credits/crawl.gdshader")
	crawl.material = material_
	crawl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(crawl)
	static_scroll = ScrollContainer.new()
	static_scroll.name = "ReadableCredits"
	static_scroll.position = Vector2(182, 102)
	static_scroll.size = Vector2(788, 538)
	static_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	static_scroll.follow_focus = true
	add_child(static_scroll)
	var readable := VBoxContainer.new()
	readable.custom_minimum_size.x = 748
	readable.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	readable.add_theme_constant_override("separation", 28)
	static_scroll.add_child(readable)
	_fill(readable, 748, false)
	var back := _button("KEY_BACK", Vector2(24, 20), Vector2(190, 52))
	back.name = "BackButton"
	back.pressed.connect(_back)
	pause_button = _button("CREDITS_PAUSE", Vector2(228, 20), Vector2(190, 52))
	pause_button.name = "PauseButton"
	pause_button.pressed.connect(_pause)
	static_button = _button("CREDITS_STATIC", Vector2(432, 20), Vector2(328, 52))
	static_button.name = "StaticButton"
	static_button.pressed.connect(func(): _set_static(not static_view))
	var hint := Label.new()
	hint.text = "CREDITS_CONTROLS"
	hint.position = Vector2(24, 664)
	hint.size = Vector2(1104, 44)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color("#e8d5a5"))
	hint.add_theme_font_size_override("font_size", 22)
	add_child(hint)
	_set_static(bool(Accessibility.options.reduced_motion))
	Accessibility.changed.connect(_accessibility_changed)
	UISounds.connect_buttons(self)
	back.grab_focus()
	_fit_crawl.call_deferred()

func _fit_crawl() -> void:
	viewport.size.y = maxi(2200, ceili(content_column.get_combined_minimum_size().y) + 24)
	content_column.size.y = viewport.size.y - 24

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_fit_crawl.call_deferred()

func _fill(column: VBoxContainer, width: float, cinematic: bool) -> void:
	for block in DATA.BLOCKS:
		_text(column, str(block.title), width, 46 if cinematic else 36, true)
		for line in block.lines:
			_text(column, str(line), width, 36 if cinematic else 28, false)
		var space := Control.new()
		space.custom_minimum_size.y = 42 if cinematic else 22
		column.add_child(space)

func _text(parent: Node, key: String, width: float, font_size: int, heading: bool) -> void:
	var label := Label.new()
	label.text = key
	label.custom_minimum_size = Vector2(width, 68)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#ffe09a") if heading else Color("#fff0c7"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)

func _button(key: String, position_: Vector2, size_: Vector2) -> Button:
	var button := Button.new()
	button.text = key
	button.position = position_
	button.size = size_
	button.add_theme_font_size_override("font_size", 24)
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#26364e") if state == "normal" else Color("#3e5472")
		style.set_corner_radius_all(12)
		button.add_theme_stylebox_override(state, style)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color("#fff0c7"))
	add_child(button)
	return button

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1152, 720), Color("#060b18"))
	for star in stars:
		draw_circle(Vector2(star.x, star.y), star.z, Color("#c9d8ee"))

func _process(delta: float) -> void:
	if not paused and not static_view:
		elapsed = minf(42.0, elapsed + delta)
		crawl.material.set_shader_parameter("progress", elapsed / 27.0)
		if elapsed >= 42:
			pause_button.text = "CREDITS_RESTART"

func _pause() -> void:
	if elapsed >= 42:
		elapsed = 0
		paused = false
	else:
		paused = not paused
	pause_button.text = "CREDITS_RESUME" if paused else "CREDITS_PAUSE"

func _set_static(value: bool) -> void:
	static_view = value
	crawl.visible = not value
	static_scroll.visible = value
	pause_button.disabled = value
	static_button.text = "CREDITS_CRAWL" if value else "CREDITS_STATIC"
	static_button.disabled = bool(Accessibility.options.reduced_motion)

func _accessibility_changed() -> void:
	_fit_crawl.call_deferred()
	if Accessibility.options.reduced_motion:
		_set_static(true)
	else:
		static_button.disabled = false

func _input(event: InputEvent) -> void:
	if Accessibility.panel.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_back()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_SPACE and not static_view:
			_pause()
			get_viewport().set_input_as_handled()

func _back() -> void:
	get_tree().change_scene_to_file("res://menu/main_menu.tscn")
