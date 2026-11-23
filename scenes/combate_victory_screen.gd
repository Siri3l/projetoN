
extends Control

func _ready():
	var ending := preload("res://scenes/combat/combat_awards.gd").new()
	ending.name = "CombatAwards"
	add_child(ending)
	move_child(ending, 0)
	ending.award_finished.connect(func(): preload("res://scenes/arcade_board.gd").offer_result(self))
	ending.build(self)
	UISounds.connect_buttons(self)
	print("[Combate] Tela de vitória exibida!")
	print("[Combate] Todos os adversários foram derrotados.")

func _on_menu_button_pressed():
	print("[Combate] Retornando ao menu principal.")
	get_tree().change_scene_to_file(
        "res://scenes/menu/main_menu.tscn"
	)
