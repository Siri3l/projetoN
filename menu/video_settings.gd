
extends Control


# =========================================================
# NÓS DA INTERFACE
# =========================================================

@onready var resolution_option: OptionButton = $HBoxContainer/Resolution
@onready var fullscreen_check: CheckBox = $HBoxContainer2/FullScreen
@onready var borderless_check: CheckBox = $HBoxContainer3/Border
@onready var vsync_check: CheckBox = $HBoxContainer4/VSync
@onready var back_button: Button = $Back


# =========================================================
# RESOLUÇÕES DISPONÍVEIS
# =========================================================

var resolutions: Array[Vector2i] = [
	Vector2i(1024, 576),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080)
]


# =========================================================
# INICIALIZAÇÃO
# =========================================================

func _ready() -> void:
	UISounds.connect_buttons(self)
	_populate_resolutions()
	_connect_signals()
	_load_current_settings()


func _populate_resolutions() -> void:
	resolution_option.clear()

	for resolution in resolutions:
		resolution_option.add_item(
			"%d x %d" % [resolution.x, resolution.y]
		)


func _connect_signals() -> void:
	resolution_option.item_selected.connect(
		_on_resolution_selected
	)

	fullscreen_check.toggled.connect(
		_on_fullscreen_toggled
	)

	borderless_check.toggled.connect(
		_on_borderless_toggled
	)

	vsync_check.toggled.connect(
		_on_vsync_toggled
	)

	back_button.pressed.connect(
		_on_back_pressed
	)


# =========================================================
# CARREGAR CONFIGURAÇÕES ATUAIS
# =========================================================

func _load_current_settings() -> void:
	var mode := DisplayServer.window_get_mode()

	fullscreen_check.set_pressed_no_signal(
		mode == DisplayServer.WINDOW_MODE_FULLSCREEN
		or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)

	borderless_check.set_pressed_no_signal(
		DisplayServer.window_get_flag(
			DisplayServer.WINDOW_FLAG_BORDERLESS
		)
	)

	var vsync_mode := DisplayServer.window_get_vsync_mode()

	vsync_check.set_pressed_no_signal(
		vsync_mode == DisplayServer.VSYNC_ENABLED
	)

	var current_size := DisplayServer.window_get_size()
	var selected_index := resolutions.find(current_size)
	if selected_index == -1:
		resolutions.append(current_size)
		resolution_option.add_item("%d x %d" % [current_size.x, current_size.y])
		selected_index = resolutions.size() - 1

	for i in range(resolutions.size()):
		if resolutions[i] == current_size:
			selected_index = i
			break

	resolution_option.select(selected_index)
	resolution_option.disabled = fullscreen_check.button_pressed


# =========================================================
# RESOLUÇÃO
# =========================================================

func _on_resolution_selected(index: int) -> void:
	if index < 0 or index >= resolutions.size():
		return

	# A resolução selecionada altera o tamanho da janela
	# somente quando o jogo está no modo janela.
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_size(resolutions[index])
		_center_window()


func _center_window() -> void:
	var screen := DisplayServer.window_get_current_screen()
	var screen_position := DisplayServer.screen_get_position(screen)
	var screen_size := DisplayServer.screen_get_size(screen)
	var window_size := DisplayServer.window_get_size()

	var centered_position := screen_position + Vector2i(
		(screen_size.x - window_size.x) / 2,
		(screen_size.y - window_size.y) / 2
	)

	DisplayServer.window_set_position(centered_position)


# =========================================================
# TELA CHEIA
# =========================================================

func _on_fullscreen_toggled(enabled: bool) -> void:
	resolution_option.disabled = enabled
	if enabled:
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN
		)
	else:
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_WINDOWED
		)

		await get_tree().process_frame

		var index := resolution_option.selected
		if index >= 0 and index < resolutions.size():
			DisplayServer.window_set_size(resolutions[index])
			_center_window()


# =========================================================
# JANELA SEM BORDAS
# =========================================================

func _on_borderless_toggled(enabled: bool) -> void:
	DisplayServer.window_set_flag(
		DisplayServer.WINDOW_FLAG_BORDERLESS,
		enabled
	)


# =========================================================
# SINCRONIZAÇÃO VERTICAL
# =========================================================

func _on_vsync_toggled(enabled: bool) -> void:
	if enabled:
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED
		)
	else:
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_DISABLED
		)


# =========================================================
# VOLTAR
# =========================================================

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://menu/settings_menu.tscn"
	)
