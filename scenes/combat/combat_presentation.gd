extends Control

const SHAPES = preload("res://scripts/ui_shapes.gd")

signal stage_changed(stage: String)
signal impact_reached

const INK := Color("#26374b")
const WIN := Color("#27865e")
const LOSE := Color("#c65d60")
const DRAW := Color("#a37b2d")
const POSITIVE := preload("res://audio/ui/UI SFX_FEEDBACK_Positive.ogg")
const NEGATIVE := preload("res://audio/ui/UI SFX_FEEDBACK_Negative.ogg")
const LEVEL_UP := preload("res://audio/ui/level_up.ogg")
const DRAW_SOUND := preload("res://audio/combat/draw_chime.wav")
const LION_ROAR := preload("res://audio/combat/lion_roar.wav")
const ROARING_LION := preload("res://assets/enemies/lion_king_roar.svg")
const VORTEX_CENTER := Vector2(620, 365)
const VORTEX_SQUASH := Vector2(1.0, .56)

var game: Control
var cards: Array = []
var card_order: Array[int] = [0, 1, 2, 3, 4]
var hero: Node2D
var fighter_sprite: Sprite2D
var outdoor_arena := false
var vortex_strength := 0.0
var enemy: Sprite2D
var hero_home: Vector2
var enemy_home: Vector2
var enemy_scale: Vector2
var overlay: Control
var status_panel: Panel
var status_title: Label
var status_detail: Label
var hint: Label
var progress: Label
var duel: Control
var your_choice: TextureRect
var their_choice: TextureRect
var cue: Label
var audio: AudioStreamPlayer
var guidance: Control
var result_picture: TextureRect
var last_result_sound: AudioStream
var choice_instruction: Label
var lost_heart_picture: TextureRect
var belt_hud: Control
var status_tween: Tween
var bonus_button: Button
var bonus_count: Label

func _exit_tree() -> void:
	if is_instance_valid(audio):
		audio.stop()
		audio.stream = null
var current_stage := "intro"
var idle_time := 0.0
var pulse := 0.0
var hero_pose: Array = [0, 0, 0, 0, 0, 0, 0]


func build(controller: Control) -> void:
	game = controller
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero = game.get_node("Arena/PlayerArea/Player")
	enemy = game.get_node("Arena/EnemyArea/EnemyVisual")
	overlay = Control.new()
	overlay.name = "CombatFeedback"
	game.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 20
	var card_tray := Control.new()
	card_tray.name = "ActionCards"
	overlay.add_child(card_tray)
	card_tray.position = Vector2(24, 496)
	card_tray.size = Vector2(1104, 218)
	card_tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in range(5):
		var card := preload("res://scenes/combat/action_card.gd").new()
		card.name = "ActionCard%d" % (i + 1)
		card_tray.add_child(card)
		card.pressed.connect(func(): game.choose_action(card.action_id))
		cards.append(card)
	choice_instruction = label(overlay, Rect2(340, 492, 300, 40), "COMBAT_CHOOSE_CARD", 22)
	choice_instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	choice_instruction.hide()
	bonus_button = Button.new()
	bonus_button.name = "BonusCard"
	bonus_button.position = Vector2(118, 450)
	bonus_button.size = Vector2(190, 42)
	bonus_button.icon = preload("res://assets/combat/burst.svg")
	bonus_button.expand_icon = true
	bonus_button.add_theme_constant_override("icon_max_width", 24)
	preload("res://menu/menu_look.gd").button(bonus_button, Color("#f5d478"))
	for state in ["normal", "hover", "pressed", "focus"]:
		var bonus_style := bonus_button.get_theme_stylebox(state).duplicate() as StyleBoxFlat
		bonus_style.content_margin_top = 4
		bonus_style.content_margin_bottom = 4
		bonus_button.add_theme_stylebox_override(state, bonus_style)
	bonus_button.tooltip_text = "COMBAT_BONUS_HINT"
	bonus_button.toggle_mode = true
	bonus_button.pressed.connect(game.use_bonus_card)
	overlay.add_child(bonus_button)
	bonus_button.add_theme_font_size_override("font_size", 18)
	bonus_button.size = Vector2(190, 42)
	bonus_count = label(bonus_button, Rect2(140, 1, 44, 24), "", 15)
	bonus_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	refresh_bonus()
	progress = label(overlay, Rect2(380, 24, 200, 48), "", 24)
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress.hide()
	belt_hud = preload("res://scenes/combat/belt_progress.gd").new()
	belt_hud.position = Vector2(290, 8)
	overlay.add_child(belt_hud)
	hint = label(overlay, Rect2(48, 451, 1056, 40), "", 18)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_panel = Panel.new()
	overlay.add_child(status_panel)
	status_panel.position = Vector2(360, 242)
	status_panel.size = Vector2(432, 190)
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_panel.add_theme_stylebox_override("panel", box(Color("#fffdfa"), Color("#d8caa9")))
	result_picture = icon(status_panel, Rect2(158, 4, 116, 87), "result_draw")
	result_picture.hide()
	lost_heart_picture = icon(overlay, Rect2(300, 132, 52, 52), "heart_lost")
	lost_heart_picture.hide()
	status_title = label(status_panel, Rect2(12, 91, 408, 44), "COMBAT_RESULT", 32)
	status_title.add_theme_font_override("font", Accessibility.interface_font)
	status_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	status_title.clip_text = true
	status_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	status_detail = label(status_panel, Rect2(14, 137, 404, 49), "COMBAT_WATCH_OPPONENT", 22)
	status_detail.add_theme_font_override("font", Accessibility.interface_font)
	status_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_detail.clip_text = true
	status_detail.max_lines_visible = 2
	duel = Control.new()
	overlay.add_child(duel)
	duel.position = Vector2(400, 104)
	duel.size = Vector2(352, 106)
	duel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	your_choice = icon(duel, Rect2(24, 8, 72, 72), "soco")
	their_choice = icon(duel, Rect2(256, 8, 72, 72), "soco")
	var vs := label(duel, Rect2(126, 20, 100, 48), "VS", 28)
	vs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label(duel, Rect2(0, 79, 120, 28), "COMBAT_YOU", 16).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label(duel, Rect2(204, 79, 176, 28), "COMBAT_OPPONENT", 16).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	duel.hide()
	cue = label(overlay, Rect2(546, 249, 60, 66), "", 32)
	cue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cue.hide()
	audio = AudioStreamPlayer.new()
	audio.bus = "SFX"
	audio.volume_db = -12
	add_child(audio)
	guidance = preload("res://scenes/combat/combat_guidance.gd").new()
	guidance.name = "PictureGuidance"
	overlay.add_child(guidance)
	guidance.build(self)
	_layout()
	queue_redraw()


func box(color: Color, outline := Color.TRANSPARENT) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = outline
	style.set_border_width_all(3)
	style.set_corner_radius_all(20)
	return style


func label(parent: Node, rect: Rect2, text_key: String, font_size: int) -> Label:
	var node := Label.new()
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	node.text = text_key
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_font_override("font", Accessibility.interface_font)

	node.add_theme_color_override("font_color", INK)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


func icon(parent: Node, rect: Rect2, action: String) -> TextureRect:
	var node := TextureRect.new()
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	node.texture = load("res://assets/combat/%s.svg" % action)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


func rect(node: Control, bounds: Rect2) -> void:
	node.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	node.position = bounds.position
	node.size = bounds.size


func _layout() -> void:
	game.get_node("Background").color = Color("#fff6e6")
	var top := game.get_node("TopBar") as HBoxContainer
	top.custom_minimum_size.y = 60
	rect(top, Rect2(24, 8, 1116, 64))
	game.get_node("TopBar/Title").add_theme_font_size_override("font_size", 28)
	var back := game.get_node("TopBar/BackButton") as Button
	preload("res://menu/menu_look.gd").close_button(back, "KEY_COMBAT_QUIT")
	rect(game.get_node("Arena"), Rect2(24, 96, 1104, 350))
	for side in ["PlayerArea", "EnemyArea"]:
		var area := game.get_node("Arena/" + side) as Control
		area.custom_minimum_size = Vector2.ZERO
		rect(area, Rect2(0 if side == "PlayerArea" else 704, 0, 400, 340))
		var name_label := area.get_node("PlayerName" if side == "PlayerArea" else "EnemyName") as Label
		rect(name_label, Rect2(0, 0, 400, 38))
		var hearts := area.get_node("PlayerLives" if side == "PlayerArea" else "EnemyLives") as HBoxContainer
		rect(hearts, Rect2(84, 42, 232, 32))
		hearts.alignment = BoxContainer.ALIGNMENT_CENTER
	hero.position = Vector2(115, 150)
	hero.scale = Vector2(.30, .30)
	enemy.position = Vector2(200, 250)
	hero_home = hero.position
	enemy_home = enemy.position
	game.get_node("Arena/EnemyArea/EnemyAction").hide()
	game.get_node("Arena/ResultLabel").hide()
	# Retain the original controls and paths for compatibility; the visual cards
	# forward the same actions to the existing controller.
	game.get_node("CardArea").hide()
	for card in cards:
		card.custom_minimum_size = Vector2(176, 218)
		card.size = Vector2(176, 218)
		card.picture.position = Vector2(12, 12)
		card.picture.size = Vector2(152, 152)
		card.caption.position = Vector2(8, 166)
		card.caption.size = Vector2(160, 48)
		card.pivot_offset = card.size / 2.0
		card.set_anchors_preset(Control.PRESET_TOP_LEFT)
	set_card_order(card_order, false)


func configure_actions(classic_hand := false) -> void:
	var boss: bool = game.current_enemy_index == game.BOSS_INDEX
	var reveal_classics: bool = boss and (classic_hand or game.boss_intro_done)
	for i in range(cards.size()):
		var id: String = game.rps_actions[i] if reveal_classics and i < 3 else game.actions[i]
		cards[i].configure(id, game.action_names[id], true)
		if reveal_classics and i >= 3:
			cards[i].broken = true
			cards[i].hide()
	set_card_order([0, 1, 2] if reveal_classics else [0, 1, 2, 3, 4], false)
	set_cards_locked(game.round_processing)


func set_enemy(index: int) -> void:
	# The original jellyfish drawing includes white paper. Cut that paper out
	# at display time so it cannot cover the athlete during a close clash.
	if index == 0:
		var cutout := ShaderMaterial.new()
		cutout.shader = preload("res://scenes/combat/paper_cutout.gdshader")
		enemy.material = cutout
	else:
		enemy.material = null
	var dimensions := enemy.texture.get_size()
	var extent := 290.0 if index == game.BOSS_INDEX else 190.0
	enemy_home.y = 185.0 if index == game.BOSS_INDEX else 230.0
	game.get_node("Arena/EnemyArea/EnemyName").position.y = -16 if index == game.BOSS_INDEX else 0
	game.get_node("Arena/EnemyArea/EnemyLives").position.y = 20 if index == game.BOSS_INDEX else 42
	var factor: float = minf(extent / dimensions.x, extent / dimensions.y)
	enemy_scale = Vector2.ONE * factor
	enemy.scale = enemy_scale
	enemy.rotation = 0
	enemy.modulate = Color.WHITE
	enemy.position = enemy_home
	hero.position = hero_home
	hero.modulate = Color.WHITE
	hero.reset_pose()
	hero_pose = [0, 0, 0, 0, 0, 0, 0]
	var active: Array[int] = game.ROSTER.active_indices()
	outdoor_arena = active.find(index) >= ceili(active.size() / 2.0)
	queue_redraw()
	progress.text = "%d / %d" % [active.find(index) + 1, active.size()]

	hint.text = ""
	duel.hide()
	result_picture.hide()
	set_status("COMBAT_RESULT", "COMBAT_WATCH_OPPONENT", Color("#c7b987"))


func _draw() -> void:
	if outdoor_arena:
		draw_texture_rect(preload("res://assets/combat/outdoor_mat.svg"), Rect2(24, 96, 1104, 350), false)
	else:
		box(Color("#f5ead6")).draw(get_canvas_item(), Rect2(24, 96, 1104, 350))
		draw_texture_rect(SHAPES.DISK, Rect2(96, 373, 960, 68), false, Color("#d9cbb0"))
		draw_texture_rect(SHAPES.DISK, Rect2(136, 376, 880, 62), false, Color("#e7dcc7"))
	if vortex_strength > 0.0:
		_draw_vortex()
	if current_stage in ["approach", "windup"]:
		draw_arc(Vector2(576, 282), 49, -PI / 2, -PI / 2 + TAU * pulse, 48, Color("#cfaa57"), 7, true)


func _process(delta: float) -> void:
	if not is_instance_valid(game):
		return
	idle_time += delta
	if current_stage == "approach":
		cue.text = str(clampi(3 - int(pulse * 3), 1, 3))
	if current_stage == "ready":
		match game.current_enemy_index:
			0:
				enemy.position.y = enemy_home.y + sin(idle_time * 2.5) * 6
				enemy.scale = enemy_scale * Vector2(1 + sin(idle_time * 2.5) * .035, 1 - sin(idle_time * 2.5) * .035)
			1:
				enemy.rotation = sin(idle_time * 2.0) * .04
			2:
				enemy.scale = enemy_scale * (1 + sin(idle_time * 1.5) * .018)
			3:
				enemy.position.y = enemy_home.y - 20 + sin(idle_time * 6.0) * 10
				enemy.scale.x = enemy_scale.x * (.95 + sin(idle_time * 9.0) * .1)
			_:
				enemy.scale = enemy_scale * (1 + sin(idle_time * 1.6) * .025)
	queue_redraw()


func stage(value: String) -> void:
	current_stage = value
	choice_instruction.hide()
	refresh_bonus()
	if value != "feedback":
		lost_heart_picture.hide()
	stage_changed.emit(value)


func set_cards_locked(locked: bool, selected_action := "") -> void:
	for card in cards:
		if card.broken:
			card.set_locked(true)
			continue
		card.set_selected(card.action_id == selected_action)
		card.set_locked(locked, not selected_action.is_empty())


func set_status(title_key: String, detail: String, color: Color) -> void:
	if current_stage != "feedback":
		Accessibility.announce(tr(title_key) + (". " + tr(detail) if not detail.is_empty() else ""))
	status_title.size = Vector2(408, 44)
	status_detail.position = Vector2(14, 137)
	status_detail.size = Vector2(404, 49)
	result_picture.hide()
	if current_stage in ["shuffle", "announcement"]:
		var picture_name := "power_shuffle" if current_stage == "shuffle" else ("result_win" if color == WIN else "result_lose")
		result_picture.texture = load("res://assets/combat/%s.svg" % picture_name)
		result_picture.show()
	status_panel.show()
	status_title.text = title_key
	status_detail.text = detail
	status_detail.visible = not detail.is_empty()
	status_panel.size.y = 154.0 if detail.is_empty() else 190.0
	status_panel.add_theme_stylebox_override("panel", box(color.lightened(.87), color))
	status_title.add_theme_color_override("font_color", color.darkened(.15))
	status_panel.pivot_offset = status_panel.size / 2.0
	status_panel.scale = Vector2(.92, .92)
	if status_tween and status_tween.is_running():
		status_tween.kill()
	status_tween = create_tween()
	status_tween.tween_property(status_panel, "scale", Vector2.ONE, .2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func play_sound(stream: AudioStream, pitch := 1.0) -> void:
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.play()


func set_card_order(order: Array, animate := true) -> void:
	card_order.assign(order)
	var start := 0.0
	var tween := create_tween().set_parallel()
	for i in range(order.size()):
		var card = cards[order[i]]
		card.key_label.text = str(i + 1)
		var target := Vector2(start + i * 190, 0)
		if animate:
			tween.tween_property(card, "position", target, .45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		else:
			card.position = target
	if animate:
		await tween.finished
	else:
		tween.kill()


func shuffle_cards() -> void:
	stage("shuffle")

	set_cards_locked(true)
	set_status("COMBAT_BAT_SHUFFLE", "COMBAT_BAT_REMEMBER", Color("#8b6db3"))
	var order := card_order.duplicate()
	order.shuffle()
	if order == card_order:
		order.append(order.pop_front())
	await set_card_order(order)


func enemy_intro(index: int) -> void:
	stage("intro")
	set_cards_locked(true)
	if index == game.BOSS_INDEX:
		await _boss_intro()
		return
	enemy.modulate.a = 0
	enemy.position = enemy_home + Vector2(70, -35 if index == 3 else 0)
	var entry := create_tween().set_parallel()
	entry.tween_property(enemy, "modulate:a", 1.0, .35)
	entry.tween_property(enemy, "position", enemy_home, .5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await entry.finished
	if index == 3:
		await shuffle_cards()


func _boss_intro() -> void:
	var reduced := bool(Accessibility.options.reduced_motion)
	var resting_texture := enemy.texture
	status_panel.hide()
	enemy.modulate.a = 0.0
	if not reduced:
		enemy.position = enemy_home + Vector2(110, 18)
		enemy.scale = enemy_scale * .72
	var entrance := create_tween().set_parallel()
	entrance.tween_property(enemy, "modulate:a", 1.0, .26 if reduced else .48)
	if not reduced:
		entrance.tween_property(enemy, "position", enemy_home, .54).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		entrance.tween_property(enemy, "scale", enemy_scale, .54).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await entrance.finished

	stage("boss_break")
	DisplayServer.tts_stop()
	enemy.texture = ROARING_LION
	play_sound(LION_ROAR)
	if reduced:
		await get_tree().create_timer(LION_ROAR.get_length()).timeout
		configure_actions(true)
	else:
		var roar := create_tween()
		roar.tween_property(enemy, "position", enemy_home + Vector2(-36, 0), .19).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		roar.parallel().tween_property(enemy, "scale", enemy_scale * Vector2(1.14, 1.06), .19)
		roar.tween_property(enemy, "rotation", -.065, .11)
		roar.tween_property(enemy, "rotation", .045, .11)
		roar.tween_property(enemy, "rotation", 0.0, .14)
		roar.parallel().tween_property(enemy, "position", enemy_home, .22)
		roar.parallel().tween_property(enemy, "scale", enemy_scale, .22)
		var swirl := create_tween()
		swirl.tween_property(self, "vortex_strength", 1.0, .32)
		await _move_vortex_hand(true)
		configure_actions(true)
		await _move_vortex_hand(false)
		var calm := create_tween()
		calm.tween_property(self, "vortex_strength", 0.0, .22)
		await calm.finished
	enemy.texture = resting_texture
	set_status("COMBAT_THREE_CARDS", "COMBAT_HINT_MUFASA", Color("#bb833b"))
	await get_tree().create_timer(.5).timeout


func _move_vortex_hand(inward: bool) -> void:
	var motion := create_tween().set_parallel()
	for i in range(card_order.size()):
		var card := cards[card_order[i]] as Control
		var center: Vector2 = card.get_parent().get_global_transform().affine_inverse() * (overlay.get_global_transform() * VORTEX_CENTER)
		var slot := card.position
		_vortex_card(0.0, card, slot, center, inward)
		motion.tween_method(_vortex_card.bind(card, slot, center, inward), 0.0, 1.0, .98 if inward else .8).set_delay(i * .045).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await motion.finished


func _vortex_card(weight: float, card: Control, slot: Vector2, center: Vector2, inward: bool) -> void:
	var progress := weight if inward else 1.0 - weight
	var spin := TAU * .63 * progress
	var arm := (slot + card.pivot_offset - center) / VORTEX_SQUASH
	card.position = center + arm.rotated(spin) * VORTEX_SQUASH * (1.0 - progress) - card.pivot_offset
	card.rotation = spin
	card.scale = Vector2.ONE * lerpf(1.0, .07, progress)
	card.modulate.a = 1.0 - smoothstep(.63, 1.0, progress)


func _draw_vortex() -> void:
	var palette := [Color("#d27d35"), Color("#f7c652"), Color("#9670bb")]
	for arm in range(palette.size()):
		var points := PackedVector2Array()
		for step in range(39):
			var progress := step / 38.0
			var angle := idle_time * 5.6 + arm * TAU / palette.size() + progress * TAU * 1.14
			var radius := lerpf(8.0, 161.0, progress) * vortex_strength
			points.append(VORTEX_CENTER + Vector2.from_angle(angle) * radius * VORTEX_SQUASH)
		var tint: Color = palette[arm]
		tint.a = vortex_strength * .88
		draw_polyline(points, tint, 6.0, true)


func play_contact(player_action: String, enemy_action: String) -> void:
	stage("approach")
	result_picture.hide()
	status_panel.hide()
	duel.hide()
	your_choice.texture = load("res://assets/combat/%s.svg" % player_action)
	their_choice.texture = load("res://assets/combat/%s.svg" % enemy_action)
	cue.text = "COMBAT_READY_CUE"
	cue.show()
	pulse = 0
	var approach := create_tween().set_parallel()
	approach.tween_property(hero, "position", hero_home + Vector2(280, 0), .65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(self, "pulse", 1.0, .65)
	var target := enemy_home + Vector2(-250, -30 if game.current_enemy_index == 3 else 0)
	var enemy_track := create_tween()
	match game.current_enemy_index:
		0:
			enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-125, -50), .3)
			enemy_track.tween_property(enemy, "position", target, .35)
		1:
			for i in range(4):
				var wave := 0 if i == 3 else (9 if i % 2 == 0 else -9)
				enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-62.5 * (i + 1), wave), .1625)
		2:
			for i in range(2):
				enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-125 * i - 62.5, -22), .16)
				enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-125 * (i + 1), 0), .165)
		3:
			enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-130, -90), .3)
			enemy_track.tween_property(enemy, "position", target, .35)
		_:
			enemy_track.tween_property(enemy, "position", target, .65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await approach.finished
	if enemy_track.is_running():
		await enemy_track.finished
	enemy.position = target
	await get_tree().process_frame
	stage("windup")
	cue.text = "!"
	var pose := _action_pose(player_action)
	var attack := create_tween().set_parallel()
	attack.tween_method(_pose.bind(hero_pose.duplicate(), pose), 0.0, 1.0, .22)
	hero_pose = pose
	attack.tween_property(hero, "position:x", hero.position.x + 24, .22)
	match game.current_enemy_index:
		0:
			attack.tween_property(enemy, "scale", enemy_scale * Vector2(1.25, .8), .22)
		1:
			attack.tween_property(enemy, "scale", enemy_scale * Vector2(1.25, .8), .22)
			_ring(hero.global_position + Vector2(85, 125), Color("#78b78d"))
		2:
			attack.tween_property(enemy, "rotation", -.18, .22)
		3:
			attack.tween_property(enemy, "rotation", -.3, .22)
		_:
			attack.tween_property(enemy, "scale", enemy_scale * 1.12, .22)
	attack.tween_property(enemy, "position:x", enemy.position.x - 30, .22)
	await attack.finished
	cue.hide()
	stage("impact")
	_burst(Vector2(576, 314))
	impact_reached.emit()


func _action_pose(action: String) -> Array:
	if action not in ["pedra", "papel", "tesoura"]:
		return preload("res://scenes/combat/avatar_art.gd").pose(action)
	match action:
		"soco", "pedra": return [.08, .4, -1.55, 0, 0, 0, 0]
		"chute": return [-.12, 1.3, -1, 0, -1.35, 0, -10]
		"defesa", "papel": return [0, 2.3, -2.3, 0, 0, 0, 0]
		"esquiva": return [-.4, 1.4, -.8, -.15, .15, -30, 25]
		"agarre", "tesoura": return [.1, -1.1, -1.6, 0, 0, 0, 0]
	return [0, 0, 0, 0, 0, 0, 0]


func _pose(weight: float, from: Array, target: Array) -> void:
	hero._blend_pose(weight, from, target, "combat")
	if is_instance_valid(fighter_sprite):
		fighter_sprite.rotation = lerpf(from[0], target[0], weight)
		fighter_sprite.position.y = 318 + lerpf(from[6], target[6], weight)


func _burst(center: Vector2) -> void:
	var burst := icon(overlay, Rect2(center - Vector2(70, 70), Vector2(140, 140)), "burst")
	burst.pivot_offset = Vector2(70, 70)
	burst.modulate = Color("#f4cf74")
	burst.scale = Vector2(.2, .2)
	var tween := create_tween().set_parallel()
	tween.tween_property(burst, "scale", Vector2(1.35, 1.35), .35)
	tween.tween_property(burst, "modulate:a", 0.0, .4)
	tween.chain().tween_callback(burst.queue_free)


func _ring(center: Vector2, color: Color) -> void:
	var ring := Sprite2D.new()
	ring.texture = SHAPES.RING
	ring.scale = Vector2(140, 56) / ring.texture.get_size()
	ring.modulate = color
	overlay.add_child(ring)
	ring.position = center
	var tween := create_tween().set_parallel()
	tween.tween_property(ring, "scale:x", ring.scale.x * .7, .4)
	tween.tween_property(ring, "modulate:a", 0.0, .5)
	tween.chain().tween_callback(ring.queue_free)


func play_result(result: String, player_action: String, enemy_action: String) -> void:
	stage("reaction")
	var victim: Node2D = enemy if result == "vitoria" else hero
	var reaction := create_tween()
	if result != "empate":
		var base := victim.position
		reaction.tween_property(victim, "modulate", Color("#ef9f9f"), .08)
		reaction.parallel().tween_property(victim, "position:x", base.x + (18 if victim == enemy else -18), .08)
		reaction.tween_property(victim, "position:x", base.x - (8 if victim == enemy else -8), .08)
		reaction.tween_property(victim, "modulate", Color.WHITE, .12)
	else:
		reaction.tween_property(hero, "position:x", hero.position.x - 18, .15)
		reaction.parallel().tween_property(enemy, "position:x", enemy.position.x + 18, .15)
	await reaction.finished
	stage("return")
	var retreat := create_tween().set_parallel()
	retreat.tween_property(hero, "position", hero_home, .4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	retreat.tween_property(enemy, "position", enemy_home, .4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	retreat.tween_property(enemy, "scale", enemy_scale, .4)
	retreat.tween_property(enemy, "rotation", 0.0, .4)
	retreat.tween_method(_pose.bind(hero_pose.duplicate(), [0, 0, 0, 0, 0, 0, 0]), 0.0, 1.0, .3)
	await retreat.finished
	hero.reset_pose()
	hero_pose = [0, 0, 0, 0, 0, 0, 0]
	stage("feedback")
	var color := Accessibility.feedback_color(result == "vitoria") if result != "empate" else DRAW
	var title_key: String = {"vitoria": "COMBAT_SPOKEN_WIN", "derrota": "COMBAT_SPOKEN_LOSE", "empate": "COMBAT_SPOKEN_DRAW"}[result]
	duel.hide()
	set_status(title_key, "", color)
	status_detail.hide()
	result_picture.texture = load("res://assets/combat/result_%s.svg" % {"vitoria": "win", "empate": "draw", "derrota": "lose"}[result])
	result_picture.show()
	for card in cards:
		if card.selected:
			card.add_theme_stylebox_override("disabled", card.box(color.lightened(.82), color, 5))
	last_result_sound = POSITIVE if result == "vitoria" else (NEGATIVE if result == "derrota" else DRAW_SOUND)
	play_sound(last_result_sound)
	var spoken_duration: float = guidance.play_result(result)
	await get_tree().create_timer(maxf(2.0, spoken_duration + .2)).timeout


func animate_lost_heart(heart: Control) -> void:
	heart.texture = preload("res://assets/combat/heart_lost.svg")
	heart.pivot_offset = heart.size / 2.0
	var tween := create_tween()
	tween.tween_property(heart, "scale", Vector2(1.35, 1.35), .14)
	tween.tween_property(heart, "rotation", -.2, .08)
	tween.tween_property(heart, "rotation", .2, .08)
	tween.tween_property(heart, "rotation", 0.0, .08)
	tween.tween_property(heart, "scale", Vector2(.15, .15), .32)
	tween.parallel().tween_property(heart, "modulate:a", 0.0, .32)
	tween.chain().tween_callback(heart.hide)

func refresh_bonus() -> void:
	if not is_instance_valid(bonus_button):
		return
	bonus_button.visible = GameData.combat_bonus_cards > 0
	bonus_button.disabled = current_stage != "ready" or game.round_processing
	bonus_button.set_pressed_no_signal(game.bonus_armed)
	bonus_button.text = tr("COMBAT_BONUS_DAMAGE")
	bonus_count.text = "×%d" % GameData.combat_bonus_cards


func ready_for_choice() -> void:
	stage("ready")
	set_cards_locked(false)


func announce(title: String, detail: String, color: Color) -> void:
	stage("announcement")
	set_cards_locked(true)
	set_status(title, detail, color)
	play_sound(LEVEL_UP if color == WIN else NEGATIVE)
	await get_tree().create_timer(1.0).timeout
