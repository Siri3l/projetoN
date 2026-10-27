
extends Control

@onready var portuguese_button: Button = $Portuguese
@onready var english_button: Button = $English
@onready var spanish_button: Button = $"Español"
@onready var french_button: Button = $"Français"
@onready var back_button: Button = $Back

var languages: Dictionary[String, String] = {
	"Portuguese": "pt_BR",
	"English": "en",
	"Español": "es",
	"Français": "fr"
}


func _ready() -> void:
	UISounds.connect_buttons(self)
	portuguese_button.tooltip_text = "KEY_PORTUGUESE"
	english_button.tooltip_text = "KEY_ENGLISH"
	spanish_button.tooltip_text = "KEY_ESPANOL"
	french_button.tooltip_text = "KEY_FRANCE"

	portuguese_button.pressed.connect(
		_on_language_selected.bind("Portuguese")
	)
	english_button.pressed.connect(
		_on_language_selected.bind("English")
	)
	spanish_button.pressed.connect(
		_on_language_selected.bind("Español")
	)
	french_button.pressed.connect(
		_on_language_selected.bind("Français")
	)

	back_button.pressed.connect(_on_back_pressed)


func _on_language_selected(lang_name: String) -> void:
	var locale: String = languages[lang_name]
	TranslationServer.set_locale(locale)
	var config := ConfigFile.new()
	config.set_value("interface", "locale", locale)
	config.save("user://language.cfg")

	print("Idioma selecionado: ", lang_name, " (", locale, ")")


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://menu/settings_menu.tscn"
	)
