extends RefCounted

const SOLID := preload("res://assets/ui/theme/solid.svg")

static func place(parent: Node, source: Texture2D, bounds: Rect2) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = source
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.position = bounds.position
	picture.size = bounds.size
	parent.add_child(picture)
	return picture

static func background(parent: Node, source: Texture2D = SOLID) -> TextureRect:
	var picture := place(parent, source, Rect2())
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return picture
