extends Control


func _ready():
	print("[Minigames] Tela de seleção carregada.")


func _on_ginastica_button_pressed():
	print("[Minigames] Ginástica selecionada.")
	get_tree().change_scene_to_file("res://scenes/balatro/GinasticaMinigame.tscn")


func _on_combate_button_pressed():
	print("[Minigames] Combate selecionado.")
	get_tree().change_scene_to_file("res://scenes/combate_minigame.tscn")


func _on_back_button_pressed():
	print("[Minigames] Voltando ao menu.")
	get_tree().change_scene_to_file("res://menu/main_menu.tscn")
