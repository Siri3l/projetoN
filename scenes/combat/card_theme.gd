extends RefCounted

static func title(action: String) -> String:
	if action in ["pedra", "papel", "tesoura"]:
		return {"pedra": "COMBAT_BUTTON_ROCK", "papel": "COMBAT_BUTTON_PAPER", "tesoura": "COMBAT_BUTTON_SCISSORS"}[action]
	return "COMBAT_%s_%s" % [GameData.combat_style.to_upper(), action.to_upper()]

static func texture_path(action: String) -> String:
	if action in ["pedra", "papel", "tesoura"]:
		return "res://assets/combat/%s.svg" % action
	return "res://assets/combat/styles/%s/%s.svg" % [GameData.combat_style, action]
