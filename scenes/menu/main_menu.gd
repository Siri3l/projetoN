extends Control

const LOOK = preload("res://scenes/menu/menu_look.gd")
const ART := preload("res://scripts/ui/svg_art.gd")
var player: Node2D
var start_button: Button
var settings_button: Button
var title: TextureRect
var elapsed := 0.0
var canvas: Control
var language_buttons: Array[Button] = []
var title_clicks := 0
const LOCALES := ["pt_BR", "en", "es", "fr"]

func _ready() -> void:
	if not BackgroundMusic.has_meta("menu_audio_loaded"):
		LOOK.load_audio()
		BackgroundMusic.set_meta("menu_audio_loaded", true)
	BackgroundMusic.play_music()
	player = $Character/Player
	canvas = LOOK.canvas(self, true)
	canvas.name = "CenterContainer"
	$Character.reparent(canvas)
	player.position = Vector2(224, 362)
	player.scale = Vector2(.36, .36)
	_build_menu()
	if not CharacterData.has_appearance:
		randomize_character()
		CharacterData.save_character(player)
	else:
		CharacterData.apply_to_player(player)
	UISounds.connect_buttons(self)
	start_button.grab_focus()
	preload("res://scenes/arcade/arcade_board.gd").offer_result(self)

func _build_menu() -> void:
	_build_languages()
	title = ART.place(canvas, preload("res://assets/branding/game_logo.svg"), Rect2(256, 24, 640, 132))
	title.name = "GameTitle"
	title.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title.pivot_offset = title.size / 2.0
	title.mouse_filter = Control.MOUSE_FILTER_STOP
	title.gui_input.connect(_on_title_input)
	LOOK.label(canvas, "MENU_INVITE", Rect2(276, 158, 600, 44), 25)
	var invitation := LOOK.label(canvas, "MENU_CLICK_ME", Rect2(166, 220, 320, 50), 34)
	invitation.name = "ClickMe"
	var arrows := TextureRect.new()
	arrows.texture = load("res://assets/ui/menu_arrows.svg")
	arrows.position = Vector2(166, 266)
	arrows.size = Vector2(320, 90)
	arrows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(arrows)
	var floor_ := Panel.new()
	floor_.position = Vector2(210, 593)
	floor_.size = Vector2(232, 22)
	floor_.add_theme_stylebox_override("panel", LOOK.box(Color("#d9d6bd"), 12, Color.TRANSPARENT))
	floor_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(floor_)
	canvas.move_child(floor_, 0)
	var character_button := Button.new()
	character_button.name = "PlayerCustom"
	character_button.position = Vector2(192, 280)
	character_button.size = Vector2(268, 328)
	character_button.set_meta("spoken_label", "KEY_PERSONALIZE")
	for state in ["normal", "hover", "pressed"]:
		character_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	character_button.pressed.connect(_on_player_custom_pressed)
	canvas.add_child(character_button)
	var menu := Control.new()
	menu.name = "Menu"
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(menu)
	start_button = _action(menu, "Control", "Start", Rect2(726, 262, 268, 268), Color("#f5c75b"), "MENU_PLAY", "res://assets/ui/menu_play.svg", _on_start_pressed, 134)
	var play_icon: TextureRect = start_button.get_node("Icon")
	play_icon.position = Vector2(86, 39)
	play_icon.size = Vector2(96, 96)
	LOOK.label(start_button, "MENU_PLAY", Rect2(20, 146, 228, 70), 48)
	var icon_size := 80 if LOOK.uses_touch_layout() else 64
	settings_button = _action(menu, "Control3", "Settings", Rect2(280, 687 - icon_size, icon_size, icon_size), LOOK.PAPER, "KEY_SETTINGS", "res://assets/ui/menu_gear.svg", _on_settings_pressed, 32)
	_action(menu, "CreditsControl", "Credits", Rect2(456, 687 - icon_size, icon_size, icon_size), Color("#aedbd4"), "KEY_CREDITS", "res://assets/ui/help.svg", _on_credits_pressed, 32)
	_action(menu, "Control4", "Quit", Rect2(808, 687 - icon_size, icon_size, icon_size), LOOK.PAPER, "KEY_QUIT", "res://assets/ui/menu_close.svg", _on_quit_pressed, 32)
	_action(menu, "HistoryControl", "History", Rect2(632, 687 - icon_size, icon_size, icon_size), Color("#f5ce71"), "ARCADE_TITLE", "res://assets/combat/icons/trophy.svg", _open_history, 32)
	LOOK.label(canvas, "ARCADE_TITLE", Rect2(584, 690, 160, 28), 18)
	LOOK.label(canvas, "KEY_SETTINGS", Rect2(202, 690, 220, 28), 18)
	LOOK.label(canvas, "KEY_CREDITS", Rect2(434, 690, 108, 28), 18)
	LOOK.label(canvas, "KEY_QUIT", Rect2(774, 690, 132, 28), 18)

func _action(parent: Control, holder_name: String, button_name: String, rect: Rect2, color: Color, tooltip: String, icon_path: String, action: Callable, radius: int) -> Button:
	var holder := Control.new()
	holder.name = holder_name
	holder.position = rect.position
	holder.size = rect.size
	parent.add_child(holder)
	var button := Button.new()
	button.name = button_name
	button.size = rect.size
	button.set_meta("spoken_label", tooltip)
	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	LOOK.button(button, color, radius)
	holder.add_child(button)
	if not icon_path.is_empty():
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.texture = load(icon_path)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.position = Vector2(12, 12)
		icon.size = rect.size - Vector2(24, 24)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(icon)
	button.pressed.connect(action)
	return button

func _open_history() -> void:
	var board := preload("res://scenes/arcade/arcade_board.gd").new()
	add_child(board)

func _process(delta: float) -> void:
	elapsed += delta
	title.rotation_degrees = 0.0 if Accessibility.options.reduced_motion else sin(elapsed * 1.6) * 4.0

func _on_title_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		title_clicks += 1
		if title_clicks == 3:
			title_clicks = 0
			get_tree().change_scene_to_file("res://scenes/parquinho/parquinho.tscn")

func _build_languages() -> void:
	var flags := ["br", "us", "es", "fr"]
	var names := ["Português", "English", "Español", "Français"]
	for i in range(4):
		var button := Button.new()
		button.name = "Language_" + LOCALES[i]
		button.position = Vector2(16 + i * 76, 16) if LOOK.uses_touch_layout() else Vector2(24 + i * 58, 16)
		button.size = Vector2(72, 72) if LOOK.uses_touch_layout() else Vector2(48, 48)
		button.set_meta("spoken_label", names[i])
		button.icon = load("res://assets/ui/flags/%s.svg" % flags[i])
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		button.add_theme_constant_override("icon_max_width", 32)
		LOOK.button(button, LOOK.PAPER, 32)
		for state in ["normal", "hover", "pressed"]:
			button.get_theme_stylebox(state).set_content_margin_all(6)
		button.pressed.connect(_choose_language.bind(i))
		canvas.add_child(button)
		language_buttons.append(button)
	_refresh_languages()

func _choose_language(index: int) -> void:
	TranslationServer.set_locale(LOCALES[index])
	var config := ConfigFile.new()
	config.set_value("interface", "locale", LOCALES[index])
	config.save("user://language.cfg")
	_refresh_languages()

func _refresh_languages() -> void:
	for i in range(language_buttons.size()):
		var style := language_buttons[i].get_theme_stylebox("normal") as LOOK.SVG_STYLE
		var selected: bool = LOCALES[i] == TranslationServer.get_locale()
		style.border_color = Color("#d79129") if selected else LOOK.INK
		style.border_width = 5 if selected else 3
		language_buttons[i].queue_redraw()

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/settings_menu.tscn")

func _on_credits_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/credits/credits.tscn")

func randomize_character() -> void:
	if player == null:
		push_warning("Player não foi definido no MainMenu.")
		return
	var appearance_rng := RandomNumberGenerator.new()
	appearance_rng.seed = GameData.menu_character_seed
	if not player.hair_colors.is_empty():
		player.set_hair_color(appearance_rng.randi_range(0, player.hair_colors.size() - 1))

	for part in ["shirt", "pants", "shoe"]:
		player.set_clothing_color(part, appearance_rng.randi_range(0, player.CLOTHING_COLORS.size() - 1))

	# Pele
	if not player.skin_colors.is_empty():
		player.change_skin(
			appearance_rng.randi_range(0, player.skin_colors.size() - 1)
		)

	# Cabelo
	var hair_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://assets/characters/avatar/hair/hair_%02d.svg" % i
		if ResourceLoader.exists(path):
			hair_files.append(i)

	if not hair_files.is_empty():
		player.change_hair(
			hair_files[appearance_rng.randi_range(0, hair_files.size() - 1)]
		)

	# Olhos
	var eyes_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://assets/characters/avatar/face/eyes/eyes_%02d.svg" % i
		if ResourceLoader.exists(path):
			eyes_files.append(i)

	if not eyes_files.is_empty():
		player.change_eyes(
			eyes_files[appearance_rng.randi_range(0, eyes_files.size() - 1)]
		)

	# Boca
	var mouth_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://assets/characters/avatar/face/mouth/mouth_%02d.svg" % i
		if ResourceLoader.exists(path):
			mouth_files.append(i)

	if not mouth_files.is_empty():
		player.change_mouth(
			mouth_files[appearance_rng.randi_range(0, mouth_files.size() - 1)]
		)

	# Camisa
	var shirt_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://assets/characters/avatar/wardrobe/top_%02d.svg" % i
		if ResourceLoader.exists(path):
			shirt_files.append(i)

	if not shirt_files.is_empty():
		player.change_shirt(
			shirt_files[appearance_rng.randi_range(0, shirt_files.size() - 1)]
		)

	# Calça
	var pants_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://assets/characters/avatar/wardrobe/bottom_%02d.svg" % i
		if ResourceLoader.exists(path):
			pants_files.append(i)

	if not pants_files.is_empty():
		player.change_pants(
			pants_files[appearance_rng.randi_range(0, pants_files.size() - 1)]
		)

	# Sapato
	var shoe_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://assets/characters/avatar/wardrobe/shoe_%02d.svg" % i
		if ResourceLoader.exists(path):
			shoe_files.append(i)

	if not shoe_files.is_empty():
		player.change_shoe(
			shoe_files[appearance_rng.randi_range(0, shoe_files.size() - 1)]
		)


# =========================================================
# SAIR
# =========================================================


func _on_quit_pressed() -> void:
	BackgroundMusic.quit_game()

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/minigame_select.tscn")

func _on_player_custom_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/character/character_creator.tscn")
