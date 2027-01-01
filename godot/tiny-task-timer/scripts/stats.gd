extends RefCounted
class_name Stats
## Read-only questions about a player's history.

## Shorter sessions are kept but don't count towards streaks.
const MIN_STREAK_SECONDS := 60
## Anything quicker is a mis-tap, not a record nobody could ever beat.
const MIN_RECORD_SECONDS := 10
## Colour slot for "everything else" in charts.
const OTHER := -1


## The run to beat, or null.
## RACE: the fastest run that ticked off exactly today's parts. Changing the parts
## starts a new record, because the old one is no longer the same race.
## PRACTICE: the run with the most focus time.
static func best_session(task: TaskData) -> SessionRecord:
	var best: SessionRecord = null
	for session in task.sessions:
		var secs := session.focus_seconds()
		if secs <= 0:
			continue
		if task.goal_mode == TaskData.GoalMode.RACE:
			if same_race(task, session) and (not best or secs < best.focus_seconds()):
				best = session
		elif not best or secs > best.focus_seconds():
			best = session
	return best


static func same_race(task: TaskData, session: SessionRecord) -> bool:
	if not session.is_complete() or session.splits.size() != task.subtasks.size():
		return false
	return task.subtasks.all(func(s: SubtaskData) -> bool:
		return session.splits.get(s.uid, 0) >= MIN_RECORD_SECONDS)


## Best time for one part across all runs, or -1.
static func best_split(task: TaskData, uid: String) -> int:
	var best := -1
	for session in task.sessions:
		var secs: int = session.splits.get(uid, 0)
		if secs < MIN_RECORD_SECONDS or uid not in session.done:
			continue
		if best < 0 or is_better(task, secs, best):
			best = secs
	return best


static func is_better(task: TaskData, a: float, b: float) -> bool:
	return a < b if task.goal_mode == TaskData.GoalMode.RACE else a > b


## {"count", "average", "best", "last", "total"} for one part.
static func split_summary(task: TaskData, uid: String) -> Dictionary:
	var times: Array[int] = []
	for session in task.sessions:
		if session.splits.get(uid, 0) > 0:
			times.append(session.splits[uid])
	var total := 0
	for secs in times:
		total += secs
	return {
		"count": times.size(), "total": total,
		"average": roundi(float(total) / times.size()) if times else 0,
		"last": times[-1] if times else 0, "best": best_split(task, uid),
	}


static func active_days(user: User) -> Dictionary:
	var days := {}
	for task in user.task_list:
		for session in task.sessions:
			if session.local_day >= 0 and session.focus_seconds() >= MIN_STREAK_SECONDS:
				days[session.local_day] = true
	return days


## Days in a row with a session. Quiet weekends don't break it, and neither does
## today until it is over.
static func streak(user: User, today: int) -> int:
	var days := active_days(user)
	if days.is_empty():
		return 0
	var first: int = days.keys().min()
	var count := 0
	var day := today
	while day >= first:
		if day in days:
			count += 1
		elif day != today and Utils.weekday(day) < 5:
			break
		day -= 1
	return count


static func totals(user: User, task: TaskData = null, from_day := -1) -> Dictionary:
	var out := {"focus": 0, "breaks": 0, "runs": 0, "bests": 0, "golds": 0}
	for item in user.task_list:
		if task and item != task:
			continue
		for session in item.sessions:
			if from_day >= 0 and session.local_day < from_day:
				continue
			out.focus += session.focus_seconds()
			out.breaks += session.break_seconds
			out.runs += 1
			out.bests += int(session.was_best)
			out.golds += session.golds
	return out


## Focus seconds per day (or per week, from `first_day`), stacked by part when `task`
## is given and by quest otherwise. Undated sessions from old saves are left out.
## Returns {"starts": Array[int], "series": [{"name", "color", "values"}]}.
static func focus_over_time(
		user: User, task: TaskData, first_day: int, last_day: int, step: int) -> Dictionary:
	var starts: Array[int] = []
	for day in range(first_day, last_day + 1, step):
		starts.append(day)
	# Fixed order up front, so filtering never changes a colour.
	var series := {}
	var add := func(key: String, label: String, color: int) -> void:
		var values: Array[int] = []
		values.resize(starts.size())
		values.fill(0)
		series[key] = {"name": label, "color": color, "values": values}
	if task:
		for subtask in task.subtasks:
			if subtask.color_idx < UI.SERIES.size():
				add.call(subtask.uid, subtask.task_name, subtask.color_idx)
	else:
		for item in user.open_tasks():
			if item.color_idx < UI.SERIES.size():
				add.call(item.uid, item.task_name, item.color_idx)
	add.call("other", "Other", OTHER)

	for item in user.task_list:
		if task and item != task:
			continue
		for session in item.sessions:
			if session.local_day < first_day or session.local_day > last_day:
				continue
			@warning_ignore("integer_division")
			var slot := (session.local_day - first_day) / step
			for uid: String in session.splits:
				var key := uid if task else item.uid
				if key not in series:
					key = "other"
				series[key].values[slot] += session.splits[uid]
	return {
		"starts": starts,
		"series": series.values().filter(
			func(s: Dictionary) -> bool: return s.values.max() > 0),
	}


## Oldest to newest [{"day", "secs", "best"}] for the whole quest or one part.
static func run_times(task: TaskData, uid := "", from_day := -1) -> Array:
	var out := []
	for session in task.sessions:
		if from_day >= 0 and session.local_day < from_day:
			continue
		var finished := session.is_complete() if uid == "" else uid in session.done
		var secs: int = session.focus_seconds() if uid == "" else session.splits.get(uid, 0)
		if secs <= 0 or (task.goal_mode == TaskData.GoalMode.RACE and not finished):
			continue
		out.append({"day": session.local_day, "secs": secs, "best": session.was_best and uid == ""})
	return out
