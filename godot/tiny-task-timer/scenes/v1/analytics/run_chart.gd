extends Chart
class_name RunChart
## Time per run, oldest to newest, against the best. Takes Stats.run_times() output.

var runs: Array
var color: Color
var best: int


func _init(p_runs: Array, p_color: Color, p_best: int) -> void:
	super()
	runs = p_runs
	color = p_color
	best = p_best


func _x(index: int) -> float:
	var plot := _plot()
	if runs.size() == 1:
		return plot.get_center().x
	# Inset so the first and last dots aren't cut in half by the plot edge.
	return lerpf(plot.position.x + 12, plot.end.x - 12, float(index) / (runs.size() - 1))


func _index_at(x: float) -> int:
	var nearest := -1
	for i in runs.size():
		if nearest < 0 or absf(_x(i) - x) < absf(_x(nearest) - x):
			nearest = i
	return nearest


func _draw() -> void:
	if runs.is_empty():
		_draw_empty("No finished runs here yet.")
		return
	var highest := maxi(best, 0)
	for run: Dictionary in runs:
		highest = maxi(highest, run.secs)
	var top := _draw_grid(highest * 1.1)
	var plot := _plot()
	var points := PackedVector2Array()
	for i in runs.size():
		points.append(Vector2(_x(i), plot.end.y - plot.size.y * runs[i].secs / top))

	if best > 0:
		var y := plot.end.y - plot.size.y * best / top
		draw_dashed_line(Vector2(plot.position.x, y), Vector2(plot.end.x, y), UI.MUTED, 1.5, 6.0)
		_text(Vector2(plot.end.x, TOP - 8), "- - -  Best %s" % Utils.format_time(best), UI.MUTED, 1.0)
	if hovered >= 0 and hovered < points.size():
		draw_line(Vector2(points[hovered].x, plot.position.y),
			Vector2(points[hovered].x, plot.end.y), UI.EMPTY, 2.0)
	if points.size() > 1:
		draw_polyline(points, color, 2.0, true)
	for i in points.size():
		# Too many dots hide the line; keep the ends and the one being read.
		if runs.size() > 40 and i != hovered and i != 0 and i != points.size() - 1:
			continue
		var radius := 7.0 if i == hovered else 5.0
		draw_circle(points[i], radius + 2, UI.SURFACE, true, -1, true)
		draw_circle(points[i], radius, color, true, -1, true)

	_text(Vector2(points[0].x, size.y - 8), Utils.format_day(runs[0].day), UI.MUTED, 0.0)
	if runs.size() > 1:
		_text(Vector2(points[-1].x, size.y - 8), Utils.format_day(runs[-1].day), UI.MUTED, 1.0)

	if hovered >= 0 and hovered < points.size():
		var run: Dictionary = runs[hovered]
		var lines := [[null, Utils.format_day(run.day)], [color, Utils.format_time(run.secs)]]
		if run.best:
			lines.append([UI.GOLD, "New best that day!"])
		_draw_tooltip(points[hovered].x, lines)
