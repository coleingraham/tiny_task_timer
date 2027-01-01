extends Control
class_name Chart
## Shared axes, hover and tooltip for the two charts.

const LEFT := 58.0
const BOTTOM := 30.0
const TOP := 26.0
const RIGHT := 16.0
const FONT_SIZE := 16
## Gridline steps in seconds that read well as times.
const STEPS: Array[int] = [5, 10, 30, 60, 120, 300, 600, 900, 1800, 3600, 7200, 14400, 36000]

var hovered := -1


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(0, 250)
	# Pass, so dragging a finger over a chart still scrolls the page.
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_exited.connect(_hover.bind(-1))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_hover(_index_at(event.position.x))


func _hover(index: int) -> void:
	if index != hovered:
		hovered = index
		queue_redraw()


## Overridden: which data point is under this x position, or -1.
func _index_at(_x: float) -> int:
	return -1


func _plot() -> Rect2:
	return Rect2(LEFT, TOP, size.x - LEFT - RIGHT, size.y - TOP - BOTTOM)


## Rounds up to a clean axis and draws the gridlines. Returns the top of the axis.
func _draw_grid(max_value: float) -> float:
	var step := STEPS[-1]
	for candidate in STEPS:
		if max_value / candidate <= 4.0:
			step = candidate
			break
	var lines := maxi(ceili(max_value / step), 1)
	var plot := _plot()
	for i in lines + 1:
		var y := roundf(plot.end.y - plot.size.y * i / lines) + 0.5
		draw_line(Vector2(plot.position.x, y), Vector2(plot.end.x, y), UI.LINE, 1.0)
		var text := "0" if i == 0 else _axis_text(i * step, step)
		_text(Vector2(LEFT - 10, y + 5), text, UI.MUTED, 1.0)
	return float(lines * step)


func _axis_text(secs: int, step: int) -> String:
	if step < 60:
		return Utils.format_time(secs)
	@warning_ignore("integer_division")
	return "%dm" % (secs / 60) if step < 3600 else "%dh" % (secs / 3600)


## align: 0 = starts at x, 0.5 = centred, 1 = ends at x
func _text(at: Vector2, text: String, color: Color, align := 0.0) -> void:
	var font := get_theme_font("font", "Label")
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	var x := clampf(at.x - width * align, 0.0, maxf(size.x - width, 0.0))
	draw_string(font, Vector2(x, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, color)


## lines: [[Color or null, text], ...]. The first line is the heading.
func _draw_tooltip(x: float, lines: Array) -> void:
	var font := get_theme_font("font", "Label")
	var width := 0.0
	for line in lines:
		width = maxf(width, font.get_string_size(
			line[1], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x + (20 if line[0] else 0))
	var box := Rect2(x + 14, TOP, width + 24, lines.size() * 22 + 14)
	if box.end.x > size.x:
		box.position.x = x - 14 - box.size.x
	draw_style_box(get_theme_stylebox("panel", "DarkPanel"), box)
	for i in lines.size():
		var at := box.position + Vector2(12, 24 + i * 22)
		if lines[i][0]:
			draw_rect(Rect2(at.x, at.y - 11, 12, 12), lines[i][0])
			at.x += 20
		draw_string(font, at, lines[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, UI.SURFACE)


func _draw_empty(message: String) -> void:
	_text(size / 2, message, UI.MUTED, 0.5)
