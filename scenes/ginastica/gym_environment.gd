extends TextureRect

const GYM := preload("res://assets/environments/gymnastics/gym.svg")
const CONTRAST_GYM := preload("res://assets/environments/gymnastics/gym_contrast.svg")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Accessibility.changed.connect(_update_texture)
	_update_texture()

func _update_texture() -> void:
	texture = CONTRAST_GYM if Accessibility.options.contrast else GYM
