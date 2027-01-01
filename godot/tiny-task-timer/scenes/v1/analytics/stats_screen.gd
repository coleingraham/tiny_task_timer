extends Screen
class_name StatsScreen

const RECENT_RUNS := 15
## [label, days back] with 0 meaning everything.
const RANGES := [["Last 7 days", 7], ["Last 30 days", 30], ["All time", 0]]

var _task: TaskData
var _part := ""
var _quest_picker := OptionButton.new()
var _range_picker := OptionButton.new()
var _content := UI.column([], 18)
var _tasks: Array[TaskData]


func _init(task: TaskData = null) -> void:
	super()
	_task = task


func _ready() -> void:
	var body := build_page("%s's stats" % main.user.user_name)
	_tasks = main.user.open_tasks()
	_quest_picker.add_item("All quests")
	for task in _tasks:
		_quest_picker.add_item(task.task_name)
	_quest_picker.select(_tasks.find(_task) + 1)
	_quest_picker.item_selected.connect(func(index: int) -> void:
		_task = _tasks[index - 1] if index > 0 else null
		_part = ""
		_fill())
	for item: Array in RANGES:
		_range_picker.add_item(item[0])
	_range_picker.select(1)
	_range_picker.item_selected.connect(func(_index: int) -> void: _fill())
	var header: HBoxContainer = body.get_child(0)
	for picker: OptionButton in [_quest_picker, _range_picker]:
		picker.custom_minimum_size = Vector2(210, 56)
		header.add_child(picker)
	body.add_child(UI.scroll(_content))
	_fill()


func _fill() -> void:
	UI.clear(_content)
	var today := Utils.today()
	var days: int = RANGES[_range_picker.selected][1]
	var from_day := today - days + 1 if days else -1

	var totals := Stats.totals(main.user, _task, from_day)
	_content.add_child(UI.row([
		_tile("Focus time", Utils.format_hours(totals.focus), "clock"),
		_tile("Runs", str(totals.runs), "flag"),
		_tile("Best runs beaten", str(totals.bests), "trophy"),
		_tile("Gold parts", str(totals.golds), "star"),
		_tile("Streak now", "%d days" % Stats.streak(main.user, today) \
			if Stats.streak(main.user, today) != 1 else "1 day", "flame"),
	], 12))

	# Months of history get weekly columns, or they'd be too thin to read.
	var step := 1
	var first := from_day
	if days == 0:
		var active := Stats.active_days(main.user).keys()
		first = active.min() if active else today
		if today - first > 31:
			step = 7
			first -= Utils.weekday(first)
		else:
			first = mini(first, today - 6)
	var focus := Stats.focus_over_time(main.user, _task, first, today, step)
	_content.add_child(_section("Focus time per %s" % ("week" if step == 7 else "day"),
		FocusChart.new(focus, step), _legend(focus.series)))

	if _task:
		_content.add_child(_runs_section(from_day))
		_content.add_child(_parts_table())
		_content.add_child(_recent_runs())
	else:
		_content.add_child(_quest_table(from_day))


func _section(title: String, content: Control, extra: Control = null) -> Control:
	var head := UI.row([UI.stretch_label(title, "Bold", 24)])
	if extra:
		head.add_child(extra)
	return UI.panel("CardPanel", UI.column([head, content], 8))


func _tile(title: String, value: String, icon_id: String) -> Control:
	return UI.expand(UI.panel("SunkenPanel", UI.column([
		UI.row([UI.picture(UI.icon(icon_id), 22, UI.ACCENT), UI.stretch_label(title, "Muted")], 8),
		UI.label(value, "Title", Color.TRANSPARENT, 32),
	], 0)))


func _legend(series: Array) -> Control:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 16)
	flow.alignment = FlowContainer.ALIGNMENT_END
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.size_flags_stretch_ratio = 2.5
	for item: Dictionary in series:
		flow.add_child(UI.row([
			UI.swatch(item.color if item.color is Color else UI.series_color(item.color), 14), UI.label(item.name, "Muted")], 6))
	return flow


## Time per run, for the whole quest or one chosen part.
func _runs_section(from_day: int) -> Control:
	var picker := OptionButton.new()
	picker.custom_minimum_size = Vector2(210, 48)
	picker.add_item("Whole quest")
	for subtask in _task.subtasks:
		picker.add_item(subtask.task_name)
		if subtask.uid == _part:
			picker.select(picker.item_count - 1)
	picker.item_selected.connect(func(index: int) -> void:
		_part = _task.subtasks[index - 1].uid if index > 0 else ""
		_fill())
	var color := UI.series_color(_task.color_idx)
	var best := -1
	if _part:
		color = UI.series_color(_task.subtask_by_uid(_part).color_idx)
		best = Stats.best_split(_task, _part)
	else:
		var session := Stats.best_session(_task)
		best = session.focus_seconds() if session else -1
	return _section("Time per run",
		RunChart.new(Stats.run_times(_task, _part, from_day), color, best), picker)


func _parts_table() -> Control:
	var rows := [["Part", "Times done", "Average", "Last", "Best", "Total"]]
	var colors := []
	for subtask in _task.subtasks:
		var info := Stats.split_summary(_task, subtask.uid)
		colors.append(UI.series_color(subtask.color_idx))
		rows.append([subtask.task_name, str(info.count),
			_time_or_dash(info.average), _time_or_dash(info.last),
			_time_or_dash(info.best), Utils.format_hours(info.total)])
	return _section("Every part, all time", _table(rows, colors))


func _quest_table(from_day: int) -> Control:
	var rows := [["Quest", "Runs", "Focus time", "Breaks", "Best runs beaten"]]
	var colors := []
	for task in main.user.task_list:
		var info := Stats.totals(main.user, task, from_day)
		if info.runs == 0:
			continue
		colors.append(UI.series_color(task.color_idx if not task.archived else Stats.OTHER))
		rows.append([task.task_name + (" (removed)" if task.archived else ""), str(info.runs),
			Utils.format_hours(info.focus), Utils.format_hours(info.breaks), str(info.bests)])
	return _section("By quest", _table(rows, colors))


func _time_or_dash(secs: int) -> String:
	return Utils.format_time(secs) if secs > 0 else "–"


## First row is the header, first column is text with a colour swatch.
func _table(rows: Array, colors: Array) -> Control:
	var grid := GridContainer.new()
	grid.columns = rows[0].size()
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 8)
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	for y in rows.size():
		for x in rows[y].size():
			var label := UI.stretch_label(rows[y][x], "Muted" if y == 0 else ("Bold" if x == 0 else ""))
			if x == 0:
				var cell := UI.row([UI.swatch(colors[y - 1], 14)] if y > 0 else [], 8)
				cell.add_child(label)
				cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				cell.size_flags_stretch_ratio = 2.0
				grid.add_child(cell)
			else:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				grid.add_child(label)
	return grid


## For runs that went wrong, like a timer left on overnight.
func _delete_run(session: SessionRecord) -> void:
	var answer := await Dialog.ask(self, "Delete this run?",
		"%s, %s. It won't count in stats or records any more. XP and badges stay." % [
			Utils.format_day(session.local_day), Utils.format_time(session.focus_seconds())],
		[["Cancel", "Button"], ["Delete", "DangerButton"]])
	if answer == 1:
		_task.sessions.erase(session)
		main.save()
		_fill()


func _recent_runs() -> Control:
	var list := UI.column([], 10)
	var sessions := _task.sessions.slice(-RECENT_RUNS)
	sessions.reverse()
	for session: SessionRecord in sessions:
		var day := UI.label(Utils.format_day(session.local_day), "Muted")
		day.custom_minimum_size.x = 80
		var time := UI.label(Utils.format_time(session.focus_seconds()), "Bold")
		time.custom_minimum_size.x = 80
		time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var bar := SegmentBar.timeline_of(_task, session, 16) if session.laps \
			else SegmentBar.splits_of(_task, session, 16)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var mark := UI.picture(UI.icon("trophy"), 24,
			UI.GOLD if session.was_best else Color.TRANSPARENT)
		var note := UI.label("" if session.is_complete() else "Stopped early", "Muted")
		note.custom_minimum_size.x = 110
		list.add_child(UI.row([day, bar, note, mark, time,
			UI.icon_button("trash", "Delete this run", _delete_run.bind(session))]))
	if sessions.is_empty():
		list.add_child(UI.label("No runs yet.", "Muted"))
	return _section("Latest runs", list,
		_legend(_task.subtasks.map(func(s: SubtaskData) -> Dictionary:
			return {"name": s.task_name, "color": s.color_idx}) + [{"name": "Break", "color": UI.BREAK}]))
