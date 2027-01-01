extends Chart
class_name FocusChart
## Stacked columns of focus time per day or week. Takes Stats.focus_over_time() output.

var data: Dictionary
var step := 1


func _init(p_data: Dictionary, p_step: int) -> void:
	super()
	data = p_data
	step = p_step


func _index_at(x: float) -> int:
	var plot := _plot()
	if data.series.is_empty() or x < plot.position.x or x >= plot.end.x:
		return -1
	return int((x - plot.position.x) / plot.size.x * data.starts.size())


func _total(slot: int) -> int:
	var total := 0
	for series: Dictionary in data.series:
		total += series.values[slot]
	return total


func _draw() -> void:
	if data.series.is_empty():
		_draw_empty("No runs here yet. Play a quest to fill this in!")
		return
	var count: int = data.starts.size()
	var highest := 0
	for slot in count:
		highest = maxi(highest, _total(slot))
	var top := _draw_grid(highest)
	var plot := _plot()
	var band := plot.size.x / count
	var width := minf(24.0, band * 0.7)
	var label_every := ceili(count / (plot.size.x / 70.0))

	for slot in count:
		var x := plot.position.x + band * (slot + 0.5)
		if slot == hovered:
			draw_rect(Rect2(x - band / 2, plot.position.y, band, plot.size.y), Color(UI.EMPTY, 0.4))
		var y := plot.end.y
		var last := -1
		for i in data.series.size():
			if data.series[i].values[slot] > 0:
				last = i
		for i in data.series.size():
			var height: float = plot.size.y * data.series[i].values[slot] / top
			if height <= 0.0:
				continue
			var box := StyleBoxFlat.new()
			box.bg_color = UI.series_color(data.series[i].color)
			if i == last:
				box.corner_radius_top_left = 4
				box.corner_radius_top_right = 4
			# 2px of surface between stacked parts.
			var gap := 2.0 if i != last and height > 3.0 else 0.0
			draw_style_box(box, Rect2(x - width / 2, y - height + gap, width, height - gap))
			y -= height
		if slot % label_every == 0:
			_text(Vector2(x, size.y - 8), _slot_name(slot, count), UI.MUTED, 0.5)

	if hovered >= 0 and hovered < count:
		var heading := Utils.format_day(data.starts[hovered])
		if step > 1:
			heading = "Week of " + heading
		var lines := [[null, "%s: %s" % [heading, Utils.format_hours(_total(hovered))]]]
		for i in range(data.series.size() - 1, -1, -1):
			var series: Dictionary = data.series[i]
			if series.values[hovered] > 0:
				lines.append([UI.series_color(series.color),
					"%s  %s" % [series.name, Utils.format_time(series.values[hovered])]])
		_draw_tooltip(plot.position.x + band * (hovered + 0.5), lines)


func _slot_name(slot: int, count: int) -> String:
	const DAYS := ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
	if step == 1 and count <= 7:
		return DAYS[Utils.weekday(data.starts[slot])]
	return Utils.format_day(data.starts[slot])
