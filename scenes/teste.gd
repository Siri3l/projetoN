extends Node

func _ready():
	print("Tamanho inicial: ", DisplayServer.window_get_size())

	await get_tree().create_timer(2.0).timeout

	DisplayServer.window_set_size(Vector2i(800, 600))
	print("Tamanho solicitado: ", DisplayServer.window_get_size())

	await get_tree().create_timer(2.0).timeout

	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	print("Modo solicitado: tela cheia")
