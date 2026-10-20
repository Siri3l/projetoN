extends VBoxContainer

@export var language_option: OptionButton

var languages: Dictionary[String, String] = {
	"English": "en",
	"Spanish": "es",
	"Français": "fr",
	"Português": "pt_BR"
}

func _ready():
	UISounds.connect_buttons(self)
	for lang_name in languages.keys():
		language_option.add_item(lang_name)

	var current_locale: String = TranslationServer.get_locale()

	for i in range(language_option.item_count):
		var lang_name: String = language_option.get_item_text(i)

		if current_locale.begins_with(languages[lang_name]):
			language_option.select(i)
			break

	language_option.item_selected.connect(_on_language_selected)


func _on_language_selected(index: int):
	var lang_name: String = language_option.get_item_text(index)
	var locale: String = languages[lang_name]

	TranslationServer.set_locale(locale)

	print("Locale set to: ", locale)
