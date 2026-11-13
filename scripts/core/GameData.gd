extends Node

const ROSTER = preload("res://scenes/combat/enemy_roster.gd")
const FIGHTER_SAVE := "user://combat_fighters.cfg"
const UNLOCK_CODE := "UNLOCKEDALL"
const ADVANCE_CODE := "ENEMYADVANCE"
const BOSS_CODE := "BOSSFINAL"
var unlocked_fighters := PackedStringArray()
var unlock_cheat := false
var code_progress := 0
var advance_code_progress := 0
var boss_code_progress := 0
signal fighter_unlock_changed
signal enemy_advance_requested
signal boss_jump_requested

# Seed the session avatar once, then preserve the player's saved edits.
var menu_character_seed: int = randi()
var session_character_initialized := false

var endless_mode := false
var gym_endless_size := 7
var gym_sandbox_mode := false

# Índice do adversário atual no minigame de Combate.
var combat_current_enemy_index: int = 0
var combat_style := "jiujitsu"
var combat_fighter := -1
var combat_defeated_ids: Array[String] = []
var combat_belt_level := 0
var combat_bonus_cards := 0
var combat_losses: Dictionary = {}
var combat_time_ms := 0
var combat_round_wins := 0
var combat_lives_saved := 0
signal combat_progress_changed

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(FIGHTER_SAVE) == OK:
		var saved: Variant = config.get_value("combat", "fighters", PackedStringArray())
		if saved is PackedStringArray:
			unlocked_fighters = saved

func is_fighter_unlocked(index: int) -> bool:
	if index == -1:
		return true
	if index < 0 or index >= ROSTER.ENEMIES.size() or not ROSTER.entry(index, combat_style).enabled:
		return false
	return unlock_cheat or ROSTER.entry(index, combat_style).id in unlocked_fighters

func _unlock_fighter(enemy_id: String) -> void:
	if enemy_id in unlocked_fighters:
		return
	unlocked_fighters.append(enemy_id)
	var config := ConfigFile.new()
	config.set_value("combat", "fighters", unlocked_fighters)
	var error := config.save(FIGHTER_SAVE)
	if error != OK:
		push_warning("Could not save unlocked fighters: %s" % error_string(error))
	fighter_unlock_changed.emit()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or event.unicode == 0:
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit:
		code_progress = 0
		advance_code_progress = 0
		boss_code_progress = 0
		return
	var letter := String.chr(event.unicode).to_upper()
	if not unlock_cheat:
		code_progress = _match_code(UNLOCK_CODE, code_progress, letter)
		if code_progress == UNLOCK_CODE.length():
			unlock_cheat = true
			code_progress = 0
			fighter_unlock_changed.emit()
	advance_code_progress = _match_code(ADVANCE_CODE, advance_code_progress, letter)
	if advance_code_progress == ADVANCE_CODE.length():
		advance_code_progress = 0
		enemy_advance_requested.emit()
	boss_code_progress = _match_code(BOSS_CODE, boss_code_progress, letter)
	if boss_code_progress == BOSS_CODE.length():
		boss_code_progress = 0
		boss_jump_requested.emit()

func _match_code(code: String, progress: int, letter: String) -> int:
	if letter == code[progress]:
		return progress + 1
	return 1 if letter == code[0] else 0

func reset_combat_run() -> void:
	advance_code_progress = 0
	boss_code_progress = 0
	combat_current_enemy_index = 0
	combat_defeated_ids.clear()
	combat_belt_level = 0
	combat_bonus_cards = 0
	combat_losses.clear()
	combat_time_ms = 0
	combat_round_wins = 0
	combat_lives_saved = 0
	combat_progress_changed.emit()

func record_combat_loss(index: int) -> void:
	combat_losses[index] = int(combat_losses.get(index, 0)) + 1

func offer_combat_score() -> void:
	var points := combat_defeated_ids.size() * 1000 + combat_round_wins * 60
	points += combat_lives_saved * 40
	points -= combat_time_ms / 1000
	ArcadeHistory.finish("combat_" + combat_style, points, combat_time_ms)

func combat_help_active(index: int) -> bool:
	return int(combat_losses.get(index, 0)) >= 2

func record_combat_victory(enemy_id: String) -> void:
	if enemy_id in combat_defeated_ids:
		return
	combat_defeated_ids.append(enemy_id)
	combat_belt_level = mini(8, combat_defeated_ids.size())
	combat_progress_changed.emit()
	if enemy_id == ROSTER.entry(ROSTER.BOSS_INDEX, combat_style).id:
		for index in ROSTER.active_indices():
			if ROSTER.entry(index, combat_style).id not in combat_defeated_ids:
				return
	_unlock_fighter(enemy_id)
