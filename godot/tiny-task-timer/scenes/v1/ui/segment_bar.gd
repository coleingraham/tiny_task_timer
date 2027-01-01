extends Control
class_name SegmentBar
## One run as a single bar, each part taking its share of the width.

## [[Color, seconds], ...]
var segments: Array = []


func _init(p_segments: Array, height := 10.0) -> void:
	segments = p_segments.filter(func(s: Array) -> bool: return s[1] > 0)
	custom_minimum_size.y = height
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


## Parts in quest order.
static func splits_of(task: TaskData, session: SessionRecord, height := 10.0) -> SegmentBar:
	var out := []
	for uid: String in session.splits:
		out.append([_color(task, uid), session.splits[uid]])
	return SegmentBar.new(out, height)


## Everything in the order it happened, breaks included.
static func timeline_of(task: TaskData, session: SessionRecord, height := 10.0) -> SegmentBar:
	return SegmentBar.new(session.laps.map(
		func(lap: Dictionary) -> Array: return [_color(task, lap.uid), lap.secs]), height)


static func _color(task: TaskData, uid: String) -> Color:
	if uid == TaskData.BREAK_UID:
		return UI.BREAK
	var subtask := task.subtask_by_uid(uid)
	return UI.series_color(subtask.color_idx) if subtask else UI.OTHER


func _draw() -> void:
	var total := 0.0
	for segment in segments:
		total += segment[1]
	if total <= 0.0:
		return
	const GAP := 2.0
	var usable := size.x - GAP * (segments.size() - 1)
	var x := 0.0
	for segment in segments:
		var width: float = usable * segment[1] / total
		var box := StyleBoxFlat.new()
		box.bg_color = segment[0]
		box.set_corner_radius_all(mini(int(size.y / 2.0), 4))
		draw_style_box(box, Rect2(x, 0, maxf(width, 1.0), size.y))
		x += width + GAP
