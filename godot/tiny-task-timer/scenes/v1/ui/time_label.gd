extends Control
class_name TimeLabel
## A running clock whose digits each get the same width, so it doesn't jitter.

var text := "0:00":
	set(value):
		if value != text:
			text = value
			update_minimum_size()
			queue_redraw()
var font_size := 64
var color := UI.INK:
	set(value):
		color = value
		queue_redraw()


func _init(p_font_size := 64) -> void:
	font_size = p_font_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _get_minimum_size() -> Vector2:
	var width := 0.0
	for character in text:
		width += _cell_width(character)
	return Vector2(width, _font().get_height(font_size))


func _draw() -> void:
	var font := _font()
	var x := 0.0
	var baseline := (size.y - font.get_height(font_size)) / 2.0 + font.get_ascent(font_size)
	for character in text:
		var cell := _cell_width(character)
		var glyph := font.get_string_size(character, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		draw_string(font, Vector2(x + (cell - glyph) / 2.0, baseline), character,
			HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
		x += cell


func _font() -> Font:
	return get_theme_font("font", "Title")


func _cell_width(character: String) -> float:
	return font_size * (0.62 if character.is_valid_int() else 0.3)
