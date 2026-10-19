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
@onready var start_button: Button = $CenterContainer/Menu/Control/Start
@onready var custom_button: Button = $CenterContainer/Menu/Control2/Custom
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
	start_button.pressed.connect(_on_start_pressed)
	custom_button.pressed.connect(_on_custom_pressed)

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

	CharacterData.apply_to_player(player)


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
# NAVEGAR ENTRE PAINÉIS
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
# CUSTOMIZAR
# =========================================================

func _on_custom_pressed():

	get_tree().change_scene_to_file(
		"res://character/character_creator.tscn"
	)


# =========================================================
# RANDOMIZAR PERSONAGEM
# =========================================================

func randomize_character():

	if player == null:

		push_warning(
			"Player não foi definido no MainMenu."
		)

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

	var hair_files := []

	for i in range(1, 100):

		var path := "res://character/hair/hair_%02d.svg" % i

		if ResourceLoader.exists(path):
			hair_files.append(i)


	if not hair_files.is_empty():

		var hair_index: int = hair_files[
			randi_range(0, hair_files.size() - 1)
		]

		player.change_hair(hair_index)


	# -------------------------
	# OLHOS
	# -------------------------

	var eyes_files := []

	for i in range(1, 100):

		var path := "res://character/face/eyes/eyes_%02d.svg" % i

		if ResourceLoader.exists(path):
			eyes_files.append(i)


	if not eyes_files.is_empty():

		var eyes_index: int = eyes_files[
			randi_range(0, eyes_files.size() - 1)
		]

		player.change_eyes(eyes_index)


	# -------------------------
	# BOCA
	# -------------------------

	var mouth_files := []

	for i in range(1, 100):

		var path := "res://character/face/mouth/mouth_%02d.svg" % i

		if ResourceLoader.exists(path):
			mouth_files.append(i)


	if not mouth_files.is_empty():

		var mouth_index: int = mouth_files[
			randi_range(0, mouth_files.size() - 1)
		]

		player.change_mouth(mouth_index)


	# -------------------------
	# CAMISA
	# -------------------------

	var shirt_files := []

	for i in range(1, 100):

		var path := "res://character/clothes/shirt/shirt_%02d_body.svg" % i

		if ResourceLoader.exists(path):
			shirt_files.append(i)


	if not shirt_files.is_empty():

		var shirt_index: int = shirt_files[
			randi_range(0, shirt_files.size() - 1)
		]

		player.change_shirt(shirt_index)


	# -------------------------
	# CALÇA
	# -------------------------

	var pants_files := []

	for i in range(1, 100):

		var path := "res://character/clothes/pants/pants_%02d_l.svg" % i

		if ResourceLoader.exists(path):
			pants_files.append(i)


	if not pants_files.is_empty():

		var pants_index: int = pants_files[
			randi_range(0, pants_files.size() - 1)
		]

		player.change_pants(pants_index)


	# -------------------------
	# SAPATO
	# -------------------------

	var shoe_files := []

	for i in range(1, 100):

		var path := "res://character/clothes/shoes/shoe_%02d_l.svg" % i

		if ResourceLoader.exists(path):
			shoe_files.append(i)


	if not shoe_files.is_empty():

		var shoe_index: int = shoe_files[
			randi_range(0, shoe_files.size() - 1)
		]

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

	get_tree().change_scene_to_file(
	"res://scenes/minigame_select.tscn"
	)

	pass


func _on_button_custom_pressed() -> void:
		get_tree().change_scene_to_file(
	"res://character/character_creator.tscn"
	)
