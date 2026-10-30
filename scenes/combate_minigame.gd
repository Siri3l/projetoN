
extends Control

var player_health := 3
var enemy_health := 3
var max_health := 3
var enemy_max_health := 3

var combat_finished := false
var round_processing := false
var presentation: Control
var boss_intro_done := false
var last_round: Dictionary = {}
signal round_prepared(snapshot: Dictionary)
signal round_resolved(result: String)
signal enemy_ready(index: int)
signal campaign_completed

var current_enemy_index := 0
var rounds_against_enemy := 0
var planned_enemy_action := "soco"
var snake_copying := false
var took_damage := false
var bonus_armed := false
const ROSTER = preload("res://scenes/combat/enemy_roster.gd")
const BOSS_INDEX := ROSTER.BOSS_INDEX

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
	"COMBAT_ENEMY_SPIDER",
	"COMBAT_ENEMY_PONY",
	"COMBAT_ENEMY_CAPOEIRA",
	"COMBAT_ENEMY_LION_KING"
]


func _ready():
	presentation = preload("res://scenes/combat/combat_presentation.gd").new()
	presentation.name = "CombatPresentation"
	add_child(presentation)
	move_child(presentation, 1)
	presentation.build(self)
	UISounds.connect_buttons(self)
	preload("res://scenes/combat/avatar_art.gd").dress($Arena/PlayerArea/Player)
	
	current_enemy_index = clampi(
		GameData.combat_current_enemy_index,
		0,
		enemy_name_keys.size() - 1
	)
	if not ROSTER.ENEMIES[current_enemy_index].enabled:
		current_enemy_index = BOSS_INDEX
	GameData.combat_current_enemy_index = current_enemy_index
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
	_start_enemy_entry()


func _start_enemy_entry() -> void:
	round_processing = true
	var expected_index := current_enemy_index
	_prepare_enemy_turn()
	await presentation.enemy_intro(current_enemy_index)
	if current_enemy_index != expected_index:
		return
	if current_enemy_index == BOSS_INDEX:
		boss_intro_done = true
		setup_enemy_controls()
	round_processing = false
	presentation.ready_for_choice()
	enemy_ready.emit(current_enemy_index)


func choose_action(player_action: String):
	if combat_finished or round_processing:
		return
	var permitted: Array = rps_actions if current_enemy_index == BOSS_INDEX else actions
	if not permitted.has(player_action):
		return
	var boosted := bonus_armed and GameData.combat_bonus_cards > 0
	if boosted:
		GameData.combat_bonus_cards -= 1
	bonus_armed = false

	round_processing = true
	presentation.set_cards_locked(true, player_action)
	presentation.refresh_bonus()

	var enemy_action: String = planned_enemy_action

	rounds_against_enemy += 1

	$Arena/EnemyArea/EnemyAction.text = (
		tr("COMBAT_OPPONENT_ACTION")
		+ tr(action_names[enemy_action])
	)

	print("[Combate] Jogador: ", player_action)
	print("[Combate] Adversário: ", enemy_action)

	var result := check_result(player_action, enemy_action)
	# Keep the existing rules: the result is fixed before the central clash.
	last_round = {"player_action": player_action, "enemy_action": enemy_action, "result": result, "enemy_index": current_enemy_index, "bonus": boosted, "applied": false}
	round_prepared.emit(last_round.duplicate())
	await presentation.play_contact(player_action, enemy_action)

	match result:
		"vitoria":
			enemy_health = maxi(0, enemy_health - (2 if boosted else 1))
			$Arena/ResultLabel.text = tr("COMBAT_ROUND_WIN")

		"derrota":
			player_health -= 1
			took_damage = true
			$Arena/ResultLabel.text = tr("COMBAT_ROUND_LOSE")

		_:
			$Arena/ResultLabel.text = tr("COMBAT_ROUND_DRAW")

	last_round["applied"] = true
	update_health(true)
	round_resolved.emit(result)
	await presentation.play_result(result, player_action, enemy_action)

	if await _finish_battle_if_needed():
		return

	if current_enemy_index == 3:
		await presentation.shuffle_cards()
	_prepare_enemy_turn()
	round_processing = false
	presentation.ready_for_choice()

func _finish_battle_if_needed() -> bool:
	if player_health <= 0:
		combat_finished = true
		GameData.record_combat_loss(current_enemy_index)
		$Arena/ResultLabel.text = tr("COMBAT_PLAYER_DEFEATED")
		presentation.guidance.stop_speech()
		get_tree().change_scene_to_file(
			"res://scenes/combate_defeat_screen.tscn"
		)
		return true

	if enemy_health <= 0:
		if not took_damage and ROSTER.ENEMIES[current_enemy_index].id not in GameData.combat_defeated_ids:
			GameData.combat_bonus_cards += 1
		GameData.combat_losses.erase(current_enemy_index)
		GameData.record_combat_victory(ROSTER.ENEMIES[current_enemy_index].id)
		if current_enemy_index == BOSS_INDEX:
			await advance_enemy()
			return true
		var defeated_enemy := tr(
			enemy_name_keys[current_enemy_index]
		)

		$Arena/ResultLabel.text = (
			tr("COMBAT_ENEMY_DEFEATED") % [defeated_enemy]
		)

		await presentation.announce("COMBAT_SPOKEN_WIN", defeated_enemy, presentation.WIN)
		await advance_enemy()
		return true
	return false

func use_bonus_card() -> void:
	if combat_finished or round_processing or GameData.combat_bonus_cards <= 0:
		return
	bonus_armed = not bonus_armed
	presentation.refresh_bonus()

func _prepare_enemy_turn() -> void:
	snake_copying = false
	planned_enemy_action = ROSTER.possible_actions(current_enemy_index).pick_random()
	presentation.guidance.update_turn()


func update_enemy_visual():
	var entry: Dictionary = ROSTER.ENEMIES[current_enemy_index]
	$Arena/EnemyArea/EnemyVisual.texture = load("res://assets/enemies/%s.svg" % entry.texture)
	presentation.set_enemy(current_enemy_index)

func advance_enemy():
	if current_enemy_index >= enemy_name_keys.size() - 1:
		if combat_finished:
			return
		combat_finished = true
		$Arena/ResultLabel.text = tr("COMBAT_ALL_ENEMIES_DEFEATED")

		presentation.stage("complete")
		presentation.guidance.stop_speech()
		campaign_completed.emit()
		get_tree().change_scene_to_file(
			"res://scenes/combate_victory_screen.tscn"
		)
		return

	current_enemy_index += 1
	while current_enemy_index < BOSS_INDEX and not ROSTER.ENEMIES[current_enemy_index].enabled:
		current_enemy_index += 1
	boss_intro_done = false
	GameData.combat_current_enemy_index = current_enemy_index
	update_enemy_visual()
	# Recupera a vida do jogador.
	player_health = max_health
	took_damage = false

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

	await _start_enemy_entry()

	print("[Combate] Próximo adversário: ", enemy_name_keys[current_enemy_index])


func update_health(animated := false):
	update_lives(
		$Arena/PlayerArea/PlayerLives,
		player_health,
		animated
	)

	update_lives(
		$Arena/EnemyArea/EnemyLives,
		enemy_health,
		animated
	)


func update_lives(container: HBoxContainer, health: int, animated := false):
	for i in range(container.get_child_count()):
		var heart = container.get_child(i)
		if i < health:
			heart.texture = preload("res://assets/icons/heart.svg")
			heart.show()
			heart.scale = Vector2.ONE
			heart.modulate = Color.WHITE
		elif animated and heart.visible:
			presentation.animate_lost_heart(heart)
		else:
			heart.hide()


func check_result(
	player_action: String,
	enemy_action: String
) -> String:
	if player_action == enemy_action:
		return "empate"

	# Regras especiais de Pedra, Papel e Tesoura.
	if current_enemy_index == BOSS_INDEX:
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
	var is_mufasa := current_enemy_index == BOSS_INDEX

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
	presentation.configure_actions()


func get_enemy_max_health() -> int:
	return 3


func _on_soco_button_pressed():
	if current_enemy_index == BOSS_INDEX:
		choose_action("pedra")
	else:
		choose_action("soco")


func _on_chute_button_pressed():
	if current_enemy_index == BOSS_INDEX:
		choose_action("papel")
	else:
		choose_action("chute")


func _on_defesa_button_pressed():
	if current_enemy_index == BOSS_INDEX:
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


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var index: int = event.keycode - KEY_1
		if index >= 0 and index < presentation.card_order.size():
			var card = presentation.cards[presentation.card_order[index]]
			if card.visible and not card.disabled:
				choose_action(card.action_id)
				get_viewport().set_input_as_handled()
