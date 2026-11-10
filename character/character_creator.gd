extends Control

@onready var player = $MainContainer/PreviewPanel/PreviewCenter/PreviewArea/Player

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
	Color("#171717"),
	Color("#3b2418"),
	Color("#6b3f22"),
	Color("#9a6338"),
	Color("#d6a85f"),
	Color("#f2d58a"),
	Color("#b94732"),
	Color("#7a261b"),
	Color("#4b73c2"),
	Color("#7052b8"),
	Color("#c95caa"),
	Color("#6aa85c"),
	Color("#e8e8e8"),
	Color("#a9b0bd")
]

func _ready():
	UISounds.connect_buttons(self)
	print("[CharacterCreator] Iniciando...")

	CharacterData.apply_to_player(player)
	hair_index = player.hair_index
	print("[CharacterCreator] Personagem salvo aplicado.")

	create_skin_buttons()
	print("[CharacterCreator] Botões de pele criados.")

	create_hair_color_buttons()
	print("[CharacterCreator] Botões de cabelo criados.")

	random_button.pressed.connect(randomize_character)
	save_button.pressed.connect(_on_save_pressed)
	back_button.pressed.connect(_on_back_pressed)
	hair_previous.pressed.connect(previous_hair)
	hair_next.pressed.connect(next_hair)

	update_hair_interface()
	UISounds.connect_buttons(self)

	print("[CharacterCreator] Interface pronta.")
	print("[CharacterCreator] Pele:", player.skin_index)
	print("[CharacterCreator] Cabelo:", player.hair_index)
	print("[CharacterCreator] Cor do cabelo:", player.hair_color_index)
	print("[CharacterCreator] Olhos:", player.eyes_index)
	print("[CharacterCreator] Boca:", player.mouth_index)
	print("[CharacterCreator] Camisa:", player.shirt_index)
	print("[CharacterCreator] Calça:", player.pants_index)
	print("[CharacterCreator] Sapato:", player.shoe_index)
	# Preserve the original controls and node paths while presenting a simpler UI.
	$MainContainer.hide()
	$CustomizationPanel.hide()
	var kids_ui := preload("res://character/kids_customization.gd").new()
	kids_ui.name = "KidsCustomization"
	kids_ui.z_index = 20
	add_child(kids_ui)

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
		print("[CharacterCreator] Nenhum cabelo encontrado.")
		return

	if index not in available:
		print("[CharacterCreator] Cabelo inexistente:", index)
		return

	hair_index = index
	player.change_hair(index)

	print("[CharacterCreator] Cabelo alterado para:", index)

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

	print("[CharacterCreator] Próximo cabelo:", hair_index)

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

	print("[CharacterCreator] Cabelo anterior:", hair_index)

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

		button.add_theme_stylebox_override("normal", normal)

		var hover := StyleBoxFlat.new()
		hover.bg_color = hair_colors[i].lightened(0.15)
		hover.corner_radius_top_left = 8
		hover.corner_radius_top_right = 8
		hover.corner_radius_bottom_left = 8
		hover.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override("hover", hover)

		var pressed := StyleBoxFlat.new()
		pressed.bg_color = hair_colors[i].darkened(0.15)
		pressed.corner_radius_top_left = 8
		pressed.corner_radius_top_right = 8
		pressed.corner_radius_bottom_left = 8
		pressed.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override("pressed", pressed)

		button.pressed.connect(change_hair_color.bind(i))

		hair_color_grid.add_child(button)

func change_hair_color(index: int):
	if index < 0 or index >= hair_colors.size():
		return

	player.set_hair_color(index)

	print("[CharacterCreator] Cor do cabelo alterada para:", index)

func create_skin_buttons():
	for i in range(player.skin_colors.size()):
		var button := Button.new()

		button.custom_minimum_size = Vector2(60, 60)
		button.text = ""

		var normal := StyleBoxFlat.new()
		normal.bg_color = player.skin_colors[i]
		normal.corner_radius_top_left = 8
		normal.corner_radius_top_right = 8
		normal.corner_radius_bottom_left = 8
		normal.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override("normal", normal)

		var hover := StyleBoxFlat.new()
		hover.bg_color = player.skin_colors[i].lightened(0.15)
		hover.corner_radius_top_left = 8
		hover.corner_radius_top_right = 8
		hover.corner_radius_bottom_left = 8
		hover.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override("hover", hover)

		var pressed := StyleBoxFlat.new()
		pressed.bg_color = player.skin_colors[i].darkened(0.15)
		pressed.corner_radius_top_left = 8
		pressed.corner_radius_top_right = 8
		pressed.corner_radius_bottom_left = 8
		pressed.corner_radius_bottom_right = 8

		button.add_theme_stylebox_override("pressed", pressed)

		var focus := StyleBoxFlat.new()
		focus.bg_color = player.skin_colors[i]
		focus.border_width_left = 3
		focus.border_width_top = 3
		focus.border_width_right = 3
		focus.border_width_bottom = 3
		focus.border_color = Color.WHITE

		button.add_theme_stylebox_override("focus", focus)

		button.pressed.connect(change_skin.bind(i))

		skin_grid.add_child(button)

func change_skin(index: int):
	player.change_skin(index)

	print("[CharacterCreator] Pele alterada para:", index)

func randomize_character():
	var skin_index := randi_range(
		0,
		player.skin_colors.size() - 1
	)

	player.change_skin(skin_index)

	var available := get_available_hair_styles()
	if not available.is_empty():
		change_hair(available.pick_random())
	change_hair_color(randi_range(0, hair_colors.size() - 1))
	print("[CharacterCreator] Pele aleatória:", skin_index)

func _on_save_pressed():
	CharacterData.save_character(player)

	print("[CharacterCreator] Personagem salvo!")
	print("[CharacterCreator] Pele:", CharacterData.skin_index)
	print("[CharacterCreator] Cabelo:", CharacterData.hair_index)
	print("[CharacterCreator] Cor do cabelo:", CharacterData.hair_color_index)
	print("[CharacterCreator] Olhos:", CharacterData.eyes_index)
	print("[CharacterCreator] Boca:", CharacterData.mouth_index)
	print("[CharacterCreator] Camisa:", CharacterData.shirt_index)
	print("[CharacterCreator] Calça:", CharacterData.pants_index)
	print("[CharacterCreator] Sapato:", CharacterData.shoe_index)

func _on_back_pressed():
	print("[CharacterCreator] Voltando para o menu.")
	get_tree().change_scene_to_file("res://menu/main_menu.tscn")
