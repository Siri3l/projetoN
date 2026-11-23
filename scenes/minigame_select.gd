extends Control


func _ready():
	var back := find_child("BackButton") as Button
	if back:
		preload("res://scenes/menu/menu_look.gd").icon_button(back, preload("res://assets/ui/mode_home.svg"), "KEY_BACK_TO_MENU", Vector2(172, 92))
	UISounds.connect_buttons(self)
	BackgroundMusic.stop_music()
	print("[Minigames] Tela de seleção carregada.")


func _on_ginastica_button_pressed():
	print("[Minigames] Ginástica selecionada.")
	get_tree().change_scene_to_file("res://scenes/ginastica/mode_select.tscn")


func _on_combate_button_pressed():
	# Uma nova partida começa sempre pelo primeiro adversário.
	GameData.combat_current_enemy_index = 0
	BackgroundMusic.stop_music()
	print("[Combate] Nova partida iniciada.")
	get_tree().change_scene_to_file(
        "res://scenes/combat/style_select.tscn"
	)


func _on_back_button_pressed():
	print("[Minigames] Voltando ao menu.")
	get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")
