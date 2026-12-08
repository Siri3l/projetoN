extends Control

const ART := preload("res://scripts/ui/svg_art.gd")
const SHAPES = preload("res://scripts/ui/ui_shapes.gd")

signal award_finished
const LOOK = preload("res://scenes/menu/menu_look.gd")
const ROSTER = preload("res://scenes/combat/enemy_roster.gd")
var avatar: Node2D
var defeated_characters: Array[Node2D] = []
var medal: Sprite2D
var flying_medal: TextureRect
var replay: Button
var back: Button
var finished := false
var sound: AudioStreamPlayer

func build(screen: Control) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	ART.place(self, preload("res://assets/environments/combat/podium.svg"), Rect2(0, 0, 1152, 720))
	DisplayServer.tts_stop()
	Accessibility.caption.text = ""
	Accessibility.caption.hide()
	var belt := preload("res://scenes/combat/belt_progress.gd").new()
	belt.position = Vector2(424, 12)
	add_child(belt)
	var title := screen.get_node("Title") as Label
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	title.position = Vector2(176, 88)
	title.size = Vector2(800, 70)
	title.text = "COMBAT_AWARD_TITLE"
	title.z_index = 5
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", LOOK.INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var count := 0
	for index in ROSTER.active_indices():
		var entry := ROSTER.entry(index, GameData.combat_style)
		if entry.id not in GameData.combat_defeated_ids:
			continue
		var character := Sprite2D.new()
		character.texture = load("res://assets/combat/enemies/%s.svg" % entry.texture)
		character.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var factor := minf(164.0 / character.texture.get_width(), 144.0 / character.texture.get_height())
		character.scale = Vector2.ONE * factor
		character.name = "Defeated_" + entry.id
		character.position = Vector2([124, 330, 822, 1028][count % 4], 280 + int(count / 4.0) * 174)
		add_child(character)
		defeated_characters.append(character)
		count += 1
	avatar = preload("res://scenes/character/player.tscn").instantiate()
	avatar.name = "Medalist"
	avatar.position = Vector2(458, 300)
	avatar.scale = Vector2(.42, .42)
	avatar.z_index = 2
	add_child(avatar)
	var fighter := preload("res://scenes/combat/avatar_art.gd").dress_fighter(avatar)
	medal = Sprite2D.new()
	medal.name = "AwardMedal"
	medal.texture = load("res://assets/ui/medal.svg")
	medal.position = Vector2(14, 85)
	medal.scale = Vector2.ONE * (90.0 / medal.texture.get_width())
	medal.z_index = 14
	medal.hide()
	if fighter:
		medal.position = Vector2(280, 390)
		avatar.add_child(medal)
	else:
		avatar.get_node("Skeleton2D/Body").add_child(medal)
	flying_medal = TextureRect.new()
	flying_medal.name = "MedalPresentation"
	flying_medal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flying_medal.texture = medal.texture
	flying_medal.size = Vector2(84, 105)
	flying_medal.pivot_offset = flying_medal.size / 2
	flying_medal.position = Vector2(534, 146)
	flying_medal.z_index = 4
	flying_medal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flying_medal)
	back = screen.get_node("MenuButton")
	back.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	back.position = Vector2(728, 638)
	LOOK.close_button(back, "KEY_BACK_TO_MENU")
	replay = Button.new()
	replay.name = "ReplayButton"
	replay.text = "COMBAT_PLAY_AGAIN"
	replay.position = Vector2(440, 638)
	replay.size = Vector2(272, 64)
	replay.icon = preload("res://assets/combat/icons/retry.svg")
	replay.expand_icon = true
	replay.add_theme_constant_override("icon_max_width", 42)
	LOOK.button(replay, Color("#f5ce71"))
	screen.add_child(replay)
	replay.pressed.connect(func():
		GameData.reset_combat_run()
		get_tree().change_scene_to_file("res://scenes/combat/combate_minigame.tscn"))
	for button in [back, replay]:
		button.disabled = true
		button.modulate.a = 0
		button.z_index = 5
	sound = AudioStreamPlayer.new()
	sound.bus = "SFX"
	sound.volume_db = UISounds.FEEDBACK_VOLUME_DB
	sound.stream = preload("res://audio/ui/level_up.ogg")
	add_child(sound)
	_present.call_deferred()

func _present() -> void:
	if TranslationServer.get_locale().left(2) == "pt":
		var voice := AudioStreamPlayer.new()
		voice.name = "VictoryVoice"
		voice.bus = "SFX"
		voice.volume_db = -2.0
		add_child(voice)
		Accessibility.play_voice_clip(voice, "res://audio/combat/pt_BR/vitoria_campanha.wav")
	if not Accessibility.options.reduced_motion:
		avatar.modulate.a = 0
		var entrance := create_tween()
		entrance.tween_property(avatar, "modulate:a", 1.0, .5)
		entrance.tween_interval(.25)
		await entrance.finished
		var placement := create_tween().set_parallel()
		placement.tween_property(flying_medal, "position", medal.global_position - flying_medal.size / 2.0, .85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		placement.tween_property(flying_medal, "scale", Vector2(.45, .45), .85)
		await placement.finished
	flying_medal.hide()
	medal.show()
	sound.play()
	if not Accessibility.options.reduced_motion:
		_confetti()
		avatar.play_movement("celebracao")
	for button in [back, replay]:
		button.disabled = false
		button.modulate.a = 1
	finished = true
	replay.grab_focus()
	award_finished.emit()

func _confetti() -> void:
	for i in range(28):
		var piece := Sprite2D.new()
		piece.texture = [SHAPES.SQUARE, SHAPES.TRIANGLE, SHAPES.PENTAGON][i % 3]
		piece.scale = Vector2(10, 14) / piece.texture.get_size()
		piece.modulate = [Color("#edb85c"), Color("#84bfae"), Color("#c2a4d2"), Color("#ef9a8d")][i % 4]
		piece.position = Vector2(40 + i * 40, 164 - (i % 4) * 22)
		piece.z_index = 3
		add_child(piece)
		var fall := create_tween().set_parallel()
		fall.tween_property(piece, "position:y", 590, 2.3 + (i % 3) * .2)
		fall.tween_property(piece, "rotation", (i % 2 * 2 - 1) * 4, 2.3)
		fall.tween_property(piece, "modulate:a", 0.0, 2.6)
		fall.chain().tween_callback(piece.queue_free)

func _exit_tree() -> void:
	Accessibility.caption.visible = bool(Accessibility.options.captions)
	if is_instance_valid(sound):
		sound.stop()
		sound.stream = null
