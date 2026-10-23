
extends Control

var player_health := 3
var enemy_health := 3
var max_health := 3
var enemy_max_health := 3

var combat_finished := false
var round_processing := false

var current_enemy_index := 0
var rounds_against_enemy := 0

var rps_actions := ["pedra", "papel", "tesoura"]

var actions := [
	"soco",
	"chute",
	"defesa",
	"esquiva",
	"agarre"
]

var action_names := {
	"soco": "COMBAT_SOCO",
	"chute": "COMBAT_CHUTE",
	"defesa": "COMBAT_DEFESA",
	"esquiva": "COMBAT_ESQUIVA",
	"agarre": "COMBAT_AGARRE",
	"pedra": "COMBAT_BUTTON_ROCK",
	"papel": "COMBAT_BUTTON_PAPER",
	"tesoura": "COMBAT_BUTTON_SCISSORS"
}

var victories := {
	"soco": ["agarre", "esquiva"],
	"chute": ["soco", "defesa"],
	"defesa": ["soco", "agarre"],
	"esquiva": ["chute", "defesa"],
	"agarre": ["chute", "esquiva"]
}

var enemy_name_keys := [
	"COMBAT_ENEMY_JELLYFISH",
	"COMBAT_ENEMY_SNAKE",
	"COMBAT_ENEMY_DINOSAUR",
	"COMBAT_ENEMY_BAT",
	"COMBAT_ENEMY_MUFASA"
]


func _ready():
	UISounds.connect_buttons(self)
	
	current_enemy_index = clampi(
		GameData.combat_current_enemy_index,
		0,
		enemy_name_keys.size() - 1
	)
	update_enemy_visual()
	
	player_health = max_health
	enemy_max_health = get_enemy_max_health()
	enemy_health = enemy_max_health

	$Arena/EnemyArea/EnemyName.text = tr(
		enemy_name_keys[current_enemy_index]
	)

	setup_enemy_controls()
	update_health()

	print("[Combate] Adversário: ", enemy_name_keys[current_enemy_index])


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
			# Cobra: empata nas três primeiras rodadas.
			if rounds_against_enemy < 3:
				enemy_action = player_action
			else:
				enemy_action = "agarre"

		2:
			# Dinossauro: usa Soco ou Chute.
			enemy_action = ["soco", "chute"].pick_random()

		3:
			# Morcego: usa qualquer um dos cinco golpes.
			enemy_action = actions.pick_random()

		4:
			# Mufasa: usa Pedra, Papel ou Tesoura.
			enemy_action = rps_actions.pick_random()

	rounds_against_enemy += 1

	$Arena/EnemyArea/EnemyAction.text = (
		tr("COMBAT_OPPONENT_ACTION")
		+ tr(action_names[enemy_action])
	)

	print("[Combate] Jogador: ", player_action)
	print("[Combate] Adversário: ", enemy_action)

	var result := check_result(player_action, enemy_action)

	match result:
		"vitoria":
			enemy_health -= 1
			$Arena/ResultLabel.text = tr("COMBAT_ROUND_WIN")

		"derrota":
			player_health -= 1
			$Arena/ResultLabel.text = tr("COMBAT_ROUND_LOSE")

		_:
			$Arena/ResultLabel.text = tr("COMBAT_ROUND_DRAW")

	update_health()

	if player_health <= 0:
		combat_finished = true
		$Arena/ResultLabel.text = tr("COMBAT_PLAYER_DEFEATED")

		await get_tree().create_timer(1.0).timeout
		get_tree().change_scene_to_file(
			"res://scenes/combate_defeat_screen.tscn"
		)
		return

	if enemy_health <= 0:
		var defeated_enemy := tr(
			enemy_name_keys[current_enemy_index]
		)

		$Arena/ResultLabel.text = (
			tr("COMBAT_ENEMY_DEFEATED") % [defeated_enemy]
		)

		await get_tree().create_timer(1.0).timeout
		advance_enemy()
		return

	round_processing = false


func update_enemy_visual():
	var enemy_textures = [
		preload("res://assets/enemies/jellyfish.svg"),
		preload("res://assets/enemies/snake.svg"),
		preload("res://assets/enemies/dinosaur.svg"),
		preload("res://assets/enemies/bat.svg"),
		preload("res://assets/enemies/mufasa.svg")
	]

	$Arena/EnemyArea/EnemyVisual.texture = (
		enemy_textures[current_enemy_index]
	)

func advance_enemy():
	if current_enemy_index >= enemy_name_keys.size() - 1:
		combat_finished = true
		$Arena/ResultLabel.text = tr("COMBAT_ALL_ENEMIES_DEFEATED")

		await get_tree().create_timer(1.0).timeout
		get_tree().change_scene_to_file(
			"res://scenes/combate_victory_screen.tscn"
		)
		return

	current_enemy_index += 1
	GameData.combat_current_enemy_index = current_enemy_index
	update_enemy_visual()
	# Recupera a vida do jogador.
	player_health = max_health

	# Define a vida do próximo adversário.
	enemy_max_health = get_enemy_max_health()
	enemy_health = enemy_max_health

	# Reinicia as rodadas contra o adversário.
	rounds_against_enemy = 0

	$Arena/EnemyArea/EnemyName.text = tr(
		enemy_name_keys[current_enemy_index]
	)
	$Arena/EnemyArea/EnemyAction.text = tr("COMBAT_ENEMY_ACTION")
	$Arena/ResultLabel.text = ""

	setup_enemy_controls()
	update_health()

	round_processing = false

	print("[Combate] Próximo adversário: ", enemy_name_keys[current_enemy_index])


func update_health():
	update_lives(
		$Arena/PlayerArea/PlayerLives,
		player_health
	)

	update_lives(
		$Arena/EnemyArea/EnemyLives,
		enemy_health
	)


func update_lives(container: HBoxContainer, health: int):
	for i in range(container.get_child_count()):
		var heart = container.get_child(i)
		heart.visible = i < health


func check_result(
	player_action: String,
	enemy_action: String
) -> String:
	if player_action == enemy_action:
		return "empate"

	# Regras especiais de Pedra, Papel e Tesoura.
	if current_enemy_index == 4:
		if (
			(player_action == "pedra" and enemy_action == "tesoura")
			or (player_action == "papel" and enemy_action == "pedra")
			or (player_action == "tesoura" and enemy_action == "papel")
		):
			return "vitoria"

		return "derrota"

	# Regras dos cinco golpes.
	if victories[player_action].has(enemy_action):
		if current_enemy_index == 3:
			# O Morcego inverte o resultado.
			return "derrota"

		return "vitoria"

	if current_enemy_index == 3:
		return "vitoria"

	return "derrota"


func setup_enemy_controls():
	var is_mufasa := current_enemy_index == 4

	if is_mufasa:
		$CardArea/Cards/TopRow/SocoButton.text = tr("COMBAT_BUTTON_ROCK")
		$CardArea/Cards/TopRow/ChuteButton.text = tr("COMBAT_BUTTON_PAPER")
		$CardArea/Cards/TopRow/DefesaButton.text = tr("COMBAT_BUTTON_SCISSORS")

		$CardArea/Cards/BottomRow/EsquivaButton.hide()
		$CardArea/Cards/BottomRow/AgarreButton.hide()
	else:
		$CardArea/Cards/TopRow/SocoButton.text = tr("COMBAT_SOCO")
		$CardArea/Cards/TopRow/ChuteButton.text = tr("COMBAT_CHUTE")
		$CardArea/Cards/TopRow/DefesaButton.text = tr("COMBAT_DEFESA")
		$CardArea/Cards/BottomRow/EsquivaButton.text = tr("COMBAT_ESQUIVA")
		$CardArea/Cards/BottomRow/AgarreButton.text = tr("COMBAT_AGARRE")

		$CardArea/Cards/BottomRow/EsquivaButton.show()
		$CardArea/Cards/BottomRow/AgarreButton.show()


func get_enemy_max_health() -> int:
	if current_enemy_index == 4:
		return 5

	return 3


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
	# Reinicia o progresso ao sair do combate.
	GameData.combat_current_enemy_index = 0

	print("[Combate] Jogador saiu do combate.")

	get_tree().change_scene_to_file(
		"res://menu/main_menu.tscn"
	)
