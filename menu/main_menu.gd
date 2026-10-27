
extends Control


# =========================================================
# BOTÕES DO MENU PRINCIPAL
# =========================================================

@onready var start_button: Button = $CenterContainer/Menu/Control/Start

@export var settings_button: Button
@export var player: Node2D


# =========================================================
# INICIALIZAÇÃO
# =========================================================

func _ready() -> void:
	BackgroundMusic.play_music()
	_add_credits_button()
	UISounds.connect_buttons(self)
	if player != null:
		if not GameData.session_character_initialized:
			randomize_character()
			CharacterData.save_character(player)
			GameData.session_character_initialized = true
		else:
			CharacterData.apply_to_player(player)
	else:
		push_warning("Player não foi definido no MainMenu.")


# =========================================================
# CONFIGURAÇÕES
# =========================================================

func _on_settings_pressed() -> void:
	var path := "res://menu/settings_menu.tscn"

	if ResourceLoader.exists(path):
		get_tree().change_scene_to_file(path)
	else:
		push_warning(
			"Cena de configurações não encontrada: " + path
		)

func _add_credits_button() -> void:
	var menu = $CenterContainer/Menu
	var holder := Control.new()
	holder.name = "CreditsControl"
	holder.custom_minimum_size = Vector2(240, 64)
	menu.add_child(holder)
	menu.move_child(holder, 2)
	var button := Button.new()
	button.name = "Credits"
	button.text = "KEY_CREDITS"
	holder.add_child(button)
	button.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var model: Button = $CenterContainer/Menu/Control3/Settings
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, model.get_theme_stylebox(state))
	button.add_theme_color_override("font_color", Color.BLACK)
	button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/credits/credits.tscn"))


# =========================================================
# PERSONALIZAR PERSONAGEM
# =========================================================




# =========================================================
# RANDOMIZAR PERSONAGEM
# =========================================================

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
		var path := "res://character/hair/hair_%02d.svg" % i
		if ResourceLoader.exists(path):
			hair_files.append(i)

	if not hair_files.is_empty():
		player.change_hair(
			hair_files[appearance_rng.randi_range(0, hair_files.size() - 1)]
		)

	# Olhos
	var eyes_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://character/face/eyes/eyes_%02d.svg" % i
		if ResourceLoader.exists(path):
			eyes_files.append(i)

	if not eyes_files.is_empty():
		player.change_eyes(
			eyes_files[appearance_rng.randi_range(0, eyes_files.size() - 1)]
		)

	# Boca
	var mouth_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://character/face/mouth/mouth_%02d.svg" % i
		if ResourceLoader.exists(path):
			mouth_files.append(i)

	if not mouth_files.is_empty():
		player.change_mouth(
			mouth_files[appearance_rng.randi_range(0, mouth_files.size() - 1)]
		)

	# Camisa
	var shirt_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://character/wardrobe/top_%02d.svg" % i
		if ResourceLoader.exists(path):
			shirt_files.append(i)

	if not shirt_files.is_empty():
		player.change_shirt(
			shirt_files[appearance_rng.randi_range(0, shirt_files.size() - 1)]
		)

	# Calça
	var pants_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://character/wardrobe/bottom_%02d.svg" % i
		if ResourceLoader.exists(path):
			pants_files.append(i)

	if not pants_files.is_empty():
		player.change_pants(
			pants_files[appearance_rng.randi_range(0, pants_files.size() - 1)]
		)

	# Sapato
	var shoe_files: Array[int] = []
	for i in range(1, 100):
		var path := "res://character/wardrobe/shoe_%02d.svg" % i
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
	get_tree().quit()


# =========================================================
# INICIAR JOGO
# =========================================================

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://scenes/minigame_select.tscn"
	)


func _on_player_custom_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://character/character_creator.tscn"
)
