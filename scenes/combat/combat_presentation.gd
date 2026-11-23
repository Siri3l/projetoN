extends Control

const ART := preload("res://scripts/svg_art.gd")
const SVG_STYLE := preload("res://scripts/svg_style.gd")
const INDOOR_MAT := preload("res://assets/environments/combat/indoor_mat.svg")
const OUTDOOR_MAT := preload("res://assets/environments/combat/outdoor_mat.svg")

const SHAPES = preload("res://scripts/ui_shapes.gd")
const CARD_THEME = preload("res://scenes/combat/card_theme.gd")
const ACTION_CARD = preload("res://scenes/combat/action_card.gd")
const ENEMY_MOTION = preload("res://scenes/combat/enemy_motion.gd")

signal stage_changed(stage: String)
signal impact_reached

const INK := Color("#26374b")
const WIN := Color("#27865e")
const LOSE := Color("#c65d60")
const DRAW := Color("#a37b2d")
const POSITIVE: AudioStream = preload("res://audio/ui/UI SFX_FEEDBACK_Positive.ogg")
const NEGATIVE: AudioStream = preload("res://audio/ui/UI SFX_FEEDBACK_Negative.ogg")
const LEVEL_UP := preload("res://audio/ui/level_up.ogg")
const DRAW_SOUND: AudioStream = preload("res://audio/combat/draw_chime.wav")
const LION_ROAR := preload("res://audio/combat/lion_roar.wav")
const ROARING_LION := preload("res://assets/combat/enemies/lion_king_roar.svg")
const VORTEX_CENTER := Vector2(620, 365)
const VORTEX_SQUASH := Vector2(1.0, .56)

var game: Control
var cards: Array = []
var card_order: Array[int] = [0, 1, 2, 3, 4]
var hero: Node2D
var fighter_sprite: Sprite2D
var arena_art: TextureRect
var countdown_ring: TextureProgressBar
var vortex_art: TextureRect
var vortex_strength := 0.0
var enemy: Sprite2D
var enemy_motion: Node2D
var fighter_motion: Node2D
var hero_home: Vector2
var enemy_home: Vector2
var enemy_scale: Vector2
var overlay: Control
var status_panel: Panel
var status_title: Label
var status_detail: Label
var cue: Label
var audio: AudioStreamPlayer
var guidance: Control
var result_picture: TextureRect
var comparison: Control
var comparison_cards: Array[Panel] = []
var last_result_sound: AudioStream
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
	arena_art = ART.place(self, INDOOR_MAT, Rect2(24, 96, 1104, 350))
	vortex_art = ART.place(self, preload("res://assets/combat/effects/vortex.svg"), Rect2(VORTEX_CENTER - Vector2(170, 170), Vector2(340, 340)))
	vortex_art.pivot_offset = vortex_art.size / 2.0
	vortex_art.hide()
	countdown_ring = TextureProgressBar.new()
	countdown_ring.texture_progress = preload("res://assets/combat/effects/countdown_ring.svg")
	countdown_ring.fill_mode = TextureProgressBar.FILL_CLOCKWISE
	countdown_ring.position = Vector2(520, 226)
	countdown_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	countdown_ring.hide()
	add_child(countdown_ring)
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
	bonus_button = Button.new()
	bonus_button.name = "BonusCard"
	bonus_button.position = Vector2(118, 450)
	bonus_button.size = Vector2(190, 42)
	bonus_button.icon = preload("res://assets/combat/icons/burst.svg")
	bonus_button.expand_icon = true
	bonus_button.add_theme_constant_override("icon_max_width", 24)
	preload("res://scenes/menu/menu_look.gd").button(bonus_button, Color("#f5d478"))
	for state in ["normal", "hover", "pressed", "focus"]:
		var bonus_style := bonus_button.get_theme_stylebox(state)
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
	belt_hud = preload("res://scenes/combat/belt_progress.gd").new()
	belt_hud.position = Vector2(290, 8)
	overlay.add_child(belt_hud)
	status_panel = Panel.new()
	overlay.add_child(status_panel)
	status_panel.position = Vector2(360, 242)
	status_panel.size = Vector2(432, 190)
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_panel.add_theme_stylebox_override("panel", box(Color("#fffdfa"), Color("#d8caa9")))
	result_picture = icon(status_panel, Rect2(158, 4, 116, 87), "result_draw")
	result_picture.hide()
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
	_build_comparison()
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


func box(color: Color, outline := Color.TRANSPARENT) -> SVG_STYLE:
	return SVG_STYLE.new(color, outline, 3, 20)


func label(parent: Node, bounds: Rect2, text_key: String, font_size: int) -> Label:
	var node := Label.new()
	parent.add_child(node)
	node.position = bounds.position
	node.size = bounds.size
	node.text = text_key
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_font_override("font", Accessibility.interface_font)

	node.add_theme_color_override("font_color", INK)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


func icon(parent: Node, bounds: Rect2, action: String) -> TextureRect:
	var node := TextureRect.new()
	parent.add_child(node)
	node.position = bounds.position
	node.size = bounds.size
	node.texture = load("res://assets/combat/icons/%s.svg" % action)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


func rect(node: Control, bounds: Rect2) -> void:
	node.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	node.position = bounds.position
	node.size = bounds.size


func _layout() -> void:
	game.get_node("Background").self_modulate = Color("#fff6e6")
	var top := game.get_node("TopBar") as HBoxContainer
	top.custom_minimum_size.y = 60
	rect(top, Rect2(24, 8, 1116, 64))
	game.get_node("TopBar/Title").add_theme_font_size_override("font_size", 28)
	var back := game.get_node("TopBar/BackButton") as Button
	preload("res://scenes/menu/menu_look.gd").close_button(back, "KEY_COMBAT_QUIT")
	preload("res://scenes/combat/combat_rules.gd").install(game, top, back)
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
		cards[i].configure(id, true)
		if reveal_classics and i >= 3:
			cards[i].broken = true
			cards[i].hide()
	set_card_order([0, 1, 2] if reveal_classics else [0, 1, 2, 3, 4], false)
	set_cards_locked(game.round_processing)


func set_enemy(index: int) -> void:
	if is_instance_valid(enemy_motion):
		enemy_motion.hide()
		enemy_motion.queue_free()
		enemy_motion = null
	enemy.self_modulate = Color.WHITE
	enemy_motion = ENEMY_MOTION.attach(enemy, game.enemy_entry().id, true)
	if is_instance_valid(fighter_sprite) and not is_instance_valid(fighter_motion):
		var fighter: Dictionary = game.ROSTER.entry(GameData.combat_fighter, GameData.combat_style)
		fighter_motion = ENEMY_MOTION.attach(fighter_sprite, fighter.id, false)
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
	arena_art.texture = OUTDOOR_MAT if active.find(index) >= ceili(active.size() / 2.0) else INDOOR_MAT

	result_picture.hide()
	set_status("COMBAT_RESULT", "COMBAT_WATCH_OPPONENT", Color("#c7b987"))


func _process(delta: float) -> void:
	if not is_instance_valid(game):
		return
	idle_time += delta
	countdown_ring.visible = current_stage in ["approach", "windup"]
	countdown_ring.value = pulse * 100.0
	vortex_art.visible = vortex_strength > 0.0
	vortex_art.rotation = idle_time * 5.6
	vortex_art.scale = VORTEX_SQUASH * maxf(.01, vortex_strength)
	vortex_art.self_modulate.a = vortex_strength * .88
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
				var bob := sin(idle_time * 5.5) * 8 if not Accessibility.options.reduced_motion else 0.0
				enemy.position.y = enemy_home.y - 20 + bob
			_:
				enemy.scale = enemy_scale * (1 + sin(idle_time * 1.6) * .025)


func stage(value: String) -> void:
	current_stage = value
	for motion in [enemy_motion, fighter_motion]:
		if is_instance_valid(motion):
			motion.attacking = value in ["approach", "windup", "impact"]
	refresh_bonus()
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
	status_panel.position = Vector2(360, 242)
	status_panel.size.x = 432
	status_title.size = Vector2(408, 44)
	status_title.position = Vector2(12, 91)
	rect(result_picture, Rect2(158, 4, 116, 87))
	status_detail.position = Vector2(14, 137)
	status_detail.size = Vector2(404, 49)
	result_picture.hide()
	if current_stage in ["shuffle", "announcement"]:
		var picture_name := "power_shuffle" if current_stage == "shuffle" else ("result_win" if color == WIN else "result_lose")
		result_picture.texture = load("res://assets/combat/icons/%s.svg" % picture_name)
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


func play_contact(player_action: String) -> void:
	stage("approach")
	result_picture.hide()
	status_panel.hide()
	cue.text = "COMBAT_READY_CUE"
	cue.show()
	pulse = 0
	var approach := create_tween().set_parallel()
	approach.tween_property(hero, "position", hero_home + Vector2(280, 0), .65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(self, "pulse", 1.0, .65)
	var enemy_id: String = game.enemy_entry().id
	var target := enemy_home + Vector2(-250, -30 if enemy_id == "bat" else 0)
	var enemy_track := create_tween()
	match enemy_id:
		"jellyfish":
			enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-125, -50), .3)
			enemy_track.tween_property(enemy, "position", target, .35)
		"snake":
			for i in range(4):
				var wave := 0 if i == 3 else (9 if i % 2 == 0 else -9)
				enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-62.5 * (i + 1), wave), .1625)
		"dinosaur":
			for i in range(2):
				enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-125 * i - 62.5, -22), .16)
				enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-125 * (i + 1), 0), .165)
		"bat":
			enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-105, -102), .28).set_trans(Tween.TRANS_SINE)
			enemy_track.parallel().tween_property(enemy, "rotation", .15, .28)
			enemy_track.tween_property(enemy, "position", target, .37).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			enemy_track.parallel().tween_property(enemy, "rotation", -.22, .37)
		"rato":
			enemy_track.tween_property(enemy, "position", target, .65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		"gosma":
			enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-95, -65), .26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			enemy_track.tween_property(enemy, "position", target, .39).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		"galinha":
			for step in range(2):
				enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-125 * step - 65, -16), .15)
				enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-125 * (step + 1), 0), .175)
		"capoeirista":
			enemy_track.tween_property(enemy, "position", enemy_home + Vector2(-100, 12), .3)
			enemy_track.parallel().tween_property(enemy, "rotation", .14, .3)
			enemy_track.tween_property(enemy, "position", target, .35)
			enemy_track.parallel().tween_property(enemy, "rotation", -.18, .35)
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
	match enemy_id:
		"jellyfish":
			attack.tween_property(enemy, "scale", enemy_scale * Vector2(1.25, .8), .22)
		"snake":
			attack.tween_property(enemy, "scale", enemy_scale * Vector2(1.25, .8), .22)
			_ring(hero.global_position + Vector2(85, 125), Color("#78b78d"))
		"dinosaur":
			attack.tween_property(enemy, "rotation", -.18, .22)
		"bat":
			attack.tween_property(enemy, "rotation", -.3, .22)
		"rato":
			attack.tween_property(enemy, "rotation", -.13, .22)
		"gosma":
			attack.tween_property(enemy, "scale", enemy_scale * Vector2(1.26, .76), .22)
		"galinha":
			attack.tween_property(enemy, "rotation", -.27, .22)
		"capoeirista":
			attack.tween_property(enemy, "rotation", .25, .22)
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


func _build_comparison() -> void:
	comparison = Control.new()
	comparison.name = "RoundComparison"
	comparison.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(comparison)
	comparison.hide()
	for side in ["KEY_JOGADOR", "COMBAT_OPPONENT"]:
		var card := Panel.new()
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		comparison.add_child(card)
		card.size = Vector2(188, 214)
		card.pivot_offset = card.size / 2.0
		var side_label := label(card, Rect2(6, 6, 176, 32), side, 20)
		side_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var picture := icon(card, Rect2(27, 36, 134, 128), "result_draw")
		picture.name = "MoveIcon"
		var caption := label(card, Rect2(8, 165, 172, 40), "", 25)
		caption.name = "MoveName"
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		comparison_cards.append(card)


func _show_comparison(player_action: String, enemy_action: String, result: String) -> void:
	var positions := [Vector2(238, 173), Vector2(726, 173)]
	var actions := [player_action, enemy_action]
	var reduced: bool = Accessibility.options.reduced_motion
	var tween := create_tween().set_parallel()
	for i in range(comparison_cards.size()):
		var card := comparison_cards[i]
		var winner := (i == 0 and result == "vitoria") or (i == 1 and result == "derrota")
		var final_position: Vector2 = positions[i]
		if winner:
			final_position.y -= 10
		var accent: Color = ACTION_CARD.COLORS[actions[i]]
		var outline := accent.darkened(.33) if i == 0 else Color("#c83142")
		var frame := box(accent.lightened(.65), outline)
		frame.border_width = 6 if winner else 3
		card.add_theme_stylebox_override("panel", frame)
		card.get_node("MoveIcon").texture = load(CARD_THEME.texture_path(actions[i]))
		card.get_node("MoveName").text = CARD_THEME.title(actions[i])
		card.position = final_position if reduced else final_position + Vector2(-70 if i == 0 else 70, 20)
		card.scale = Vector2.ONE if reduced else Vector2(.75, .75)
		card.modulate.a = 0.0
		tween.tween_property(card, "modulate:a", 1.0, .15)
		if not reduced:
			tween.tween_property(card, "position", final_position, .29).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tween.tween_property(card, "scale", Vector2.ONE * (1.09 if winner else 1.0), .29).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	comparison.show()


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
	set_status(title_key, "", color)
	status_detail.hide()
	rect(status_panel, Rect2(449, 206, 254, 148))
	rect(status_title, Rect2(7, 93, 240, 44))
	rect(result_picture, Rect2(70, 4, 114, 88))
	status_panel.pivot_offset = status_panel.size / 2.0
	result_picture.texture = load("res://assets/combat/icons/result_%s.svg" % {"vitoria": "win", "empate": "draw", "derrota": "lose"}[result])
	result_picture.show()
	_show_comparison(player_action, enemy_action, result)
	for card in cards:
		if card.selected:
			card.add_theme_stylebox_override("disabled", card.box(card.accent.lightened(.65), color, 5))
	last_result_sound = POSITIVE if result == "vitoria" else (NEGATIVE if result == "derrota" else DRAW_SOUND)
	play_sound(last_result_sound)
	var spoken_duration: float = guidance.play_result(result)
	await get_tree().create_timer(maxf(2.0, spoken_duration + .2)).timeout
	comparison.hide()


func animate_lost_heart(heart: Control) -> void:
	heart.texture = preload("res://assets/combat/icons/heart_lost.svg")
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
