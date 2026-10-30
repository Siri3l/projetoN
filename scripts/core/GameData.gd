extends Node

# Seed the session avatar once, then preserve the player's saved edits.
var menu_character_seed: int = randi()
var session_character_initialized := false

var endless_mode := false
var gym_endless_size := 7
var gym_sandbox_mode := false

# Índice do adversário atual no minigame de Combate.
var combat_current_enemy_index: int = 0
var combat_style := "jiujitsu"
var combat_defeated_ids: Array[String] = []
var combat_belt_level := 0
var combat_bonus_cards := 0
var combat_losses: Dictionary = {}
signal combat_progress_changed

func reset_combat_run() -> void:
	combat_current_enemy_index = 0
	combat_defeated_ids.clear()
	combat_belt_level = 0
	combat_bonus_cards = 0
	combat_losses.clear()
	combat_progress_changed.emit()

func record_combat_loss(index: int) -> void:
	combat_losses[index] = int(combat_losses.get(index, 0)) + 1

func combat_help_active(index: int) -> bool:
	return int(combat_losses.get(index, 0)) >= 2

func record_combat_victory(enemy_id: String) -> void:
	if enemy_id in combat_defeated_ids:
		return
	combat_defeated_ids.append(enemy_id)
	combat_belt_level = mini(8, combat_defeated_ids.size())
	combat_progress_changed.emit()
