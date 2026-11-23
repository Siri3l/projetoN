extends Control

const ART := preload("res://scripts/svg_art.gd")
const SVG_STYLE := preload("res://scripts/svg_style.gd")
const PLAYER_SCENE := preload("res://scenes/character/player.tscn")
const CONFIRM := preload("res://assets/ui/theme/confirm.svg")
const INK := Color("#26374b")
const ACCENT := Color("#70bf9b")
var player: Node2D
var pages: Array[Control] = []
var tabs: Array[Button] = []
var refreshers: Array[Callable] = []
var selected_page := 0
var helper: Label
var groups: Array[Array] = [[], [], [], [], []]
var group_index := 0
var group_caption: Label
var previous_group: Button
var next_group: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ui_theme: Theme = preload("res://assets/ui/theme/interface.tres").duplicate()
	ui_theme.default_font_size = 28
	ui_theme.default_font = Accessibility.interface_font
	for type in ["Label", "Button"]:
		for color in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			ui_theme.set_color(color, type, INK)
	theme = ui_theme
	ART.background(self).self_modulate = Color("#fff6e6")
	_label(self, "CUSTOM_TITLE", Rect2(32, 16, 800, 62), 36)
	var preview := _panel(self, Rect2(32, 100, 400, 500), Color("#d9eff0"))
	preview.name = "Preview"
	player = PLAYER_SCENE.instantiate()
	player.name = "Avatar"
	preview.add_child(player)
	player.position = Vector2(67, 138)
	player.scale = Vector2(.43, .43)
	CharacterData.apply_to_player(player)
	var editor := _panel(self, Rect2(456, 100, 664, 500), Color.WHITE)
	var tab_row := HBoxContainer.new()
	editor.add_child(tab_row)
	tab_row.position = Vector2(16, 16)
	tab_row.size = Vector2(632, 68)
	tab_row.add_theme_constant_override("separation", 8)
	for key in ["CUSTOM_BODY", "KEY_HAIR", "CUSTOM_FACE", "CUSTOM_OUTFIT"]:
		var index := tabs.size()
		var tab := _button(key, Vector2(152, 64))
		tab.add_theme_font_size_override("font_size", 21)
		tab_row.add_child(tab)
		tab.pressed.connect(show_page.bind(index))
		tabs.append(tab)
		var page := Control.new()
		page.name = "Page%d" % index
		page.position = Vector2(18, 98)
		page.size = Vector2(628, 326)
		editor.add_child(page)
		pages.append(page)
	previous_group = _arrow_button(Vector2(100, 58), false)
	next_group = _arrow_button(Vector2(100, 58), true)
	for button in [previous_group, next_group]:
		editor.add_child(button)
	previous_group.position = Vector2(18, 432)
	next_group.position = Vector2(546, 432)
	previous_group.pressed.connect(_change_group.bind(-1))
	next_group.pressed.connect(_change_group.bind(1))
	group_caption = _label(editor, "", Rect2(128, 432, 408, 58), 23)
	group_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	group_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var body := _group(0, "CUSTOM_SKIN_HINT")
	_label(body, "CUSTOM_SKIN_HINT", Rect2(), 28)
	_palette(body, player.skin_colors, "skin", 8)
	var hair := _group(1, "CUSTOM_PICK_HAIR")
	_label(hair, "CUSTOM_PICK_HAIR", Rect2(), 28)
	_gallery(hair, "hair", player.HAIR_STYLE_COUNT, false, [1, 2, 3, 11, 12, 4])
	hair = _group(1, "CUSTOM_PICK_HAIR")
	_label(hair, "CUSTOM_PICK_HAIR", Rect2(), 28)
	_gallery(hair, "hair", player.HAIR_STYLE_COUNT, false, [5, 6, 7, 8, 9, 10])
	hair = _group(1, "CUSTOM_COLOR")
	_label(hair, "CUSTOM_COLOR", Rect2(), 28)
	_palette(hair, player.hair_colors, "hair", 8)
	hair = _group(1, "CUSTOM_HAIR_ACCESSORY")
	_label(hair, "CUSTOM_HAIR_ACCESSORY", Rect2(), 28)
	_gallery(hair, "hair_accessory", player.HAIR_ACCESSORY_COUNT, true)
	hair = _group(1, "CUSTOM_ACCESSORY_COLOR")
	_label(hair, "CUSTOM_ACCESSORY_COLOR", Rect2(), 28)
	_palette(hair, player.CLOTHING_COLORS, "accessory", 8)
	var face := _group(2, "CUSTOM_FACE")
	_selector(face, "KEY_EYES", "eyes", player.EYES_COUNT)
	_selector(face, "KEY_MOUTH", "mouth", player.MOUTH_COUNT)
	_selector(face, "KEY_NOSE", "nose", player.NOSE_COUNT)
	face = _group(2, "CUSTOM_GLASSES")
	_label(face, "CUSTOM_GLASSES", Rect2(), 28)
	_gallery(face, "face_accessory", player.FACE_ACCESSORY_COUNT, true)
	var outfit := _group(3, "CUSTOM_READY_OUTFITS")
	_label(outfit, "CUSTOM_READY_OUTFITS", Rect2(), 28)
	var suits := GridContainer.new()
	suits.columns = 3
	outfit.add_child(suits)
	suits.add_theme_constant_override("h_separation", 10)
	suits.add_theme_constant_override("v_separation", 10)
	for index in [3, 4, 0, 1, 2]:
		var button := _button(["CUSTOM_GYM_SUIT", "CUSTOM_KIMONO", "CUSTOM_BALLET", "CUSTOM_SPORTS", "CUSTOM_CASUAL"][index], Vector2(194, 76), Color("#e6e0f6"))
		button.add_theme_font_size_override("font_size", 24)
		suits.add_child(button)
		button.pressed.connect(_outfit.bind(index))
	_selector(_group(3, "CUSTOM_TOP"), "CUSTOM_TOP", "shirt", player.SHIRT_STYLE_COUNT, true)
	_selector(_group(3, "CUSTOM_BOTTOM"), "CUSTOM_BOTTOM", "pants", player.PANTS_STYLE_COUNT, true)
	_selector(_group(3, "CUSTOM_SHOES"), "CUSTOM_SHOES", "shoe", player.SHOE_STYLE_COUNT, true)
	var back := _button("KEY_BACK", Vector2(180, 64))
	add_child(back)
	back.position = Vector2(32, 624)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn"))
	var random_button := _button("CUSTOM_SURPRISE", Vector2(220, 64))
	add_child(random_button)
	random_button.position = Vector2(232, 624)
	random_button.pressed.connect(randomize_character)
	helper = _label(self, "CUSTOM_TAP_HINT", Rect2(472, 624, 340, 64), 24)
	var save := _button("CUSTOM_DONE", Vector2(280, 64), ACCENT)
	add_child(save)
	save.position = Vector2(840, 624)
	save.pressed.connect(save_character)
	show_page(0)
	UISounds.connect_buttons(self)

func _group(index: int, key: String) -> VBoxContainer:
	var group := VBoxContainer.new()
	group.size.x = 628
	group.add_theme_constant_override("separation", 8)
	group.set_meta("title", key)
	pages[index].add_child(group)
	groups[index].append(group)
	return group

func _change_group(direction: int) -> void:
	group_index = wrapi(group_index + direction, 0, groups[selected_page].size())
	_update_group()

func _update_group() -> void:
	var items := groups[selected_page]
	for i in range(items.size()):
		items[i].visible = i == group_index
	var show_controls := items.size() > 1
	previous_group.visible = show_controls
	next_group.visible = show_controls
	group_caption.visible = show_controls
	group_caption.text = "%s   %d / %d" % [tr(items[group_index].get_meta("title")), group_index + 1, items.size()]

func _panel(parent: Node, rect: Rect2, color: Color) -> Panel:
	var panel := Panel.new()
	parent.add_child(panel)
	panel.position = rect.position
	panel.size = rect.size
	panel.add_theme_stylebox_override("panel", _style(color))
	return panel

func _style(color: Color, outline: Color = Color.TRANSPARENT) -> SVG_STYLE:
	return SVG_STYLE.new(color, outline, 4, 18)

func _button(key: String, minimum: Vector2, color := Color("#edf1f6")) -> Button:
	var button := Button.new()
	button.text = key
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.custom_minimum_size = minimum
	button.add_theme_stylebox_override("normal", _style(color))
	button.add_theme_stylebox_override("hover", _style(color.lightened(.08), INK))
	button.add_theme_stylebox_override("pressed", _style(color.darkened(.08), INK))
	button.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, INK))
	return button

func _arrow_button(minimum: Vector2, forward: bool) -> Button:
	var button := _button("", minimum)
	button.icon = preload("res://assets/ui/next.svg") if forward else preload("res://assets/ui/previous.svg")
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.tooltip_text = "CUSTOM_NEXT" if forward else "CUSTOM_PREVIOUS"
	return button

func _label(parent: Node, key: String, rect: Rect2, font_size: int) -> Label:
	var label := Label.new()
	parent.add_child(label)
	label.text = key
	label.position = rect.position
	label.size = rect.size
	label.add_theme_font_size_override("font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent is Container:
		label.custom_minimum_size = Vector2(580, 44)
	return label

func _palette(parent: Node, colors: Array, part: String, columns: int) -> void:
	var grid := GridContainer.new()
	parent.add_child(grid)
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	var swatches: Array[Button] = []
	for i in range(colors.size()):
		var button := _button("", Vector2(64, 64), colors[i])
		button.name = "Color_%s_%d" % [part, i]
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(button)
		button.tooltip_text = tr("CUSTOM_COLOR") + " %d" % (i + 1)
		button.pressed.connect(_choose_color.bind(part, i))
		swatches.append(button)
	var update := func():
		var property := "skin_index" if part == "skin" else ("hair_color_index" if part == "hair" else ("accessory_color_index" if part == "accessory" else part + "_color_index"))
		var selected: int = player.get(property)
		for i in range(swatches.size()):
			swatches[i].tooltip_text = tr("CUSTOM_COLOR") + " %d" % (i + 1)
			swatches[i].add_theme_stylebox_override("normal", _style(colors[i], INK if i == selected else Color.TRANSPARENT))
			swatches[i].icon = CONFIRM if i == selected else null
			var mark_color := Color.BLACK if colors[i].get_luminance() > .35 else Color.WHITE
			for state in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]:
				swatches[i].add_theme_color_override(state, mark_color)
	refreshers.append(update)
	update.call()

func _path(part: String, index: int) -> String:
	match part:
		"hair": return "res://assets/characters/avatar/hair/hair_%02d.svg" % index
		"face_accessory": return "res://assets/characters/avatar/accessories/face_%02d.svg" % index
		"hair_accessory": return "res://assets/characters/avatar/accessories/hair_%02d.svg" % index
		"eyes", "mouth", "nose": return "res://assets/characters/avatar/face/%s/%s_%02d.svg" % [part, part, index]
		"shirt": return "res://assets/characters/avatar/wardrobe/top_%02d.svg" % index
		"pants": return "res://assets/characters/avatar/wardrobe/bottom_%02d.svg" % index
		"shoe": return "res://assets/characters/avatar/wardrobe/foot.svg" if index == 0 else "res://assets/characters/avatar/wardrobe/shoe_%02d.svg" % index
	return ""

func _gallery(parent: Node, part: String, count: int, include_none: bool, indices: Array = []) -> void:
	var grid := GridContainer.new()
	parent.add_child(grid)
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	if indices.is_empty():
		indices = range(0 if include_none else 1, count + 1)
	for index in indices:
		var key := "CUSTOM_NONE" if index == 0 else "CUSTOM_%s_%02d" % [part.to_upper(), index]
		var button := _button(key, Vector2(144, 80))
		button.name = "Option_%s_%02d" % [part, index]
		button.add_theme_font_size_override("font_size", 18)
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 48)
		if index != 0:
			button.icon = load(_path(part, index))
		grid.add_child(button)
		var mark := ART.place(button, CONFIRM, Rect2(8, 8, 22, 22))
		mark.self_modulate = INK
		button.pressed.connect(_choose_style.bind(part, index))
		var update := func():
			var selected: bool = player.get(part + "_index") == index
			button.add_theme_stylebox_override("normal", _style(Color("#e2f4ed") if selected else Color("#f1f3f8"), INK if selected else Color.TRANSPARENT))
			button.text = tr(key)
			mark.visible = selected
			if part == "hair" or part == "hair_accessory":
				var tint: Color = player.hair_colors[player.hair_color_index] if part == "hair" else player.CLOTHING_COLORS[player.accessory_color_index]
				button.add_theme_color_override("icon_normal_color", tint)
				button.add_theme_color_override("icon_hover_color", tint)
		refreshers.append(update)

func _selector(parent: Node, title: String, part: String, count: int, with_colors := false) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	row.add_theme_constant_override("separation", 8)
	var title_label := _label(row, title, Rect2(), 23)
	title_label.custom_minimum_size = Vector2(146, 65)
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var previous := _arrow_button(Vector2(65, 65), false)
	row.add_child(previous)
	var picture := TextureRect.new()
	row.add_child(picture)
	picture.custom_minimum_size = Vector2(120, 65)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var next := _arrow_button(Vector2(65, 65), true)
	row.add_child(next)
	var caption := _label(row, "", Rect2(), 24)
	caption.custom_minimum_size = Vector2(160, 65)
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	previous.pressed.connect(_cycle.bind(part, -1, count))
	next.pressed.connect(_cycle.bind(part, 1, count))
	if with_colors:
		_palette(parent, player.CLOTHING_COLORS, part, 8)
	var update := func():
		var index: int = player.get(part + "_index")
		picture.texture = load(_path(part, index))
		picture.modulate = player.CLOTHING_COLORS[player.get(part + "_color_index")] if with_colors else Color.WHITE
		caption.text = "%d / %d" % [index, count]
		if part == "shoe" and index == 0:
			caption.text = "CUSTOM_BAREFOOT"
			picture.modulate = player.skin_colors[player.skin_index]
	refreshers.append(update)

func _choose_style(part: String, index: int) -> void:
	player.call("change_" + part, index)
	_refresh()

func _cycle(part: String, direction: int, count: int) -> void:
	var first := 0 if part in ["shoe", "face_accessory", "hair_accessory"] else 1
	var amount := count + 1 if first == 0 else count
	var index: int = wrapi(int(player.get(part + "_index")) - first + direction, 0, amount) + first
	player.call("change_" + part, index)
	_refresh()

func _choose_color(part: String, index: int) -> void:
	match part:
		"skin": player.change_skin(index)
		"hair": player.set_hair_color(index)
		"accessory": player.set_accessory_color(index)
		_: player.set_clothing_color(part, index)
	_refresh()

func _outfit(index: int) -> void:
	var top: int = [7, 8, 9, 1, 2][index]
	var bottom: int = [7, 8, 9, 2, 1][index]
	player.change_shirt(top)
	player.change_pants(bottom)
	player.change_shoe(0 if index < 3 else 1)
	_refresh()
	Accessibility.announce(["CUSTOM_GYM_SUIT", "CUSTOM_KIMONO", "CUSTOM_BALLET", "CUSTOM_SPORTS", "CUSTOM_CASUAL"][index])

func _refresh() -> void:
	for update in refreshers:
		update.call()

func show_page(index: int) -> void:
	selected_page = index
	group_index = 0
	for i in range(pages.size()):
		pages[i].visible = i == index
		tabs[i].add_theme_stylebox_override("normal", _style(ACCENT if i == index else Color("#edf1f6"), INK if i == index else Color.TRANSPARENT))
	_update_group()
	_refresh()

func randomize_character() -> void:
	player.change_skin(randi_range(0, player.skin_colors.size() - 1))
	player.change_hair(randi_range(1, player.HAIR_STYLE_COUNT))
	player.set_hair_color(randi_range(0, player.hair_colors.size() - 1))
	player.change_eyes(randi_range(1, player.EYES_COUNT))
	player.change_mouth(randi_range(1, player.MOUTH_COUNT))
	player.change_nose(randi_range(1, player.NOSE_COUNT))
	player.change_shirt(randi_range(1, player.SHIRT_STYLE_COUNT))
	player.change_pants(randi_range(1, player.PANTS_STYLE_COUNT))
	player.change_shoe(randi_range(0, player.SHOE_STYLE_COUNT))
	player.change_face_accessory(randi_range(0, player.FACE_ACCESSORY_COUNT))
	player.change_hair_accessory(randi_range(0, player.HAIR_ACCESSORY_COUNT))
	player.set_accessory_color(randi_range(0, player.CLOTHING_COLORS.size() - 1))
	for part in ["shirt", "pants", "shoe"]:
		player.set_clothing_color(part, randi_range(0, player.CLOTHING_COLORS.size() - 1))
	_refresh()

func save_character() -> void:
	if CharacterData.persist_character(player) != OK:
		helper.text = "CUSTOM_SAVE_ERROR"
		Accessibility.announce(tr("CUSTOM_SAVE_ERROR"))
		return
	get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh.call_deferred()
		_update_group.call_deferred()
