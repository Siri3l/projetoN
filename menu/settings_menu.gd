
extends Control


# =========================================================
# BOTÕES
# =========================================================

@onready var video_button: Button = $CenterContainer/Settings/Control/Video
@onready var audio_button: Button = $CenterContainer/Settings/Control2/Audio
@onready var controls_button: Button = $CenterContainer/Settings/Control3/Controls
@onready var language_button: Button = $CenterContainer/Settings/Control4/Language
@onready var back_button: Button = $CenterContainer/Settings/Control5/Back


# =========================================================
# INICIALIZAÇÃO
# =========================================================

func _ready() -> void:
	UISounds.connect_buttons(self)
	video_button.pressed.connect(_on_video_pressed)
	audio_button.pressed.connect(_on_audio_pressed)
	controls_button.pressed.connect(_on_controls_pressed)
	language_button.pressed.connect(_on_language_pressed)
	back_button.pressed.connect(_on_back_pressed)


# =========================================================
# ABRIR SUBMENUS
# =========================================================

func _on_video_pressed() -> void:
	_open_settings_scene("res://menu/video_settings.tscn")


func _on_audio_pressed() -> void:
	_open_settings_scene("res://menu/audio_settings.tscn")


func _on_controls_pressed() -> void:
	_open_settings_scene("res://menu/controls_settings.tscn")


func _on_language_pressed() -> void:
	_open_settings_scene("res://menu/language_settings.tscn")


# =========================================================
# NAVEGAÇÃO
# =========================================================

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://menu/main_menu.tscn"
	)


func _open_settings_scene(path: String) -> void:
	if ResourceLoader.exists(path):
		get_tree().change_scene_to_file(path)
	else:
		push_warning("Cena não encontrada: " + path)
