
extends Control


# =========================================================
# PERSONAGEM
# =========================================================

@onready var player = $MainContainer/PreviewPanel/PreviewCenter/PreviewArea/Player


# =========================================================
# INTERFACE
# =========================================================

@onready var skin_grid: GridContainer = $CustomizationPanel/CustomizationMargin/GridContainer

@onready var random_button: Button = $MainContainer/ActionBar/RandomButton

@onready var save_button: Button = $MainContainer/ActionBar/SaveButton

@onready var back_button: Button = $MainContainer/ActionBar/BackButton


# =========================================================
# READY
# =========================================================

func _ready():

	create_skin_buttons()

	random_button.pressed.connect(
		randomize_character
	)

	save_button.pressed.connect(
		_on_save_pressed
	)

	back_button.pressed.connect(
		_on_back_pressed
	)


# =========================================================
# CRIAR BOTÕES DE PELE
# =========================================================

func create_skin_buttons():

	for i in range(player.skin_colors.size()):

		var button := Button.new()

		button.custom_minimum_size = Vector2(60, 60)

		button.text = ""

		# -------------------------
		# NORMAL
		# -------------------------

		var normal := StyleBoxFlat.new()
		normal.bg_color = player.skin_colors[i]
		normal.corner_radius_top_left = 8
		normal.corner_radius_top_right = 8
		normal.corner_radius_bottom_left = 8
		normal.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override("normal", normal)


		# -------------------------
		# HOVER
		# -------------------------

		var hover := StyleBoxFlat.new()
		hover.bg_color = player.skin_colors[i].lightened(0.15)
		hover.corner_radius_top_left = 8
		hover.corner_radius_top_right = 8
		hover.corner_radius_bottom_left = 8
		hover.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override("hover", hover)


		# -------------------------
		# PRESSED
		# -------------------------

		var pressed := StyleBoxFlat.new()
		pressed.bg_color = player.skin_colors[i].darkened(0.15)
		pressed.corner_radius_top_left = 8
		pressed.corner_radius_top_right = 8
		pressed.corner_radius_bottom_left = 8
		pressed.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override("pressed", pressed)


		# -------------------------
		# FOCUS
		# -------------------------

		var focus := StyleBoxFlat.new()
		focus.bg_color = player.skin_colors[i]
		focus.border_width_left = 3
		focus.border_width_top = 3
		focus.border_width_right = 3
		focus.border_width_bottom = 3
		focus.border_color = Color.WHITE

		button.add_theme_stylebox_override("focus", focus)


		button.pressed.connect(
			change_skin.bind(i)
		)

		skin_grid.add_child(button)

# =========================================================
# ALTERAR PELE
# =========================================================

func change_skin(index: int):

	player.change_skin(index)


# =========================================================
# PERSONAGEM ALEATÓRIO
# =========================================================

func randomize_character():

	var skin_index := randi_range(
		0,
		player.skin_colors.size() - 1
	)

	player.change_skin(skin_index)


# =========================================================
# SALVAR
# =========================================================

func _on_save_pressed():

	print("Personagem salvo!")


# =========================================================
# VOLTAR
# =========================================================

func _on_back_pressed():

	visible = false
