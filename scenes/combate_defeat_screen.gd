
extends Control

func _ready():
	var ending := preload("res://scenes/combat/ending_presentation.gd").new()
	ending.name = "EndingPresentation"
	add_child(ending)
	move_child(ending, 0)
	ending.build(self, false)
	UISounds.connect_buttons(self)
	print("[Combate] Tela de derrota exibida.")
	preload("res://scenes/arcade_board.gd").offer_result(self)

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
