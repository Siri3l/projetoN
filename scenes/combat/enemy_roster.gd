extends RefCounted

# Campaign order. All challengers use the existing five-action rules.
const CAPOEIRISTA := {"id": "capoeirista", "action": "chute", "name": "COMBAT_ENEMY_CAPOEIRA", "texture": "capoeirista", "enabled": true}
const STYLE_FIGHTER_INDEX := 6
const ENEMIES := [
	{"id": "jellyfish", "action": "soco", "name": "COMBAT_ENEMY_JELLYFISH", "texture": "jellyfish", "enabled": true},
	{"id": "snake", "action": "agarre", "name": "COMBAT_ENEMY_SNAKE", "texture": "snake", "enabled": true},
	{"id": "dinosaur", "action": "chute", "name": "COMBAT_ENEMY_DINOSAUR", "texture": "dinosaur", "enabled": true},
	{"id": "bat", "action": "chute", "name": "COMBAT_ENEMY_BAT", "texture": "gato_morcego/portrait", "enabled": true},
	{"id": "rato", "action": "agarre", "name": "COMBAT_ENEMY_MOUSE", "texture": "rato", "enabled": true},
	{"id": "gosma", "action": "esquiva", "name": "COMBAT_ENEMY_SLIME", "texture": "gosma", "enabled": true},
	{"id": "galinha", "action": "soco", "name": "COMBAT_ENEMY_CHICKEN", "texture": "galinha", "enabled": true},
	{"id": "lion_king", "name": "COMBAT_ENEMY_LION_KING", "texture": "lion_king", "enabled": true}
]
const BOSS_INDEX := 7

static func active_indices() -> Array[int]:
	var indices: Array[int] = []
	for i in range(ENEMIES.size()):
		if ENEMIES[i].enabled:
			indices.append(i)
	return indices

static func entry(index: int, style: String) -> Dictionary:
	if index == STYLE_FIGHTER_INDEX and style == "capoeira":
		return CAPOEIRISTA
	return ENEMIES[index]

static func possible_actions(index: int, style := "jiujitsu") -> Array:
	if index == BOSS_INDEX:
		return ["pedra", "papel", "tesoura"]
	return [entry(index, style).action]
