extends Node2D

@onready var body: Sprite2D = $CompositeSprites/Body

var skin_colors := [
	Color("#ffe6ca"),
	Color("#974e32"),
	Color("#d68567"),
	Color("#facba3"),
	Color("#e3967a"),
	Color("#693422"),
	Color("#ffe5ce"),
	Color("#faa05c"),
	Color("#ffe6cc"),
	Color("#fcbe91"),
	Color("#fab786"),
	Color("#984647"),
	Color("#b56656"),
	Color("#87cbf3"),
	Color("#9ece6b")
]

var skin_index := 0


func _ready():
	change_skin(skin_index)


func change_skin(index: int):
	body.modulate = skin_colors[index]


func next_skin():
	skin_index += 1
	
	if skin_index >= skin_colors.size():
		skin_index = 0
	
	change_skin(skin_index)


func previous_skin():
	skin_index -= 1
	
	if skin_index < 0:
		skin_index = skin_colors.size() - 1
	
	change_skin(skin_index)
	
func _process(_delta):
	if Input.is_action_just_pressed("ui_right"):
		next_skin()
	
	if Input.is_action_just_pressed("ui_left"):
		previous_skin()
