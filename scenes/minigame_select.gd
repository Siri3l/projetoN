extends Control


func _ready():
	UISounds.connect_buttons(self)
	BackgroundMusic.stop_music()
	print("[Minigames] Tela de seleção carregada.")


func _on_ginastica_button_pressed():
	print("[Minigames] Ginástica selecionada.")
	get_tree().change_scene_to_file("res://scenes/ginastica/GinasticaMinigame.tscn")


func _on_combate_button_pressed():
	# Uma nova partida começa sempre pelo primeiro adversário.
	GameData.combat_current_enemy_index = 0
	BackgroundMusic.stop_music()
	print("[Combate] Nova partida iniciada.")
	get_tree().change_scene_to_file(
        "res://scenes/combate_minigame.tscn"
	)


func _on_back_button_pressed():
	print("[Minigames] Voltando ao menu.")
	get_tree().change_scene_to_file("res://menu/main_menu.tscn")
