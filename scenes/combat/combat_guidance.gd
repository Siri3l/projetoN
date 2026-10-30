extends Control
## Short power pictures; winning choices appear only during retry assistance.
var presentation: Control
var game: Control
var power_panel: Panel
var power_title: Label
var enemy_cards: Array = []
var enemy_card_tray: Control
var shown_enemy := -1
var shown_style := ""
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
	power_panel.size = Vector2(324, 82)
	power_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power_panel.add_theme_stylebox_override("panel", host.box(Color("#eee8fa"), Color("#a38bc4")))
	add_child(power_panel)
	power_title = host.label(power_panel, Rect2(12, 8, 300, 66), "", 22)
	power_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemy_card_tray = Control.new()
	enemy_card_tray.name = "EnemyActionCards"
	enemy_card_tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(enemy_card_tray)
	host.stage_changed.connect(_stage_changed)

func _power_key() -> String:
	match game.current_enemy_index:
		0: return "COMBAT_POWER_JELLY"
		1, 2: return "COMBAT_POWER_ONE_MOVE"
		3: return "COMBAT_POWER_BAT"
		4: return "COMBAT_POWER_ONE_MOVE"
		5, 6: return "COMBAT_POWER_ONE_MOVE"
	return "COMBAT_POWER_BOSS"

func update_turn() -> void:
	power_title.text = _power_key()
	if shown_enemy != game.current_enemy_index or shown_style != GameData.combat_style:
		_build_enemy_cards()
	last_recommendations.clear()
	for card in presentation.cards:
		var result: String = game.check_result(card.action_id, game.planned_enemy_action) if card.visible else "derrota"
		var recommended: bool = GameData.combat_help_active(game.current_enemy_index) and result == "vitoria" and not card.broken
		card.set_hint(recommended)
		if recommended:
			last_recommendations.append(card.action_id)

func possible_actions() -> Array:
	return game.ROSTER.possible_actions(game.current_enemy_index)

func _build_enemy_cards() -> void:
	shown_enemy = game.current_enemy_index
	shown_style = GameData.combat_style
	for card in enemy_cards:
		enemy_card_tray.remove_child(card)
		card.queue_free()
	enemy_cards.clear()
	var options := possible_actions()
	for i in range(options.size()):
		var card := preload("res://scenes/combat/action_card.gd").new()
		card.name = "EnemyCard_" + options[i]
		enemy_card_tray.add_child(card)
		card.configure(options[i], game.action_names[options[i]])
		card.key_label.hide()
		card.focus_mode = Control.FOCUS_NONE
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.set_locked(true)
		card.size = Vector2(176, 164)
		card.scale = Vector2(.75, .75)
		card.position = Vector2(1140 - options.size() * 132 - (options.size() - 1) * 8 + i * 140, 432)
		card.caption.add_theme_font_size_override("font_size", 24)
		var enemy_style = card.box(Color("#ffe1e1"), Color("#c83142"), 7)
		for state in ["normal", "disabled"]:
			card.add_theme_stylebox_override(state, enemy_style)
		card.caption.add_theme_color_override("font_color", Color("#9f2435"))
		enemy_cards.append(card)

func _stage_changed(stage: String) -> void:
	power_panel.visible = stage in ["ready", "intro", "shuffle"]
	enemy_card_tray.visible = stage in ["ready", "intro", "shuffle"]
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
