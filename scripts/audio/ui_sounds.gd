
extends Node

const CLICK_SOUND: AudioStream = preload("res://audio/ui/click.ogg")
const SLIDER_SOUND: AudioStream = preload("res://audio/ui/slider.ogg")
const FEEDBACK_VOLUME_DB := -12.0

var click_player: AudioStreamPlayer
var slider_player: AudioStreamPlayer
var feedback_player: AudioStreamPlayer


func _ready() -> void:
	feedback_player = AudioStreamPlayer.new()
	feedback_player.bus = "SFX"
	feedback_player.volume_db = FEEDBACK_VOLUME_DB
	add_child(feedback_player)
	# Som dos botões
	click_player = AudioStreamPlayer.new()
	click_player.name = "ClickPlayer"
	click_player.stream = CLICK_SOUND
	click_player.bus = "SFX"
	click_player.volume_db = -18.0
	add_child(click_player)

	# Som dos sliders
	slider_player = AudioStreamPlayer.new()
	slider_player.name = "SliderPlayer"
	slider_player.stream = SLIDER_SOUND
	slider_player.bus = "SFX"
	slider_player.volume_db = -20.0
	add_child(slider_player)


# =========================================================
# SOM DE CLIQUE
# =========================================================

func play_click() -> void:
	if click_player.playing:
		click_player.stop()

	click_player.play()


func connect_buttons(root: Node) -> void:
	for node in root.find_children("*", "BaseButton", true, false):
		var button := node as BaseButton

		if button == null:
			continue

		if button.has_meta("click_sound_connected"):
			continue

		button.set_meta("click_sound_connected", true)
		button.pressed.connect(play_click)


# =========================================================
# SOM DOS SLIDERS
# =========================================================

func play_slider() -> void:
	if slider_player.playing:
		slider_player.stop()

	slider_player.play()


func connect_sliders(root: Node) -> void:
	for node in root.find_children("*", "HSlider", true, false):
		var slider := node as HSlider

		if slider == null:
			continue

		if slider.has_meta("slider_sound_connected"):
			continue

		slider.set_meta("slider_sound_connected", true)
		slider.drag_ended.connect(_on_slider_drag_ended)


func _on_slider_drag_ended(_changed: bool) -> void:
	play_slider()

func play_feedback(correct: bool) -> void:
	feedback_player.stream = load("res://audio/ui/UI SFX_FEEDBACK_Positive.ogg" if correct else "res://audio/ui/UI SFX_FEEDBACK_Negative.ogg")
	feedback_player.play()

func play_prompt(parent: Node, prompt: String) -> void:
	var locale := Accessibility.system_locale(TranslationServer.get_locale())
	var player := AudioStreamPlayer.new()
	player.name = "PromptVoice"
	player.bus = "SFX"
	player.volume_db = -2.0
	player.stream = load("res://audio/ui/prompts/%s/%s.wav" % [locale, prompt])
	parent.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func stop_all() -> void:
	for player in [click_player, slider_player, feedback_player]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null

func _exit_tree() -> void:
	stop_all()
