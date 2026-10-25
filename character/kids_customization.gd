extends Control

const PLAYER_SCENE := preload("res://character/player.tscn")
const INK := Color("#26374b")
const ACCENT := Color("#70bf9b")
var player: Node2D
var pages: Array[Control] = []
var tabs: Array[Button] = []
var refreshers: Array[Callable] = []
var selected_page := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ui_theme: Theme = preload("res://tema_principal.tres").duplicate()
	ui_theme.default_font_size = 24
	ui_theme.set_color("font_color", "Label", INK)
	ui_theme.set_color("font_color", "Button", INK)
	ui_theme.set_color("font_hover_color", "Button", INK)
	ui_theme.set_color("font_pressed_color", "Button", INK)
	theme = ui_theme
	var background := ColorRect.new()
	background.color = Color("#fff6e6")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label(self, "CUSTOM_TITLE", Rect2(32, 20, 1088, 56), 36)
	var preview := _panel(self, Rect2(32, 100, 440, 500), Color("#d9eff0"))
	preview.name = "Preview"
	player = PLAYER_SCENE.instantiate()
	player.name = "Avatar"
	preview.add_child(player)
	player.position = Vector2(103, 166)
	player.scale = Vector2(.42, .42)
	CharacterData.apply_to_player(player)
	var editor := _panel(self, Rect2(496, 100, 624, 500), Color.WHITE)
	var tab_row := HBoxContainer.new()
	editor.add_child(tab_row)
	tab_row.position = Vector2(12, 12)
	tab_row.size = Vector2(600, 92)
	tab_row.add_theme_constant_override("separation", 8)
	var keys := ["CUSTOM_BODY", "KEY_HAIR", "CUSTOM_FACE", "CUSTOM_OUTFIT"]
	var icons := ["body", "hair", "face", "outfit"]
	for i in range(keys.size()):
		var tab := _button(keys[i], Vector2(144, 84))
		tab.icon = load("res://assets/ui/%s.svg" % icons[i])
		tab.expand_icon = true
		tab.add_theme_constant_override("icon_max_width", 34)
		tab.add_theme_font_size_override("font_size", 18)
		tab_row.add_child(tab)
		tab.pressed.connect(show_page.bind(i))
		tabs.append(tab)
		var page := VBoxContainer.new()
		editor.add_child(page)
		page.position = Vector2(24, 124)
		page.size = Vector2(576, 352)
		page.add_theme_constant_override("separation", 14)
		pages.append(page)
	_label(pages[0], "CUSTOM_SKIN_HINT", Rect2(), 26)
	_palette(pages[0], player.skin_colors, "skin", 8)
	_selector(pages[1], "KEY_HAIR", "hair", 4)
	_label(pages[1], "CUSTOM_COLOR", Rect2(), 24)
	_palette(pages[1], player.hair_colors, "hair", 7)
	_selector(pages[2], "KEY_EYES", "eyes", 3)
	_selector(pages[2], "KEY_MOUTH", "mouth", 3)
	_selector(pages[2], "KEY_NOSE", "nose", 2)
	_selector(pages[3], "CUSTOM_TOP", "shirt", player.SHIRT_STYLE_COUNT, true)
	_selector(pages[3], "CUSTOM_BOTTOM", "pants", player.PANTS_STYLE_COUNT, true)
	_selector(pages[3], "CUSTOM_SHOES", "shoe", player.SHOE_STYLE_COUNT, true)
	var back := _button("KEY_BACK", Vector2(180, 64))
	add_child(back)
	back.position = Vector2(32, 624)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://menu/main_menu.tscn"))
	var random_button := _button("CUSTOM_SURPRISE", Vector2(236, 64))
	add_child(random_button)
	random_button.position = Vector2(236, 624)
	random_button.pressed.connect(randomize_character)
	var save := _button("CUSTOM_DONE", Vector2(280, 64), ACCENT)
	add_child(save)
	save.position = Vector2(840, 624)
	save.pressed.connect(save_character)
	show_page(0)
	UISounds.connect_buttons(self)


func _panel(parent: Node, rect: Rect2, color: Color) -> Panel:
	var panel := Panel.new()
	parent.add_child(panel)
	panel.position = rect.position
	panel.size = rect.size
	panel.add_theme_stylebox_override("panel", _style(color))
	return panel


func _style(color: Color, outline: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(18)
	style.set_border_width_all(3)
	style.border_color = outline
	style.content_margin_left = 10
	style.content_margin_right = 10
	return style


func _button(key: String, minimum: Vector2, color := Color("#edf1f6")) -> Button:
	var button := Button.new()
	button.text = key
	button.custom_minimum_size = minimum
	button.add_theme_stylebox_override("normal", _style(color))
	button.add_theme_stylebox_override("hover", _style(color.lightened(.08), INK))
	button.add_theme_stylebox_override("pressed", _style(color.darkened(.08), INK))
	button.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, INK))
	return button


func _label(parent: Node, key: String, rect: Rect2, font_size: int) -> Label:
	var label := Label.new()
	parent.add_child(label)
	label.text = key
	label.position = rect.position
	label.size = rect.size
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _palette(parent: Node, colors: Array, part: String, columns: int) -> void:
	var grid := GridContainer.new()
	parent.add_child(grid)
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	var swatches: Array[Button] = []
	for i in range(colors.size()):
		var button := _button("", Vector2(58, 58), colors[i])
		grid.add_child(button)
		button.tooltip_text = tr("CUSTOM_COLOR") + " %d" % (i + 1)
		button.pressed.connect(_choose_color.bind(part, i))
		swatches.append(button)
	var update := func():
		var selected: int = player.skin_index if part == "skin" else player.hair_color_index
		for i in range(swatches.size()):
			swatches[i].add_theme_stylebox_override("normal", _style(colors[i], INK if i == selected else Color.TRANSPARENT))
			swatches[i].text = "✓" if i == selected else ""
	refreshers.append(update)
	update.call()


func _selector(parent: Node, title: String, part: String, count: int, with_colors := false) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	row.custom_minimum_size = Vector2(576, 72)
	row.add_theme_constant_override("separation", 10)
	var caption := _label(row, title, Rect2(), 18)
	caption.custom_minimum_size = Vector2(122, 64)
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var previous := _button("‹", Vector2(62, 64))
	row.add_child(previous)
	var picture := TextureRect.new()
	row.add_child(picture)
	picture.custom_minimum_size = Vector2(92, 64)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var next := _button("›", Vector2(62, 64))
	row.add_child(next)
	previous.pressed.connect(_cycle.bind(part, -1, count))
	next.pressed.connect(_cycle.bind(part, 1, count))
	if with_colors:
		var palette := GridContainer.new()
		row.add_child(palette)
		palette.columns = 3
		for i in range(player.CLOTHING_COLORS.size()):
			var swatch := _button("", Vector2(38, 32), player.CLOTHING_COLORS[i])
			palette.add_child(swatch)
			swatch.pressed.connect(_choose_color.bind(part, i))
			var mark := func():
				swatch.text = "✓" if player.get(part + "_color_index") == i else ""
				swatch.disabled = part == "shoe" and player.shoe_index == 0
				swatch.modulate.a = .35 if swatch.disabled else 1.0
			refreshers.append(mark)
	var update := func():
		var index: int = player.get(part + "_index")
		var path: String
		match part:
			"hair": path = "res://character/hair/hair_%02d.svg" % index
			"eyes", "mouth", "nose": path = "res://character/face/%s/%s_%02d.svg" % [part, part, index]
			"shirt": path = "res://character/wardrobe/top_%02d.svg" % index
			"pants": path = "res://character/wardrobe/bottom_%02d.svg" % index
			"shoe": path = "res://character/wardrobe/foot.svg" if index == 0 else "res://character/wardrobe/shoe_%02d.svg" % index
		picture.texture = load(path)
		picture.modulate = player.CLOTHING_COLORS[player.get(part + "_color_index")] if with_colors else Color.WHITE
		if part == "hair":
			picture.material = player.hair.material
		if part == "shoe":
			caption.text = "CUSTOM_BAREFOOT" if index == 0 else title
			if index == 0:
				picture.modulate = player.skin_colors[player.skin_index]
	refreshers.append(update)


func _cycle(part: String, direction: int, count: int) -> void:
	var first := 0 if part == "shoe" else 1
	var amount := count + 1 if part == "shoe" else count
	var index: int = wrapi(int(player.get(part + "_index")) - first + direction, 0, amount) + first
	player.call("change_" + part, index)
	_refresh()


func _choose_color(part: String, index: int) -> void:
	match part:
		"skin": player.change_skin(index)
		"hair": player.set_hair_color(index)
		_: player.set_clothing_color(part, index)
	_refresh()


func _refresh() -> void:
	for update in refreshers:
		update.call()


func show_page(index: int) -> void:
	selected_page = index
	for i in range(pages.size()):
		pages[i].visible = i == index
		tabs[i].add_theme_stylebox_override("normal", _style(ACCENT if i == index else Color("#edf1f6")))
	_refresh()


func randomize_character() -> void:
	player.change_skin(randi_range(0, player.skin_colors.size() - 1))
	player.change_hair(randi_range(1, 4))
	player.set_hair_color(randi_range(0, player.hair_colors.size() - 1))
	for part in ["eyes", "mouth", "nose"]:
		player.call("change_" + part, randi_range(1, 2 if part == "nose" else 3))
	player.change_shirt(randi_range(1, player.SHIRT_STYLE_COUNT))
	player.change_pants(randi_range(1, player.PANTS_STYLE_COUNT))
	player.change_shoe(randi_range(0, player.SHOE_STYLE_COUNT))
	for part in ["shirt", "pants", "shoe"]:
		player.set_clothing_color(part, randi_range(0, player.CLOTHING_COLORS.size() - 1))
	_refresh()


func save_character() -> void:
	CharacterData.save_character(player)
	get_tree().change_scene_to_file("res://menu/main_menu.tscn")
