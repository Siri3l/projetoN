extends Control


var actions := [
	"soco",
	"chute",
	"defesa",
	"esquiva",
	"agarre"
]

var action_names := {
	"soco": "Soco",
	"chute": "Chute",
	"defesa": "Defesa",
	"esquiva": "Esquiva",
	"agarre": "Agarre"
}

var victories := {
	"soco": ["agarre", "esquiva"],
	"chute": ["soco", "defesa"],
	"defesa": ["soco", "agarre"],
	"esquiva": ["chute", "defesa"],
	"agarre": ["chute", "esquiva"]
}


func _ready():
	print("[Combate] Minigame iniciado.")
	print("[Combate] Adversário: Água-viva")


func choose_action(player_action: String):
	var enemy_action: String = actions.pick_random()

	$EnemyAction.text = "Ação do adversário: " + action_names[enemy_action]

	print("[Combate] Jogador:", action_names[player_action])
	print("[Combate] Adversário:", action_names[enemy_action])

	var result := check_result(player_action, enemy_action)

	show_result(result, player_action, enemy_action)


func check_result(player_action: String, enemy_action: String) -> String:
	if player_action == enemy_action:
		return "empate"

	if victories[player_action].has(enemy_action):
		return "vitoria"

	return "derrota"


func show_result(result: String, player_action: String, enemy_action: String):
	if result == "vitoria":
		$ResultLabel.text = "Você venceu!"

	elif result == "derrota":
		$ResultLabel.text = "Você perdeu!"

	else:
		$ResultLabel.text = "Empate!"

	print("[Combate] Resultado:", result)


func _on_soco_button_pressed():
	choose_action("soco")


func _on_chute_button_pressed():
	choose_action("chute")


func _on_defesa_button_pressed():
	choose_action("defesa")


func _on_esquiva_button_pressed():
	choose_action("esquiva")


func _on_agarre_button_pressed():
	choose_action("agarre")
