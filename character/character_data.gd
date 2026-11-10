extends Node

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
var hair_accessory_index := 0
var accessory_color_index := 6
var hat_index := 0

func save_character(player):
	skin_index = player.skin_index
	hair_index = player.hair_index
	hair_color_index = player.hair_color_index
	eyes_index = player.eyes_index
	mouth_index = player.mouth_index
	shirt_index = player.shirt_index
	pants_index = player.pants_index
	shoe_index = player.shoe_index
	nose_index = player.nose_index
	shirt_color_index = player.shirt_color_index
	pants_color_index = player.pants_color_index
	shoe_color_index = player.shoe_color_index
	face_accessory_index = player.face_accessory_index
	hair_accessory_index = player.hair_accessory_index
	accessory_color_index = player.accessory_color_index
	hat_index = player.hat_index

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
	player.change_hat(hat_index)
