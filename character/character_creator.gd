
extends Control


# =========================================================
# PERSONAGEM
# =========================================================

@onready var player = $MainContainer/PreviewPanel/PreviewCenter/PreviewArea/Player


# =========================================================
# INTERFACE
# =========================================================

@onready var skin_grid: GridContainer = $CustomizationPanel/CustomizationMargin/SkinGrid/SkinSection/SkinGrid

@onready var random_button: Button = $MainContainer/ActionBar/RandomButton

@onready var save_button: Button = $MainContainer/ActionBar/SaveButton

@onready var back_button: Button = $MainContainer/ActionBar/BackButton
@onready var hair_previous: Button = $CustomizationPanel/CustomizationMargin/SkinGrid/HairSection/HairSelector/HairPrevious
@onready var hair_index_label: Label = $CustomizationPanel/CustomizationMargin/SkinGrid/HairSection/HairSelector/HairIndex
@onready var hair_next: Button = $CustomizationPanel/CustomizationMargin/SkinGrid/HairSection/HairSelector/HairNext
@onready var hair_color_grid: GridContainer = $CustomizationPanel/CustomizationMargin/SkinGrid/HairSection/HairColorGrid

var hair_index := 1
var hair_colors := [
	Color("#171717"), # preto
	Color("#3b2418"), # castanho escuro
	Color("#6b3f22"), # castanho
	Color("#9a6338"), # castanho claro
	Color("#d6a85f"), # loiro
	Color("#f2d58a"), # loiro claro
	Color("#b94732"), # ruivo
	Color("#7a261b"), # vermelho escuro
	Color("#4b73c2"), # azul
	Color("#7052b8"), # roxo
	Color("#c95caa"), # rosa
	Color("#6aa85c"), # verde
	Color("#e8e8e8"), # branco
	Color("#a9b0bd")  # prata
]

# =========================================================
# READY
# =========================================================

func _ready():

	create_skin_buttons()

	create_hair_color_buttons()

	random_button.pressed.connect(
		randomize_character
	)

	save_button.pressed.connect(
		_on_save_pressed
	)

	back_button.pressed.connect(
		_on_back_pressed
	)

	hair_previous.pressed.connect(
		previous_hair
	)

	hair_next.pressed.connect(
		next_hair
	)

	update_hair_interface()
func get_available_hair_styles() -> Array[int]:

	var available: Array[int] = []

	for i in range(1, 100):

		var path := "res://character/hair/hair_%02d.svg" % i

		if ResourceLoader.exists(path):
			available.append(i)

	return available
func change_hair(index: int):

	var available := get_available_hair_styles()

	if available.is_empty():
		return

	if index not in available:
		return

	hair_index = index

	player.change_hair(index)

	update_hair_interface()
func next_hair():

	var available := get_available_hair_styles()

	if available.is_empty():
		return

	var current_position := available.find(hair_index)

	current_position += 1

	if current_position >= available.size():
		current_position = 0

	hair_index = available[current_position]

	player.change_hair(hair_index)

	update_hair_interface()
func previous_hair():

	var available := get_available_hair_styles()

	if available.is_empty():
		return

	var current_position := available.find(hair_index)

	current_position -= 1

	if current_position < 0:
		current_position = available.size() - 1

	hair_index = available[current_position]

	player.change_hair(hair_index)

	update_hair_interface()
func update_hair_interface():

	var available := get_available_hair_styles()

	if available.is_empty():

		hair_index_label.text = "0 / 0"

		hair_previous.disabled = true
		hair_next.disabled = true

		return

	var position := available.find(hair_index)

	if position == -1:
		position = 0
		hair_index = available[0]
		player.change_hair(hair_index)

	hair_index_label.text = "%d / %d" % [
		position + 1,
		available.size()
	]
func create_hair_color_buttons():

	for i in range(hair_colors.size()):

		var button := Button.new()

		button.custom_minimum_size = Vector2(60, 60)

		var normal := StyleBoxFlat.new()

		normal.bg_color = hair_colors[i]

		normal.corner_radius_top_left = 8
		normal.corner_radius_top_right = 8
		normal.corner_radius_bottom_left = 8
		normal.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override(
			"normal",
			normal
		)


		var hover := StyleBoxFlat.new()

		hover.bg_color = hair_colors[i].lightened(0.15)

		hover.corner_radius_top_left = 8
		hover.corner_radius_top_right = 8
		hover.corner_radius_bottom_left = 8
		hover.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override(
			"hover",
			hover
		)


		var pressed := StyleBoxFlat.new()

		pressed.bg_color = hair_colors[i].darkened(0.15)

		pressed.corner_radius_top_left = 8
		pressed.corner_radius_top_right = 8
		pressed.corner_radius_bottom_left = 8
		pressed.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override(
			"pressed",
			pressed
		)


		button.pressed.connect(
			change_hair_color.bind(i)
		)

		hair_color_grid.add_child(button)
func change_hair_color(index: int):

	if index < 0 or index >= hair_colors.size():
		return

	player.set_hair_color(
		hair_colors[index]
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
