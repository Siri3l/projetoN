
extends Control

func _ready():
	print("[Combate] Tela de vitória exibida!")
	print("[Combate] Todos os adversários foram derrotados.")

func _on_menu_button_pressed():
	print("[Combate] Retornando ao menu principal.")
	get_tree().change_scene_to_file(
        "res://menu/main_menu.tscn"
	)
