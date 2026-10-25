extends Node

# Seed the session avatar once, then preserve the player's saved edits.
var menu_character_seed: int = randi()
var session_character_initialized := false

var endless_mode := false

# Índice do adversário atual no minigame de Combate.
var combat_current_enemy_index: int = 0
