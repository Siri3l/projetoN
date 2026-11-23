extends RefCounted

static func is_classic(action: String) -> bool:
	return action in ["pedra", "papel", "tesoura"]

static func title(action: String) -> String:
	if is_classic(action):
		return {"pedra": "COMBAT_BUTTON_ROCK", "papel": "COMBAT_BUTTON_PAPER", "tesoura": "COMBAT_BUTTON_SCISSORS"}[action]
	return "COMBAT_%s_%s" % [GameData.combat_style.to_upper(), action.to_upper()]

static func texture_path(action: String) -> String:
	if is_classic(action):
		return "res://assets/combat/icons/%s.svg" % action
	return "res://assets/combat/styles/%s/%s.svg" % [GameData.combat_style, action]
