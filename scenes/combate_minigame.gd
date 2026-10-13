extends Control

var player_health := 3
var enemy_health := 3
var max_health := 3
var combat_finished := false

var current_enemy_index := 0
var round_processing := false

# Vida máxima do jogador continua sendo 3.
var enemy_max_health := 3

# Conta as rodadas contra o adversário atual.
var rounds_against_enemy := 0

# Ações exclusivas do modo Pedra, Papel e Tesoura.
var rps_actions := ["pedra", "papel", "tesoura"]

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
	"agarre": "Agarre",
	"pedra": "Pedra",
	"papel": "Papel",
	"tesoura": "Tesoura",
}

var victories := {
	"soco": ["agarre", "esquiva"],
	"chute": ["soco", "defesa"],
	"defesa": ["soco", "agarre"],
	"esquiva": ["chute", "defesa"],
	"agarre": ["chute", "esquiva"]
}
var enemies := [
	"Água-viva",
	"Cobra",
	"Dinossauro",
	"Morcego",
	"Mufasa"
]


func _ready():
	current_enemy_index = clampi(
		GameData.combat_current_enemy_index,
		0,
		enemies.size() - 1
	)

	player_health = max_health

	# Define a vida máxima do adversário atual.
	enemy_max_health = get_enemy_max_health()
	enemy_health = enemy_max_health

	$EnemyName.text = enemies[current_enemy_index]

	# Atualiza os limites das barras antes de atualizar seus valores.
	$PlayerHealth.max_value = max_health
	$EnemyHealth.max_value = enemy_max_health

	# Configura os botões para o adversário atual.
	setup_enemy_controls()

	# Atualiza as barras e os textos.
	update_health()

	print("[Combate] Adversário:", enemies[current_enemy_index])
	print("[Combate] Vida do jogador:", player_health)
	print("[Combate] Vida do adversário:", enemy_health, "/", enemy_max_health)


func choose_action(player_action: String):
	if combat_finished or round_processing:
		return

	round_processing = true


	var enemy_action: String

	match current_enemy_index:
		0:
			# Água-viva: sempre usa Soco.
			enemy_action = "soco"

		1:
			# Cobra: força empate nas 3 primeiras rodadas.
			if rounds_against_enemy < 3:
				enemy_action = player_action
			else:
				# Depois, usa Agarre repetidamente.
				enemy_action = "agarre"

		2:
			# Dinossauro: somente Soco ou Chute.
			enemy_action = ["soco", "chute"].pick_random()

		3:
			# Morcego: escolhe entre os cinco golpes.
			enemy_action = actions.pick_random()

		4:
			# Mufasa: somente Pedra, Papel ou Tesoura.
			enemy_action = rps_actions.pick_random()

	rounds_against_enemy += 1

	var enemy_name: String = enemies[current_enemy_index]

	$EnemyAction.text = "Adversário: " + action_names[enemy_action]

	print("[Combate] Jogador:", action_names[player_action])
	print("[Combate] Adversário:", action_names[enemy_action])

	var result := check_result(player_action, enemy_action)

	if result == "vitoria":
		enemy_health -= 1
		$ResultLabel.text = "Você venceu a rodada!"
		print("[Combate] Rodada vencida.")

	elif result == "derrota":
		player_health -= 1
		$ResultLabel.text = "Você perdeu a rodada!"
		print("[Combate] Rodada perdida.")

	else:
		$ResultLabel.text = "Empate! Ninguém perdeu vida."
		print("[Combate] Empate.")

	update_health()

	print("[Combate] Vida do jogador:", player_health)
	print("[Combate] Vida do adversário:", enemy_health)


	if player_health <= 0:
		combat_finished = true
		$ResultLabel.text = "Você foi derrotado!"
		print("[Combate] Jogador derrotado.")

		await get_tree().create_timer(1.0).timeout

		get_tree().change_scene_to_file(
		"res://scenes/combate_defeat_screen.tscn"
		)
		return

	elif enemy_health <= 0:
		print("[Combate] Adversário derrotado:", enemy_name)

		$ResultLabel.text = enemy_name + " foi derrotado!"

		await get_tree().create_timer(1.0).timeout

		advance_enemy(enemy_name)

	round_processing = false
func advance_enemy(defeated_enemy: String):

	if current_enemy_index >= enemies.size() - 1:
		combat_finished = true
		$ResultLabel.text = "Parabéns! Você derrotou todos os adversários!"
		print("[Combate] TODOS OS ADVERSÁRIOS DERROTADOS!")

		await get_tree().create_timer(1.0).timeout

		get_tree().change_scene_to_file(
		"res://scenes/combate_victory_screen.tscn"
		)
		return

	current_enemy_index += 1
	GameData.combat_current_enemy_index = current_enemy_index

	# Recupera as vidas do jogador ao avançar.
	player_health = max_health

	# Define a vida do novo adversário.
	enemy_max_health = get_enemy_max_health()
	enemy_health = enemy_max_health

	# Reinicia a contagem de rodadas.
	rounds_against_enemy = 0

	var next_enemy: String = enemies[current_enemy_index]
	$EnemyName.text = next_enemy
	$EnemyAction.text = "Ação do adversário: ?"

	setup_enemy_controls()
	update_health()

	print("[Combate] Próximo adversário:", next_enemy)
	print("[Combate] Vida do jogador restaurada:", player_health)
	print("[Combate] Vida do adversário:", enemy_health)


func update_health():
	$PlayerHealth.max_value = max_health
	$PlayerHealth.value = player_health

	$EnemyHealth.max_value = enemy_max_health
	$EnemyHealth.value = enemy_health

	$PlayerHealthLabel.text = "Sua vida: %d/%d" % [
		player_health,
		max_health
	]

	$EnemyHealthLabel.text = "Vida do adversário: %d/%d" % [
		enemy_health,
		enemy_max_health
	]

func check_result(player_action: String, enemy_action: String) -> String:
	if player_action == enemy_action:
		return "empate"

	# Mufasa usa Pedra, Papel e Tesoura.
	if current_enemy_index == 4:
		if (
			(player_action == "pedra" and enemy_action == "tesoura")
			or (player_action == "papel" and enemy_action == "pedra")
			or (player_action == "tesoura" and enemy_action == "papel")
		):
			return "vitoria"

		return "derrota"

	# Regras normais dos cinco golpes.
	if victories[player_action].has(enemy_action):
		if current_enemy_index == 3:
			# Morcego inverte vitória e derrota.
			return "derrota"

		return "vitoria"

	if current_enemy_index == 3:
		return "vitoria"

	return "derrota"




func setup_enemy_controls():
	if current_enemy_index == 4:
		$Actions/SocoButton.text = "Pedra"
		$Actions/ChuteButton.text = "Papel"
		$Actions/DefesaButton.text = "Tesoura"

		$Actions/EsquivaButton.hide()
		$Actions/AgarreButton.hide()
	else:
		$Actions/SocoButton.text = "Soco"
		$Actions/ChuteButton.text = "Chute"
		$Actions/DefesaButton.text = "Defesa"
		$Actions/EsquivaButton.text = "Esquiva"
		$Actions/AgarreButton.text = "Agarre"

		$Actions/EsquivaButton.show()
		$Actions/AgarreButton.show()


func get_enemy_max_health() -> int:
	if current_enemy_index == 4:
		return 5 # Mufasa
	return 3 # Adversários comuns

func show_result(result: String, player_action: String, enemy_action: String):
	if result == "vitoria":
		$ResultLabel.text = "Você venceu!"

	elif result == "derrota":
		$ResultLabel.text = "Você perdeu!"

	else:
		$ResultLabel.text = "Empate!"

	print("[Combate] Resultado:", result)



func _on_soco_button_pressed():
	if current_enemy_index == 4:
		choose_action("pedra")
	else:
		choose_action("soco")


func _on_chute_button_pressed():
	if current_enemy_index == 4:
		choose_action("papel")
	else:
		choose_action("chute")


func _on_defesa_button_pressed():
	if current_enemy_index == 4:
		choose_action("tesoura")
	else:
		choose_action("defesa")



func _on_esquiva_button_pressed():
	choose_action("esquiva")


func _on_agarre_button_pressed():
	choose_action("agarre")

func _on_back_button_pressed():
	# Sair encerra a partida atual.
	GameData.combat_current_enemy_index = 0

	print("[Combate] Jogador saiu do combate.")
	print("[Combate] Progresso reiniciado para a próxima partida.")

	get_tree().change_scene_to_file(
	"res://menu/main_menu.tscn"
	)
