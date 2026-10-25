extends Control


func _ready():
	UISounds.connect_buttons(self)
	print("[Vitória] Tela de vitória carregada.")


func _on_endless_button_pressed():
	print("[Vitória] Iniciando Endless Run.")

	GameData.endless_mode = true

	get_tree().change_scene_to_file("res://scenes/ginastica/GinasticaMinigame.tscn")


func _on_menu_button_pressed():
	print("[Vitória] Voltando ao menu.")
	get_tree().change_scene_to_file("res://menu/main_menu.tscn")
