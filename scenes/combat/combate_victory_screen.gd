
extends Control

func _ready():
	var ending := preload("res://scenes/combat/combat_awards.gd").new()
	ending.name = "CombatAwards"
	add_child(ending)
	move_child(ending, 0)
	ending.build(self)
	UISounds.connect_buttons(self)
	print("[Combate] Tela de vitória exibida!")
	print("[Combate] Todos os adversários foram derrotados.")

func _on_menu_button_pressed():
	GameData.offer_combat_score()
	print("[Combate] Retornando ao menu principal.")
	get_tree().change_scene_to_file(
        "res://scenes/menu/main_menu.tscn"
	)
