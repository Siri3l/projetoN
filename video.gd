extends VBoxContainer

@export var resolution_option: OptionButton
@export var fullscreen_check: CheckBox
@export var borderless_check: CheckBox
@export var vsync_check: CheckBox


var resolutions := [
	Vector2i(1024, 576),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080)
]


func _ready():
	# Preenche resoluções
	for res in resolutions:
		resolution_option.add_item("%dx%d" % [res.x, res.y])

	# Conecta os sinais
	resolution_option.item_selected.connect(_on_resolution_selected)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	borderless_check.toggled.connect(_on_borderless_toggled)
	vsync_check.toggled.connect(_on_vsync_toggled)

	# Carrega configurações atuais
	load_current_settings()


func load_current_settings():
	var mode := DisplayServer.window_get_mode()

	# Fullscreen
	fullscreen_check.set_pressed_no_signal(
		mode == DisplayServer.WINDOW_MODE_FULLSCREEN
	)

	# Borderless
	borderless_check.set_pressed_no_signal(
		DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS)
	)

	# VSync
	vsync_check.set_pressed_no_signal(
		DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_ENABLED
	)

	# Resolução
	var window_size := DisplayServer.window_get_size()

	for i in range(resolution_option.item_count):
		var text := resolution_option.get_item_text(i)
		var parts := text.split("x")

		if parts.size() == 2:
			var res := Vector2i(
				int(parts[0]),
				int(parts[1])
			)

			if res == window_size:
				resolution_option.select(i)
				return

	# Se não encontrar, seleciona a primeira
	resolution_option.select(0)


func _on_resolution_selected(index: int):
	var text := resolution_option.get_item_text(index)
	var parts := text.split("x")

	if parts.size() != 2:
		return

	var resolution := Vector2i(
		int(parts[0]),
		int(parts[1])
	)

	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_size(resolution)
		print("[Vídeo] Resolução da janela: ", text)
	else:
		print("[Vídeo] A resolução selecionada será aplicada ao sair da tela cheia.")


func _on_fullscreen_toggled(enabled: bool):
	if enabled:
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN
		)
		print("[Vídeo] Tela cheia ativada.")
	else:
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_WINDOWED
		)

		await get_tree().process_frame

		var index := resolution_option.selected
		if index >= 0:
			_on_resolution_selected(index)

		print("[Vídeo] Modo janela ativado.")


func _on_borderless_toggled(enabled: bool):
	DisplayServer.window_set_flag(
		DisplayServer.WINDOW_FLAG_BORDERLESS,
		enabled
	)


func _on_vsync_toggled(enabled: bool):
	if enabled:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
