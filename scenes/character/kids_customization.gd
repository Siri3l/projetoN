extends Control

const ART := preload("res://scripts/ui/svg_art.gd")
const SVG_STYLE := preload("res://scripts/ui/svg_style.gd")
const PLAYER_SCENE := preload("res://scenes/character/player.tscn")
const CONFIRM := preload("res://assets/ui/theme/confirm.svg")
const INK := Color("#26374b")
const LOOK := preload("res://scenes/menu/menu_look.gd")
const SECTION_HEIGHT := 544.0
var player: Node2D
var pages: Array[Control] = []
var refreshers: Array[Callable] = []
var selected_page := 0
var helper: Label
var sections: Control
var previous_step: Button
var next_step: Button
var step_motion: Tween

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var canvas := LOOK.canvas(self)
	var preview := _panel(canvas, Rect2(24, 24, 366, 548), Color("#d9eff0"))
	preview.name = "Preview"
	player = PLAYER_SCENE.instantiate()
	player.name = "Avatar"
	preview.add_child(player)
	player.position = Vector2(54, 154)
	player.scale = Vector2(.43, .43)
	CharacterData.apply_to_player(player)
	if player.hair_accessory_index == 0:
		player.change_hair_accessory(1)
	var editor := _panel(canvas, Rect2(414, 24, 714, SECTION_HEIGHT), Color("#fffaf0"))
	editor.clip_contents = true
	sections = Control.new()
	editor.add_child(sections)
	var body := _section("CUSTOM_BODY")
	_palette(_group(body), player.skin_colors, "skin", 8)
	var suits := HBoxContainer.new()
	suits.add_theme_constant_override("separation", 10)
	_group(body).add_child(suits)
	suits.alignment = BoxContainer.ALIGNMENT_CENTER
	var outfit_names := ["CUSTOM_GYM_SUIT", "CUSTOM_KIMONO", "CUSTOM_BALLET", "CUSTOM_SPORTS", "CUSTOM_CASUAL"]
	for index in [3, 4, 0, 1, 2]:
		var button := _button("", Vector2(112, 112), Color("#e6e0f6"))
		button.set_meta("spoken_label", outfit_names[index])
		suits.add_child(button)
		_preview_picture(button, _path("shirt", [7, 8, 9, 1, 2][index]), Rect2(25, 4, 62, 55))
		_preview_picture(button, _path("pants", [7, 8, 9, 2, 1][index]), Rect2(28, 50, 56, 62))
		button.pressed.connect(_outfit.bind(index))
	var hair := _section("KEY_HAIR")
	var hairstyles := _group(hair)
	_gallery(hairstyles, "hair", player.HAIR_STYLE_COUNT)
	_palette(hairstyles, player.hair_colors, "hair", 10, 47)
	var accessories := _group(hair, "CUSTOM_HAIR_ACCESSORY")
	_selector(accessories, "CUSTOM_HAIR_ACCESSORY", "hair_accessory", player.HAIR_ACCESSORY_COUNT)
	_palette(accessories, player.CLOTHING_COLORS, "accessory", 9, 38)
	var face := _section("CUSTOM_FACE")
	_selector(_group(face, "KEY_EYES"), "KEY_EYES", "eyes", player.EYES_COUNT)
	_selector(_group(face, "KEY_MOUTH"), "KEY_MOUTH", "mouth", player.MOUTH_COUNT)
	_selector(_group(face, "KEY_NOSE"), "KEY_NOSE", "nose", player.NOSE_COUNT)
	_gallery(_group(face, "CUSTOM_GLASSES"), "face_accessory", player.FACE_ACCESSORY_COUNT, true)
	var outfit := _section("CUSTOM_OUTFIT")
	_selector(_group(outfit), "CUSTOM_TOP", "shirt", player.SHIRT_STYLE_COUNT, true)
	_selector(_group(outfit), "CUSTOM_BOTTOM", "pants", player.PANTS_STYLE_COUNT, true)
	_selector(_group(outfit), "CUSTOM_SHOES", "shoe", player.SHOE_STYLE_COUNT, true)
	_action(canvas, "BackButton", preload("res://assets/ui/mode_back.svg"), "KEY_BACK", Vector2(24, 596), Color("#e4edf1"), save_character)
	_action(canvas, "SurpriseButton", preload("res://assets/ui/surprise.svg"), "CUSTOM_SURPRISE", Vector2(207, 596), Color("#ffe1a2"), randomize_character)
	previous_step = _action(canvas, "PreviousStep", preload("res://assets/ui/chevron_up.svg"), "CUSTOM_PREVIOUS", Vector2(440, 596), Color("#e4edf1"), func(): _step(-1))
	next_step = _action(canvas, "NextStep", preload("res://assets/ui/chevron_down.svg"), "CUSTOM_NEXT", Vector2(617, 596), Color("#d9eff0"), func(): _step(1))
	_action(canvas, "DoneButton", CONFIRM, "CUSTOM_DONE", Vector2(964, 596), Color("#43896c"), save_character)
	helper = _label(canvas, "", Rect2(402, 686, 720, 30), 22)
	show_page(0)
	UISounds.connect_buttons(self)

func _section(title: String) -> VBoxContainer:
	var section := VBoxContainer.new()
	section.position = Vector2(18, 14 + pages.size() * SECTION_HEIGHT)
	section.size = Vector2(678, SECTION_HEIGHT - 28)
	section.add_theme_constant_override("separation", 8)
	sections.add_child(section)
	pages.append(section)
	_label(section, title, Rect2(), 26)
	return section

func _group(section: VBoxContainer, title := "") -> VBoxContainer:
	var group := VBoxContainer.new()
	section.add_child(group)
	group.size_flags_vertical = Control.SIZE_EXPAND_FILL
	group.alignment = BoxContainer.ALIGNMENT_CENTER
	group.add_theme_constant_override("separation", 4)
	if title != "":
		_label(group, title, Rect2(), 20)
	return group

func _action(parent: Control, button_name: String, icon: Texture2D, key: String, at: Vector2, fill: Color, action: Callable) -> Button:
	var button := Button.new()
	button.name = button_name
	parent.add_child(button)
	LOOK.icon_button(button, icon, key, Vector2(156, 86), fill)
	button.position = at
	button.pressed.connect(action)
	return button

func _preview_picture(parent: Control, path: String, bounds: Rect2) -> TextureRect:
	var picture := ART.place(parent, load(path), bounds)
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return picture

func _step(direction: int) -> void:
	show_page(clampi(selected_page + direction, 0, pages.size() - 1), true)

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
	button.set_meta("spoken_label", "CUSTOM_NEXT" if forward else "CUSTOM_PREVIOUS")
	return button

func _label(parent: Node, key: String, rect: Rect2, font_size: int) -> Label:
	var label := Label.new()
	parent.add_child(label)
	label.text = key
	label.position = rect.position
	label.size = rect.size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", INK)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent is Container:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.custom_minimum_size.y = font_size + 6
	return label

func _palette(parent: Node, colors: Array, part: String, columns: int, swatch_size := 58) -> void:
	var grid := GridContainer.new()
	parent.add_child(grid)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 6)
	var swatches: Array[Button] = []
	for i in range(colors.size()):
		var button := _button("", Vector2(swatch_size, swatch_size), colors[i])
		button.name = "Color_%s_%d" % [part, i]
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", swatch_size - 8)
		grid.add_child(button)
		button.set_meta("spoken_label", tr("CUSTOM_COLOR") + " %d" % (i + 1))
		button.pressed.connect(_choose_color.bind(part, i))
		swatches.append(button)
	var update := func():
		var property := "skin_index" if part == "skin" else ("hair_color_index" if part == "hair" else ("accessory_color_index" if part == "accessory" else part + "_color_index"))
		var selected: int = player.get(property)
		for i in range(swatches.size()):
			swatches[i].set_meta("spoken_label", tr("CUSTOM_COLOR") + " %d" % (i + 1))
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

func _gallery(parent: Node, part: String, count: int, include_none := false) -> void:
	var grid := GridContainer.new()
	parent.add_child(grid)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	for index in range(0 if include_none else 1, count + 1):
		var key := "CUSTOM_NONE" if index == 0 else "CUSTOM_%s_%02d" % [part.to_upper(), index]
		var button := _button("", Vector2(94, 62))
		button.set_meta("spoken_label", key)
		button.name = "Option_%s_%02d" % [part, index]
		button.add_theme_font_size_override("font_size", 18)
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 64)
		button.icon = preload("res://assets/ui/theme/cross.svg") if index == 0 else load(_path(part, index))
		if index == 0:
			button.add_theme_color_override("icon_normal_color", INK)
		grid.add_child(button)
		var mark := ART.place(button, CONFIRM, Rect2(8, 8, 22, 22))
		mark.self_modulate = INK
		button.pressed.connect(_choose_style.bind(part, index))
		var update := func():
			var selected: bool = player.get(part + "_index") == index
			button.add_theme_stylebox_override("normal", _style(Color("#e2f4ed") if selected else Color("#f1f3f8"), INK if selected else Color.TRANSPARENT))
			mark.visible = selected
			if part == "hair" or part == "hair_accessory":
				var tint: Color = player.hair_colors[player.hair_color_index] if part == "hair" else player.CLOTHING_COLORS[player.accessory_color_index]
				button.add_theme_color_override("icon_normal_color", tint)
				button.add_theme_color_override("icon_hover_color", tint)
		refreshers.append(update)

func _selector(parent: Node, title: String, part: String, count: int, with_colors := false) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var previous := _arrow_button(Vector2(74, 60), false)
	row.add_child(previous)
	var picture := TextureRect.new()
	row.add_child(picture)
	picture.custom_minimum_size = Vector2(156, 60)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var next := _arrow_button(Vector2(74, 60), true)
	row.add_child(next)
	picture.set_meta("spoken_label", title)
	previous.set_meta("spoken_label", title)
	next.set_meta("spoken_label", title)
	previous.pressed.connect(_cycle.bind(part, -1, count))
	next.pressed.connect(_cycle.bind(part, 1, count))
	if with_colors:
		_palette(parent, player.CLOTHING_COLORS, part, 9, 38)
	var update := func():
		var index: int = player.get(part + "_index")
		picture.texture = preload("res://assets/ui/theme/cross.svg") if index == 0 and part == "hair_accessory" else load(_path(part, index))
		picture.modulate = player.CLOTHING_COLORS[player.get(part + "_color_index")] if with_colors else Color.WHITE
		if part == "hair_accessory":
			picture.modulate = INK if index == 0 else player.CLOTHING_COLORS[player.accessory_color_index]
		if part == "shoe" and index == 0:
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

func show_page(index: int, animate := false) -> void:
	var previous := selected_page
	selected_page = index
	if step_motion and step_motion.is_running():
		step_motion.kill()
	for i in pages.size():
		pages[i].visible = i == index or (animate and i == previous)
	var target := -index * SECTION_HEIGHT
	if animate and previous != index and not Accessibility.options.reduced_motion:
		step_motion = create_tween()
		step_motion.tween_property(sections, "position:y", target, .25).set_trans(Tween.TRANS_CUBIC)
		step_motion.tween_callback(pages[previous].hide)
	else:
		sections.position.y = target
		pages[previous].visible = previous == index
	previous_step.disabled = index == 0
	next_step.disabled = index == pages.size() - 1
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
	player.change_hair_accessory(randi_range(1, player.HAIR_ACCESSORY_COUNT))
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
	elif what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(player):
		CharacterData.persist_character(player)
