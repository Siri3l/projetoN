
extends Control


# =========================================================
# CONTROLES DA INTERFACE
# =========================================================

@onready var master_slider: HSlider = $HBoxContainer/Master
@onready var music_slider: HSlider = $HBoxContainer2/Music
@onready var sfx_slider: HSlider = $HBoxContainer3/SFX
@onready var back_button: Button = $Back


# =========================================================
# INICIALIZAÇÃO
# =========================================================

func _ready() -> void:
	UISounds.connect_sliders(self)
	UISounds.connect_buttons(self)
	_configure_sliders()
	_connect_signals()
	_load_audio_settings()


func _configure_sliders() -> void:
	for slider in [master_slider, music_slider, sfx_slider]:
		slider.min_value = 0
		slider.max_value = 100
		slider.step = 1


func _connect_signals() -> void:
	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)

	back_button.pressed.connect(_on_back_pressed)


# =========================================================
# CARREGAR VOLUMES ATUAIS
# =========================================================

func _load_audio_settings() -> void:
	master_slider.set_value_no_signal(
		_get_bus_volume("Master")
	)

	music_slider.set_value_no_signal(
		_get_bus_volume("Music")
	)

	sfx_slider.set_value_no_signal(
		_get_bus_volume("SFX")
	)


func _get_bus_volume(bus_name: String) -> float:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Barramento não encontrado: " + bus_name)
		return 100.0

	if AudioServer.is_bus_mute(bus_index):
		return 0.0

	var db := AudioServer.get_bus_volume_db(bus_index)

	if db <= -40.0:
		return 0.0

	return db_to_linear(db) * 100.0


# =========================================================
# APLICAR VOLUMES
# =========================================================

func _set_bus_volume(bus_name: String, value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Barramento não encontrado: " + bus_name)
		return

	AudioServer.set_bus_mute(bus_index, value <= 0.0)

	if value > 0.0:
		AudioServer.set_bus_volume_db(
			bus_index,
			linear_to_db(value / 100.0)
		)


func _on_master_changed(value: float) -> void:
	_set_bus_volume("Master", value)


func _on_music_changed(value: float) -> void:
	_set_bus_volume("Music", value)


func _on_sfx_changed(value: float) -> void:
	_set_bus_volume("SFX", value)


# =========================================================
# VOLTAR
# =========================================================

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://menu/settings_menu.tscn"
	)
