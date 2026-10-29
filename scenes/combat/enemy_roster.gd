extends RefCounted

# Campaign order. All challengers use the existing five-action rules.
const ENEMIES := [
	{"id": "jellyfish", "name": "COMBAT_ENEMY_JELLYFISH", "texture": "jellyfish", "enabled": true},
	{"id": "snake", "name": "COMBAT_ENEMY_SNAKE", "texture": "snake", "enabled": true},
	{"id": "dinosaur", "name": "COMBAT_ENEMY_DINOSAUR", "texture": "dinosaur", "enabled": true},
	{"id": "bat", "name": "COMBAT_ENEMY_BAT", "texture": "bat", "enabled": true},
	{"id": "spider_man", "name": "COMBAT_ENEMY_SPIDER", "texture": "spider_man", "enabled": true},
	{"id": "my_little_pony", "name": "COMBAT_ENEMY_PONY", "texture": "my_little_pony", "enabled": true},
	{"id": "capoeirista", "name": "COMBAT_ENEMY_CAPOEIRA", "texture": "capoeirista", "enabled": true},
	{"id": "lion_king", "name": "COMBAT_ENEMY_LION_KING", "texture": "lion_king", "enabled": true}
]
const BOSS_INDEX := 7

static func active_indices() -> Array[int]:
	var indices: Array[int] = []
	for i in range(ENEMIES.size()):
		if ENEMIES[i].enabled:
			indices.append(i)
	return indices
