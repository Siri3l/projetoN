extends RefCounted

static func dress(avatar: Node2D) -> void:
	CharacterData.apply_to_player(avatar)

static func fighter_texture(index: int) -> Texture2D:
	var roster = preload("res://scenes/combat/enemy_roster.gd")
	return load("res://assets/enemies/%s.svg" % roster.ENEMIES[index].texture)

static func dress_fighter(avatar: Node2D) -> Sprite2D:
	dress(avatar)
	var index := GameData.combat_fighter
	if index < 0:
		return null
	avatar.get_node("Skeleton2D").hide()
	var sprite := Sprite2D.new()
	sprite.name = "RosterFighter"
	sprite.texture = fighter_texture(index)
	sprite.scale = Vector2.ONE * (640.0 / maxf(sprite.texture.get_width(), sprite.texture.get_height()))
	sprite.position = Vector2(280, 318)
	if index in [0, 1, 3]:
		var cutout := ShaderMaterial.new()
		cutout.shader = preload("res://scenes/combat/paper_cutout.gdshader")
		sprite.material = cutout
	avatar.add_child(sprite)
	return sprite

static func pose(action: String) -> Array:
	if GameData.combat_style == "capoeira":
		match action:
			"soco": return [.18, 1.0, -.8, -.35, .4, 0, 0]
			"chute": return [-.3, 1.5, -1, .1, -1.65, 0, -10]
			"defesa": return [.4, 2.1, -2.1, -.75, .75, 0, 65]
			"esquiva": return [-.65, 1.6, -.8, -.5, .5, 0, 40]
			"agarre": return [.4, 1.5, -.9, .3, -1.5, 0, 45]
	match action:
		"soco": return [.08, .6, -1.55, -.2, .15, 0, 0]
		"chute": return [-.2, -1.1, -1.6, .2, -.6, 0, 15]
		"defesa": return [0, 2.3, -2.3, -.3, .3, 0, 10]
		"esquiva": return [-.4, 1.4, -.8, -.15, .15, 0, 25]
		"agarre": return [.1, -1.1, -1.6, 0, 0, 0, 0]
	return [0, 0, 0, 0, 0, 0, 0]

static func attach(picture: TextureRect, action: String, use_roster := false) -> void:
	var previous := picture.get_node_or_null("AvatarViewport")
	if previous:
		picture.remove_child(previous)
		previous.queue_free()
	if action in ["pedra", "papel", "tesoura"]:
		picture.texture = load("res://assets/combat/%s.svg" % action)
		return
	if use_roster and GameData.combat_fighter >= 0:
		picture.texture = load(preload("res://scenes/combat/card_theme.gd").texture_path(action))
		return
	var viewport := SubViewport.new()
	viewport.name = "AvatarViewport"
	viewport.size = Vector2i(320, 320)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	viewport.world_2d = World2D.new()
	picture.add_child(viewport)
	var avatar := preload("res://character/player.tscn").instantiate()
	viewport.add_child(avatar)
	dress(avatar)
	avatar.get_node("AnimationPlayer").stop()
	avatar.position = Vector2(88, 128)
	avatar.scale = Vector2(.29, .29)
	var target := pose(action)
	avatar._blend_pose(1.0, target, target, "combat_card")
	picture.texture = viewport.get_texture()
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
