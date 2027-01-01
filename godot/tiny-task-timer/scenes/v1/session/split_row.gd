extends Button
class_name SplitRow
## One line of the split timer: part, difference to the best run, time so far.

var subtask: SubtaskData
## Time for this part in the run to beat, or -1.
var target := -1

var _marker := Control.new()
var _name: Label
var _delta: Label
var _time := TimeLabel.new(26)


func _init(p_subtask: SubtaskData, p_target: int) -> void:
	subtask = p_subtask
	target = p_target
	theme_type_variation = "SplitRow"
	toggle_mode = true
	custom_minimum_size = Vector2(0, 62)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_marker.custom_minimum_size = Vector2(28, 28)
	_marker.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_name = UI.stretch_label(subtask.task_name, "Bold")
	_delta = UI.label("", "Bold", UI.MUTED, 19)
	_time.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var line := UI.row([_marker, _name, _delta, _time], 12)
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 16
	line.offset_right = -16
	add_child(line)
	for node: Control in [line, _marker, _name, _delta]:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE


func refresh(task: TaskData, secs: float, done: bool, current: bool, gold: bool) -> void:
	set_pressed_no_signal(current)
	_time.text = Utils.format_time(secs)
	var state := "gold" if gold else "done" if done else "open"
	if _marker.get_meta("state", "") != state:
		_marker.set_meta("state", state)
		UI.clear(_marker)
		var color := UI.series_color(subtask.color_idx)
		var mark: Control = UI.swatch(color, 22) if state == "open" else \
			UI.picture(UI.icon("star" if gold else "check"), 28, UI.GOLD if gold else UI.AHEAD)
		mark.position = Vector2(3, 3) if state == "open" else Vector2.ZERO
		_marker.add_child(mark)

	# Like a speedrun timer: show the difference once it's settled, or once this
	# part has passed the time to beat.
	var difference := int(secs) - target
	if target < 0 or not (done or (current and difference > 0)):
		_delta.text = "" if target < 0 else Utils.format_time(target)
		_delta.add_theme_color_override("font_color", UI.MUTED)
		return
	_delta.text = Utils.format_delta(difference)
	var good := difference == 0 or Stats.is_better(task, secs, target)
	_delta.add_theme_color_override("font_color", UI.AHEAD if good else UI.BEHIND)
