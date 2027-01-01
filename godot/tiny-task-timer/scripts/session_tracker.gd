extends RefCounted
class_name SessionTracker
## The live split timer.
##
## Time is measured from the wall clock instead of counting ticks, so it stays right
## when Android suspends the app or a frame is slow. Callers pass `now` in, which also
## makes this testable without waiting.

## A jump longer than this means the app was asleep. We ask before counting it.
const GAP_SECONDS := 300.0

var task: TaskData
var elapsed: Dictionary = {}
var done: Array = []
## Uid being timed: a part, BREAK_UID, or "" when the clock is stopped.
var current := ""
## Part to go back to after a break.
var last_part := ""
var laps: Array = []
var started_at := 0.0
var pending_gap := 0.0

var _last_now := -1.0


func _init(p_task: TaskData) -> void:
	task = p_task
	for subtask in task.subtasks:
		elapsed[subtask.uid] = 0.0
	elapsed[TaskData.BREAK_UID] = 0.0


func has_started() -> bool:
	return started_at > 0.0


func advance(now: float) -> void:
	var delta := now - _last_now if _last_now >= 0.0 else 0.0
	_last_now = now
	if current == "" or delta <= 0.0:
		return
	if delta > GAP_SECONDS:
		pending_gap += delta
		return
	_add_time(delta)


## Answer to "were you still working while the app was asleep?"
func resolve_gap(count_it: bool) -> void:
	if count_it and current != "":
		_add_time(pending_gap)
	pending_gap = 0.0


func switch_to(uid: String, now: float) -> void:
	advance(now)
	if started_at <= 0.0:
		started_at = now
	done.erase(uid)
	if uid == current:
		return
	current = uid
	if uid != TaskData.BREAK_UID:
		last_part = uid
	laps.append({"uid": uid, "secs": 0.0})


## Ticks off the current part and moves to the next open one. Stops if none are left.
func complete_current(now: float) -> void:
	advance(now)
	if current == "" or current == TaskData.BREAK_UID:
		return
	if current not in done:
		done.append(current)
	var next := next_open(current)
	if next == "":
		current = ""
	else:
		switch_to(next, now)


## First unfinished part after `from`, wrapping around. "" if everything is done.
func next_open(from: String = "") -> String:
	var ids := task.subtasks.map(func(s: SubtaskData) -> String: return s.uid)
	var start := ids.find(from) + 1
	for i in ids.size():
		var id: String = ids[(start + i) % ids.size()]
		if id not in done and id != from:
			return id
	return ""


func all_done() -> bool:
	return done.size() == task.subtasks.size()


func focus_seconds() -> float:
	var total := 0.0
	for uid: String in elapsed:
		if uid != TaskData.BREAK_UID:
			total += elapsed[uid]
	return total


func build_record(now: float) -> SessionRecord:
	advance(now)
	var record := SessionRecord.new()
	record.started_at = int(started_at)
	record.ended_at = int(now)
	record.local_day = Utils.local_day(started_at)
	for subtask in task.subtasks:
		record.splits[subtask.uid] = roundi(elapsed[subtask.uid])
		record.names[subtask.uid] = subtask.task_name
	record.done = done.duplicate()
	record.break_seconds = roundi(elapsed[TaskData.BREAK_UID])
	for lap: Dictionary in laps:
		if lap.secs >= 1.0:
			record.laps.append({"uid": lap.uid, "secs": roundi(lap.secs)})
	return record


## Snapshot stored in the save file so a crash or a killed app loses nothing.
func to_dict() -> Dictionary:
	return {
		"task": task.uid, "elapsed": elapsed.duplicate(), "done": done.duplicate(),
		"current": current, "last_part": last_part, "laps": laps.duplicate(true),
		"started_at": started_at,
	}


static func from_dict(p_task: TaskData, state: Dictionary) -> SessionTracker:
	var tracker := SessionTracker.new(p_task)
	for uid: String in state.elapsed:
		if uid in tracker.elapsed:
			tracker.elapsed[uid] = state.elapsed[uid]
	tracker.done = state.done.filter(func(id: String) -> bool: return id in tracker.elapsed)
	tracker.current = state.current if state.current in tracker.elapsed else ""
	tracker.last_part = state.last_part if state.last_part in tracker.elapsed else ""
	tracker.laps = state.laps.duplicate(true)
	tracker.started_at = state.started_at
	return tracker


func _add_time(secs: float) -> void:
	elapsed[current] += secs
	if not laps.is_empty():
		laps[-1].secs += secs
