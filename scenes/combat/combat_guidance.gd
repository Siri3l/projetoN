extends Control
## Picture-led explanations, honest enemy previews and recorded spoken feedback.
var presentation: Control
var game: Control
var power_panel: Panel
var turn_panel: Panel
var power_title: Label
var turn_title: Label
var turn_name: Label
var next_picture: TextureRect
var power_symbols: Array[TextureRect] = []
var copies: Array[Label] = []
var voice: AudioStreamPlayer
var last_spoken_key := ""
var last_recommendations: Array[String] = []
var previous_caption_rect: Rect2

func build(host: Control) -> void:
	presentation = host
	game = host.game
	previous_caption_rect = Rect2(Accessibility.caption.position, Accessibility.caption.size)
	Accessibility.caption.position = Vector2(24, 445)
	Accessibility.caption.size = Vector2(1104, 48)
	host.hint.hide()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	voice = AudioStreamPlayer.new()
	voice.bus = "SFX"
	voice.volume_db = -2
	add_child(voice)
	power_panel = Panel.new()
	power_panel.name = "EnemyPowerPictures"
	add_child(power_panel)
	power_panel.position = Vector2(378, 94)
	power_panel.size = Vector2(396, 150)
	power_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power_panel.add_theme_stylebox_override("panel", host.box(Color("#eee8fa"), Color("#a38bc4")))
	power_title = host.label(power_panel, Rect2(12, 5, 316, 40), "", 24)
	power_title.add_theme_font_override("font", Accessibility.interface_font)
	var repeat := Button.new()
	repeat.name = "HearPower"
	repeat.position = Vector2(338, 8)
	repeat.size = Vector2(48, 44)
	repeat.icon = load("res://assets/combat/speaker.svg")
	repeat.expand_icon = true
	repeat.tooltip_text = "COMBAT_HEAR_POWER"
	repeat.pressed.connect(func(): speak("power_%d" % game.current_enemy_index, _power_key()))
	power_panel.add_child(repeat)
	for i in range(3):
		var picture: TextureRect = host.icon(power_panel, Rect2(34 + i * 119, 51, 88, 65), "power_repeat")
		power_symbols.append(picture)
		var counter: Label = host.label(power_panel, Rect2(34 + i * 119, 117, 88, 28), "", 22)
		counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		counter.add_theme_font_override("font", Accessibility.interface_font)
		copies.append(counter)
	turn_panel = Panel.new()
	turn_panel.name = "NextEnemyMove"
	add_child(turn_panel)
	turn_panel.position = Vector2(408, 260)
	turn_panel.size = Vector2(336, 178)
	turn_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	turn_panel.add_theme_stylebox_override("panel", host.box(Color("#fffdfa"), Color("#9aaaba")))
	turn_title = host.label(turn_panel, Rect2(8, 4, 320, 36), "COMBAT_NEXT_MOVE", 24)
	turn_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	turn_title.add_theme_font_override("font", Accessibility.interface_font)
	next_picture = host.icon(turn_panel, Rect2(117, 42, 102, 86), "soco")
	turn_name = host.label(turn_panel, Rect2(8, 132, 320, 38), "", 24)
	turn_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	turn_name.add_theme_font_override("font", Accessibility.interface_font)
	host.stage_changed.connect(_stage_changed)
	Accessibility.changed.connect(func():
		if not Accessibility.options.combat_voice:
			voice.stop()
	)

func _power_key() -> String:
	return ["COMBAT_POWER_JELLY", "COMBAT_POWER_SNAKE", "COMBAT_POWER_DINO", "COMBAT_POWER_BAT", "COMBAT_POWER_BOSS"][game.current_enemy_index]

func update_turn() -> void:
	power_title.text = _power_key()
	var symbols: Array = []
	match game.current_enemy_index:
		0: symbols = ["soco", "power_repeat", "soco"]
		1: symbols = ["power_copy", "power_copy", "power_copy"] if game.rounds_against_enemy < 3 else ["agarre", "power_repeat", "agarre"]
		2: symbols = ["soco", "power_repeat", "chute"]
		3: symbols = ["power_shuffle", "power_reverse", "power_shuffle"]
		4: symbols = ["pedra", "papel", "tesoura"]
	for i in range(3):
		power_symbols[i].texture = load("res://assets/combat/%s.svg" % symbols[i])
		var copied: bool = game.current_enemy_index == 1 and game.rounds_against_enemy < 3 and i < game.rounds_against_enemy
		power_symbols[i].modulate.a = .25 if copied else 1.0
		copies[i].text = str(i + 1) if game.current_enemy_index == 1 and game.rounds_against_enemy < 3 else ""
	var copying: bool = game.current_enemy_index == 1 and game.rounds_against_enemy < 3
	var next: String = "power_copy" if copying else game.planned_enemy_action
	if next.is_empty():
		return
	next_picture.texture = load("res://assets/combat/%s.svg" % next)
	turn_name.text = "COMBAT_COPY_SAFE" if copying else game.action_names[next]
	last_recommendations.clear()
	for card in presentation.cards:
		var good: bool = not copying and game.check_result(card.action_id, game.planned_enemy_action) == "vitoria" if card.visible and not card.broken else false
		card.set_hint(good, copying and card.visible and not card.broken)
		if good:
			last_recommendations.append(card.action_id)

func _stage_changed(stage: String) -> void:
	power_panel.visible = stage in ["ready", "intro", "shuffle", "boss_break"]
	turn_panel.visible = stage == "ready"
	if stage == "ready":
		update_turn()
		presentation.status_panel.hide()
		presentation.duel.hide()
		if Accessibility.options.captions:
			Accessibility.caption.text = ""
	elif stage == "approach":
		voice.stop()

func speak(key: String, caption_key: String) -> float:
	last_spoken_key = key
	if not Accessibility.options.combat_voice:
		return 0.0
	for bus_name in ["Master", "SFX"]:
		var bus := AudioServer.get_bus_index(bus_name)
		if AudioServer.is_bus_mute(bus) or AudioServer.get_bus_volume_db(bus) <= -40:
			return 0.0
	var language := TranslationServer.get_locale().left(2)
	var folder := "pt_BR" if language == "pt" else language
	var path := "res://audio/combat/%s/%s.wav" % [folder, key]
	if ResourceLoader.exists(path):
		DisplayServer.tts_stop()
		voice.stream = load(path)
		voice.play()
		return voice.stream.get_length()
	Accessibility.speak(tr(caption_key), true)
	return 2.0

func play_result(result: String) -> float:
	var key: String = {"vitoria": "win", "empate": "draw", "derrota": "lose"}[result]
	var caption_key: String = {"vitoria": "COMBAT_SPOKEN_WIN", "empate": "COMBAT_SPOKEN_DRAW", "derrota": "COMBAT_SPOKEN_LOSE"}[result]
	return speak(key, caption_key)

func _exit_tree() -> void:
	Accessibility.caption.position = previous_caption_rect.position
	Accessibility.caption.size = previous_caption_rect.size
	if is_instance_valid(voice):
		voice.stop()
		voice.stream = null
