extends Node

const SAVE_PATH := "user://character.cfg"
const SAVE_SECTION := "appearance"
const APPEARANCE_FIELDS := [
	"skin_index", "hair_index", "hair_color_index", "eyes_index", "mouth_index",
	"shirt_index", "pants_index", "shoe_index", "nose_index",
	"shirt_color_index", "pants_color_index", "shoe_color_index",
	"face_accessory_index", "hair_accessory_index", "accessory_color_index",
]

var has_appearance := false
var skin_index: int = 0
var hair_index: int = 1
var hair_color_index: int = 0
var eyes_index: int = 1
var mouth_index: int = 1
var shirt_index: int = 1
var pants_index: int = 1
var shoe_index: int = 1
var nose_index: int = 1
var shirt_color_index: int = 0
var pants_color_index: int = 1
var shoe_color_index: int = 2
var face_accessory_index := 0
var hair_accessory_index := 1
var accessory_color_index := 6

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	for field in APPEARANCE_FIELDS:
		var value: Variant = config.get_value(SAVE_SECTION, field, -1)
		if value is int and value >= 0:
			set(field, value)
			has_appearance = true

func save_character(player: Node) -> void:
	for field in APPEARANCE_FIELDS:
		set(field, player.get(field))
	has_appearance = true

func persist_character(player: Node) -> Error:
	var config := ConfigFile.new()
	for field in APPEARANCE_FIELDS:
		config.set_value(SAVE_SECTION, field, player.get(field))
	var pending_path := "%s.%d.tmp" % [SAVE_PATH, OS.get_process_id()]
	var error := config.save(pending_path)
	if error == OK:
		error = DirAccess.rename_absolute(pending_path, SAVE_PATH)
	if error == OK:
		save_character(player)
	else:
		DirAccess.remove_absolute(pending_path)
		push_warning("Could not save the character: %s" % error_string(error))
	return error

func apply_to_player(player):
	player.change_skin(skin_index)
	player.change_hair(hair_index)
	player.set_hair_color(hair_color_index)
	player.change_eyes(eyes_index)
	player.change_mouth(mouth_index)
	player.change_shirt(shirt_index)
	player.change_pants(pants_index)
	player.change_shoe(shoe_index)
	player.change_nose(nose_index)
	player.set_clothing_color("shirt", shirt_color_index)
	player.set_clothing_color("pants", pants_color_index)
	player.set_clothing_color("shoe", shoe_color_index)
	player.change_face_accessory(face_accessory_index)
	player.change_hair_accessory(hair_accessory_index)
	player.set_accessory_color(accessory_color_index)
