extends Node

const SAVE_PATH := "user://arcade_history.cfg"
const MODES := {
	"gym_normal": "GYM_MODE_NORMAL",
	"combat_jiujitsu": "COMBAT_STYLE_JIUJITSU",
	"combat_capoeira": "COMBAT_STYLE_CAPOEIRA",
}
const MAX_ENTRIES := 30

var pending: Dictionary = {}
var last_initials := ""
var records: Dictionary = {}

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	last_initials = clean_initials(str(config.get_value("player", "initials", "")))
	for mode in MODES:
		var rows: Variant = config.get_value("scores", mode, [])
		if rows is Array:
			records[mode] = []
			for row in rows:
				if row is Dictionary and row.get("initials") is String and row.get("points") is int and row.get("time_ms") is int:
					records[mode].append(row)
			records[mode].sort_custom(_ranks_before)

func finish(mode: String, points: int, time_ms: int) -> void:
	if not MODES.has(mode):
		return
	pending = {"mode": mode, "points": maxi(0, points), "time_ms": maxi(0, time_ms)}

func clean_initials(value: String) -> String:
	var result := ""
	for letter in value.to_upper():
		if letter.unicode_at(0) in range(65, 91):
			result += letter
		if result.length() == 3:
			break
	return result

func entries(mode: String) -> Array:
	return records.get(mode, [])

func save_result(result: Dictionary, initials: String) -> Error:
	if not MODES.has(result.get("mode")) or clean_initials(initials).length() != 3:
		return ERR_INVALID_PARAMETER
	var mode: String = result.mode
	var updated := records.duplicate(true)
	var rows: Array = updated.get(mode, [])
	rows.append({"initials": clean_initials(initials), "points": result.points, "time_ms": result.time_ms})
	rows.sort_custom(_ranks_before)
	if rows.size() > MAX_ENTRIES:
		rows.resize(MAX_ENTRIES)
	updated[mode] = rows
	var config := ConfigFile.new()
	config.set_value("player", "initials", clean_initials(initials))
	for key in updated:
		config.set_value("scores", key, updated[key])
	var error := config.save(SAVE_PATH)
	if error == OK:
		records = updated
		last_initials = clean_initials(initials)
	return error

func _ranks_before(a: Dictionary, b: Dictionary) -> bool:
	return a.time_ms < b.time_ms if a.points == b.points else a.points > b.points

func time_text(ms: int) -> String:
	var seconds := int(ms / 1000.0)
	return "%02d:%02d" % [int(seconds / 60.0), seconds % 60]
