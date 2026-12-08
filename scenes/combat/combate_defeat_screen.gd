
extends Control

func _ready():
	var ending := preload("res://scenes/combat/ending_presentation.gd").new()
	ending.name = "EndingPresentation"
	add_child(ending)
	move_child(ending, 0)
	ending.build(self, false)
	UISounds.connect_buttons(self)
	print("[Combate] Tela de derrota exibida.")

func _on_retry_button_pressed():
	print("[Combate] Reiniciando o combate.")
	get_tree().change_scene_to_file(
        "res://scenes/combat/combate_minigame.tscn"
	)

func _on_menu_button_pressed():
	GameData.offer_combat_score()
	print("[Combate] Retornando ao menu principal.")
	get_tree().change_scene_to_file(
        "res://scenes/menu/main_menu.tscn"
	)
