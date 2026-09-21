
extends Control


# =========================================================
# MENU
# =========================================================

@export var menu: VBoxContainer
@export var main_settings: VBoxContainer
@export var video_settings: VBoxContainer
@export var audio_settings: VBoxContainer
@export var controls_settings: VBoxContainer
@export var language_settings: VBoxContainer
@export var back_button: Button


# =========================================================
# BOTÕES
# =========================================================

@export var settings_button: Button
@export var video_button: Button
@export var audio_button: Button
@export var controls_button: Button
@export var language_button: Button


# =========================================================
# PERSONAGEM
# =========================================================

@export var player: Node2D


# =========================================================
# NAVEGAÇÃO
# =========================================================

var nav_stack: Array[Control] = []
var current_panel: Control


# =========================================================
# READY
# =========================================================

func _ready():

	# -------------------------
	# MENU
	# -------------------------

	current_panel = menu

	_show_panel(menu)
	_update_back_button()


	# -------------------------
	# BOTÕES
	# -------------------------

	back_button.pressed.connect(_on_back_pressed)

	settings_button.pressed.connect(
		_navigate_to.bind(main_settings)
	)

	video_button.pressed.connect(
		_navigate_to.bind(video_settings)
	)

	audio_button.pressed.connect(
		_navigate_to.bind(audio_settings)
	)

	controls_button.pressed.connect(
		_navigate_to.bind(controls_settings)
	)

	language_button.pressed.connect(
		_navigate_to.bind(language_settings)
	)


	# -------------------------
	# PERSONAGEM
	# -------------------------

	randomize_character()


# =========================================================
# MOSTRAR PAINEL
# =========================================================

func _show_panel(panel: Control):
	panel.visible = true


# =========================================================
# BOTÃO VOLTAR
# =========================================================

func _update_back_button():
	back_button.visible = nav_stack.size() > 0


# =========================================================
# NAVEGAR
# =========================================================

func _navigate_to(panel: Control):

	if current_panel:
		nav_stack.append(current_panel)
		current_panel.visible = false

	current_panel = panel

	_show_panel(current_panel)
	_update_back_button()


# =========================================================
# VOLTAR
# =========================================================

func _on_back_pressed():

	if nav_stack.is_empty():
		return

	current_panel.visible = false

	current_panel = nav_stack.pop_back()

	_show_panel(current_panel)

	_update_back_button()


# =========================================================
# RANDOMIZAR PERSONAGEM
# =========================================================

func randomize_character():

	if player == null:
		push_warning("Player não foi definido no MainMenu.")
		return


	# -------------------------
	# PELE
	# -------------------------

	var skin_index: int = randi_range(
		0,
		player.skin_colors.size() - 1
	)

	player.change_skin(skin_index)


	# -------------------------
	# CABELO
	# -------------------------

	var hair_index: int = randi_range(1, 5)

	player.change_hair(hair_index)


	# -------------------------
	# OLHOS
	# -------------------------

	var eyes_index: int = randi_range(1, 5)

	player.change_eyes(eyes_index)


	# -------------------------
	# BOCA
	# -------------------------

	var mouth_index: int = randi_range(1, 5)

	player.change_mouth(mouth_index)


	# -------------------------
	# CAMISA
	# -------------------------

	var shirt_index: int = randi_range(1, 4)

	player.change_shirt(shirt_index)


	# -------------------------
	# CALÇA
	# -------------------------

	var pants_index: int = randi_range(1, 4)

	player.change_pants(pants_index)


	# -------------------------
	# SAPATO
	# -------------------------

	var shoe_index: int = randi_range(1, 4)

	player.change_shoe(shoe_index)


# =========================================================
# SAIR
# =========================================================

func _on_quit_pressed():

	get_tree().quit()


# =========================================================
# COMEÇAR
# =========================================================

func _on_start_pressed():

	# Coloque aqui a cena do jogo posteriormente.
	# Exemplo:
	# get_tree().change_scene_to_file("res://game/game.tscn")

	pass
