extends Screen
class_name SessionScreen
## The split timer, with the house next to it.

const PANEL_WIDTH := 500.0
const CHECKPOINT_SECONDS := 15.0

var tracker: SessionTracker
var task: TaskData

var _best: SessionRecord
var _rows: Array[SplitRow] = []
## Best time per part before this run, for spotting gold.
var _best_splits := {}
var _clock := TimeLabel.new(84)
var _status := UI.label("", "Bold")
var _pace := UI.label("", "Bold")
var _break_time := UI.label("", "Muted")
var _scroll: ScrollContainer
var _next: Button
var _break: Button
var _since_checkpoint := 0.0
var _asking := false
var _leaving := false


func _init(p_tracker: SessionTracker) -> void:
	super()
	tracker = p_tracker
	task = tracker.task


func _ready() -> void:
	_best = Stats.best_session(task)
	main.house.make_room_for(PANEL_WIDTH)
	main.house.set_spots_active(true)
	main.house.spot_clicked.connect(_on_spot_clicked)

	var list := UI.column([], 8)
	for i in task.subtasks.size():
		var subtask := task.subtasks[i]
		if subtask.spot == "":
			subtask.spot = House.SPOTS.keys()[i % House.SPOTS.size()]
		_best_splits[subtask.uid] = Stats.best_split(task, subtask.uid)
		var target: int = _best.splits.get(subtask.uid, -1) if _best else -1
		var row := SplitRow.new(subtask, target)
		_rows.append(row)
		row.pressed.connect(_on_row_pressed.bind(subtask.uid))
		list.add_child(row)

	_scroll = UI.scroll(list)
	_next = UI.button("Start", "GreenButton", "check", _on_next_pressed)
	_next.custom_minimum_size.y = 76
	_next.add_theme_font_size_override("font_size", 26)
	_break = UI.button("Break", "Button", "cup", _on_break_pressed)
	_clock.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var goal := "First run: set a time to beat!"
	if _best:
		goal = ("Best run %s" if task.goal_mode == TaskData.GoalMode.RACE
			else "Longest run %s") % Utils.format_time(_best.focus_seconds())
	_pace.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var panel := UI.panel("SidePanel", UI.column([
		UI.row([UI.stretch_label(task.task_name, "Title", 30), _break_time]),
		UI.row([UI.stretch_label(goal, "Muted"), _pace]),
		_clock, _scroll, _next,
		UI.row([
			UI.expand(_break),
			UI.expand(UI.button("Stop", "Button", "stop", _ask_to_stop)),
		]),
	], 12))
	add_child(panel)
	UI.dock_right(panel, PANEL_WIDTH)

	var banner := UI.panel("DarkPanel", _status)
	_status.add_theme_color_override("font_color", UI.SURFACE)
	banner.position = Vector2(16, 16)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner)
	if tracker.current:
		# Resumed: time the app was closed isn't counted, the clock starts from here.
		_go_to_current()
	_refresh()


func _process(delta: float) -> void:
	if _leaving:
		return
	tracker.advance(Utils.now())
	_refresh_times()
	_since_checkpoint += delta
	if _since_checkpoint >= CHECKPOINT_SECONDS:
		checkpoint()
	if tracker.pending_gap > 0.0 and not _asking:
		_ask_about_gap()


func go_back() -> void:
	_ask_to_stop()


## Saves the run so far, in case the app gets closed.
func checkpoint() -> void:
	_since_checkpoint = 0.0
	if _leaving or not tracker.has_started():
		return
	main.user.active_session = tracker.to_dict()
	main.save()


func _on_next_pressed() -> void:
	if tracker.all_done():
		_finish()
	elif tracker.current == "":
		_start_part(tracker.next_open())
	elif tracker.current == TaskData.BREAK_UID:
		_start_part(_part_after_break())
	else:
		Sfx.play("split")
		tracker.complete_current(Utils.now())
		_after_switch()


func _on_break_pressed() -> void:
	if tracker.current == TaskData.BREAK_UID:
		_start_part(_part_after_break())
	elif tracker.has_started() and not tracker.all_done():
		tracker.switch_to(TaskData.BREAK_UID, Utils.now())
		_after_switch()


func _on_row_pressed(uid: String) -> void:
	_start_part(uid)


func _start_part(uid: String) -> void:
	tracker.switch_to(uid, Utils.now())
	_after_switch()


func _part_after_break() -> String:
	if tracker.last_part != "" and tracker.last_part not in tracker.done:
		return tracker.last_part
	return tracker.next_open()


func _after_switch() -> void:
	_go_to_current()
	_refresh()
	checkpoint()


func _go_to_current() -> void:
	var subtask := task.subtask_by_uid(tracker.current)
	if subtask:
		_scroll.ensure_control_visible.call_deferred(_rows[task.subtasks.find(subtask)])
		main.house.walk_to(subtask.spot)
		main.house.set_bubble("pencil")
	elif tracker.current == TaskData.BREAK_UID:
		main.house.walk_to("bed")
		main.house.set_bubble("cup")
	else:
		main.house.set_bubble("check" if tracker.all_done() else "")


## Everything that only changes on a tap.
func _refresh() -> void:
	var on_break := tracker.current == TaskData.BREAK_UID
	var subtask := task.subtask_by_uid(tracker.current)
	if tracker.all_done():
		_next.text = "Finish quest!"
		_next.icon = UI.icon("flag")
		_status.text = "All parts done!"
	elif on_break:
		_next.text = "Back to %s" % _short_name(_part_after_break())
		_next.icon = UI.icon("play")
		_status.text = "Taking a break"
	elif subtask:
		var upcoming := tracker.next_open(tracker.current)
		_next.text = "Done! Next: %s" % _short_name(upcoming) \
			if upcoming else "Done!"
		_next.icon = UI.icon("check")
		_status.text = "Working on %s" % subtask.task_name
	else:
		_next.text = "Start %s" % _short_name(tracker.next_open())
		_next.icon = UI.icon("play")
		_status.text = "Ready? Press start, tap a part, or tap a glowing spot"
	_break.disabled = not tracker.has_started() or tracker.all_done()
	_break.text = "End break" if on_break else "Break"
	_clock.color = UI.BREAK if on_break else UI.INK
	_refresh_times()


## Part names can be 30 letters, which doesn't fit on the big button.
func _short_name(uid: String) -> String:
	var part_name := task.subtask_by_uid(uid).task_name
	return part_name if part_name.length() <= 16 else part_name.left(15).strip_edges() + "…"


func _refresh_times() -> void:
	_clock.text = Utils.format_time(tracker.focus_seconds())
	var break_secs: float = tracker.elapsed[TaskData.BREAK_UID]
	_break_time.text = "Break %s" % Utils.format_time(break_secs) if break_secs >= 1.0 else ""
	for row in _rows:
		var uid := row.subtask.uid
		var secs: float = tracker.elapsed[uid]
		var done := uid in tracker.done
		var gold: bool = done and _best_splits[uid] > 0 \
			and roundi(secs) >= Stats.MIN_RECORD_SECONDS \
			and Stats.is_better(task, roundi(secs), _best_splits[uid])
		row.refresh(task, secs, done, uid == tracker.current, gold)
	_refresh_pace()


## How far ahead or behind the run to beat we are, counting only what is settled.
func _refresh_pace() -> void:
	_pace.text = ""
	if not _best or not tracker.has_started():
		return
	var difference := 0
	var settled := false
	for row in _rows:
		var over := int(tracker.elapsed[row.subtask.uid]) - row.target
		if row.subtask.uid in tracker.done or (row.subtask.uid == tracker.current and over > 0):
			difference += over
			settled = true
	if settled:
		var good := difference == 0 or Stats.is_better(task, difference, 0)
		_pace.text = Utils.format_delta(difference)
		_pace.add_theme_color_override("font_color", UI.AHEAD if good else UI.BEHIND)


func _on_spot_clicked(spot_id: String) -> void:
	if not get_tree().get_nodes_in_group("dialogs").is_empty():
		return
	var dialog := Dialog.new()
	dialog.body.add_child(UI.label(
		"What will you do at the %s?" % House.SPOTS[spot_id].to_lower(), "Title", Color.TRANSPARENT, 28))
	var choices := UI.column([], 8)
	for i in task.subtasks.size():
		choices.add_child(UI.button(task.subtasks[i].task_name, "Button", "", dialog.answer.bind(i)))
	if tracker.has_started() and not tracker.all_done():
		choices.add_child(UI.button("Take a break", "Button", "cup",
			dialog.answer.bind(task.subtasks.size())))
	dialog.body.add_child(choices)
	dialog.body.add_child(UI.button("Cancel", "Button", "", dialog.answer.bind(-1)))
	var answer := await dialog.open(self)
	if answer == task.subtasks.size():
		_on_break_pressed()
	elif answer >= 0:
		# Remember the choice, so next time the avatar goes straight there.
		task.subtasks[answer].spot = spot_id
		_start_part(task.subtasks[answer].uid)


func _ask_about_gap() -> void:
	_asking = true
	var minutes := roundi(tracker.pending_gap / 60.0)
	var what := "on a break" if tracker.current == TaskData.BREAK_UID else "working"
	var answer := await Dialog.ask(self, "Welcome back!",
		"You were away for %d minutes. Were you still %s?" % [minutes, what],
		[["No, skip it", "Button"], ["Yes, count it", "GreenButton"]])
	tracker.resolve_gap(answer == 1)
	_asking = false
	checkpoint()


func _ask_to_stop() -> void:
	if not tracker.has_started():
		_leave()
		main.show_home()
		return
	if tracker.all_done():
		_finish()
		return
	var left := task.subtasks.size() - tracker.done.size()
	var answer := await Dialog.ask(self, "Stop here?",
		"%d part%s not ticked off yet. Your time still counts if you save." % [
			left, " is" if left == 1 else "s are"],
		[["Keep going", "GreenButton"], ["Save and stop", "Button"], ["Throw away", "DangerButton"]])
	if answer == 1:
		_finish()
	elif answer == 2:
		_leave()
		main.save()
		main.show_home()


func _finish() -> void:
	var record := tracker.build_record(Utils.now())
	_leave()
	if record.focus_seconds() == 0:
		main.save()
		main.show_home()
		return
	var summary := Rewards.finish_session(main.user, task, record)
	main.save()
	main.show_results(summary)


func _leave() -> void:
	_leaving = true
	main.user.active_session = {}
