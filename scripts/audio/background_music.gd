
extends Node

const BACKGROUND_MUSIC: AudioStream = preload(
    "res://audio/music/background.ogg"
)

const MUSIC_VOLUME_DB: float = -10.0
const SILENT_VOLUME_DB: float = -60.0
const FADE_DURATION: float = 1.2

var music_player: AudioStreamPlayer
var music_tween: Tween
var quitting := false


func _ready() -> void:
	get_tree().auto_accept_quit = false
	get_tree().root.close_requested.connect(quit_game)
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.stream = BACKGROUND_MUSIC
	music_player.stream.loop = true
	music_player.bus = "Music"
	music_player.volume_db = SILENT_VOLUME_DB

	add_child(music_player)

	music_player.play()
	music_player.stream_paused = true


func play_music() -> void:
	_cancel_transition()

	# Retoma a reprodução do ponto em que foi pausada.
	music_player.stream_paused = false
	# Unpausing cannot restart a track that already reached its end.
	if music_player.stream == null:
		music_player.stream = BACKGROUND_MUSIC
		music_player.stream.loop = true
	if not music_player.playing:
		music_player.play()

	music_tween = create_tween()
	music_tween.tween_property(
		music_player,
		"volume_db",
		MUSIC_VOLUME_DB,
		FADE_DURATION
	)


func stop_music() -> void:
	if music_player.stream_paused:
		return

	_cancel_transition()

	music_tween = create_tween()
	music_tween.tween_property(
		music_player,
		"volume_db",
		SILENT_VOLUME_DB,
		FADE_DURATION
	)

	music_tween.tween_callback(_pause_music)


func _pause_music() -> void:
	music_player.stream_paused = true


func _cancel_transition() -> void:
	if music_tween and music_tween.is_running():
		music_tween.kill()

func quit_game() -> void:
	if quitting:
		return
	quitting = true
	_cancel_transition()
	music_player.stream_paused = false
	music_player.stop()
	music_player.stream = null
	UISounds.stop_all()
	# Let the audio thread release its playback resources before shutting down.
	await get_tree().create_timer(.1).timeout
	if OS.has_feature("web"):
		JavaScriptBridge.eval("if (parent !== window) { parent.postMessage('ndc-quit', location.origin); } else { location.reload(); }", true)
	else:
		get_tree().quit()


func _exit_tree() -> void:
	_cancel_transition()
	if is_instance_valid(music_player):
		music_player.stream_paused = false
		music_player.stop()
		music_player.stream = null
