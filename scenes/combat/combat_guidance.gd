extends Control
## A short visual power hint; no future action or winning-card recommendation.
var presentation: Control
var game: Control
var power_panel: Panel
var power_title: Label
var power_symbols: Array[TextureRect] = []
var voice: AudioStreamPlayer
var last_spoken_key := ""
var last_recommendations: Array[String] = []
var previous_caption_rect: Rect2

func build(host: Control) -> void:
	presentation = host
	game = host.game
	previous_caption_rect = Rect2(Accessibility.caption.position, Accessibility.caption.size)
	Accessibility.caption.position = Vector2(24, 455)
	Accessibility.caption.size = Vector2(1104, 36)
	Accessibility.caption.hide()
	Accessibility.changed.connect(_hide_duplicate_caption)
	host.hint.hide()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	voice = AudioStreamPlayer.new()
	voice.bus = "SFX"
	voice.volume_db = -2
	add_child(voice)
	power_panel = Panel.new()
	power_panel.name = "EnemyPowerPictures"
	power_panel.position = Vector2(414, 112)
	power_panel.size = Vector2(324, 130)
	power_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power_panel.add_theme_stylebox_override("panel", host.box(Color("#eee8fa"), Color("#a38bc4")))
	add_child(power_panel)
	power_title = host.label(power_panel, Rect2(12, 8, 300, 46), "", 24)
	power_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	power_symbols.append(host.icon(power_panel, Rect2(126, 60, 72, 60), "power_repeat"))
	host.stage_changed.connect(_stage_changed)

func _power_key() -> String:
	match game.current_enemy_index:
		0: return "COMBAT_POWER_JELLY"
		1: return "COMBAT_POWER_SNAKE"
		2: return "COMBAT_POWER_DINO"
		3: return "COMBAT_POWER_BAT"
		4, 5, 6: return "COMBAT_POWER_VARIETY"
	return "COMBAT_POWER_BOSS"

func update_turn() -> void:
	power_title.text = _power_key()
	var symbol: String = {0: "power_repeat", 1: "power_copy", 2: "power_repeat", 3: "power_reverse"}.get(game.current_enemy_index, "power_repeat")
	power_symbols[0].texture = load("res://assets/combat/%s.svg" % symbol)
	last_recommendations.clear()
	for card in presentation.cards:
		card.set_hint(false)

func _stage_changed(stage: String) -> void:
	power_panel.visible = stage in ["ready", "intro", "shuffle"]
	if stage == "ready":
		update_turn()
		presentation.status_panel.hide()
		presentation.duel.hide()
		Accessibility.caption.text = ""

func speak(key: String, caption_key: String) -> float:
	if key not in ["win", "lose", "draw"]:
		return 0.0
	last_spoken_key = key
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
	return 0.0

func play_result(result: String) -> float:
	var key: String = {"vitoria": "win", "empate": "draw", "derrota": "lose"}[result]
	return speak(key, "")

func _hide_duplicate_caption() -> void:
	# The result card already displays every spoken word.
	Accessibility.caption.hide()

func stop_speech() -> void:
	voice.stop()
	DisplayServer.tts_stop()
	Accessibility.caption.text = ""

func _exit_tree() -> void:
	Accessibility.caption.visible = bool(Accessibility.options.captions)
	Accessibility.caption.position = previous_caption_rect.position
	Accessibility.caption.size = previous_caption_rect.size
	if is_instance_valid(voice):
		voice.stop()
		voice.stream = null
