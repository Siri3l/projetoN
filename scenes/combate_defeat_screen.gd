
extends Control

func _ready():
	print("[Combate] Tela de derrota exibida.")

func _on_retry_button_pressed():
	print("[Combate] Reiniciando o combate.")
	get_tree().change_scene_to_file(
        "res://scenes/combate_minigame.tscn"
	)

func _on_menu_button_pressed():
	print("[Combate] Retornando ao menu principal.")
	get_tree().change_scene_to_file(
        "res://menu/main_menu.tscn"
	)
