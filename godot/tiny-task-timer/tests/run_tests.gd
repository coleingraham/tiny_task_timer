extends SceneTree
## godot --headless --script tests/run_tests.gd
## Exits with 1 if anything fails.

const SAVE := "user://test_save.tres"

var _failed := 0
var _checks := 0


func _initialize() -> void:
	for method in get_method_list():
		if method.name.begins_with("test_"):
			_clean()
			call(method.name)
	_clean()
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed else 0)


func check(actual: Variant, expected: Variant, what: String) -> void:
	_checks += 1
	if actual != expected:
		_failed += 1
		printerr("FAIL %s: expected %s, got %s" % [what, expected, actual])


func _clean() -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with("test_save"):
			DirAccess.remove_absolute("user://" + file)


func make_task(mode := TaskData.GoalMode.RACE) -> TaskData:
	var task := TaskData.new()
	task.uid = Utils.new_uid()
	task.task_name = "Homework"
	task.goal_mode = mode
	task.add_subtask("Reading")
	task.add_subtask("Writing")
	return task


func make_run(task: TaskData, secs: Array, day := 100, complete := true) -> SessionRecord:
	var record := SessionRecord.new()
	record.local_day = day
	for i in task.subtasks.size():
		record.splits[task.subtasks[i].uid] = secs[i]
		if complete:
			record.done.append(task.subtasks[i].uid)
	return record


func test_time_format() -> void:
	check(Utils.format_time(75), "1:15", "minutes")
	check(Utils.format_time(3675), "1:01:15", "hours")
	check(Utils.format_delta(-65), "−1:05", "ahead")
	check(Utils.format_delta(5), "+0:05", "behind")
	check(Utils.weekday(0), 3, "1970-01-01 was a Thursday")
	check(Utils.format_day(0), "Jan 1", "day name")


func test_tracker_counts_each_part() -> void:
	var task := make_task()
	var a := task.subtasks[0].uid
	var b := task.subtasks[1].uid
	var tracker := SessionTracker.new(task)
	tracker.advance(1000.0)
	tracker.advance(1100.0)
	check(tracker.focus_seconds(), 0.0, "nothing counts before starting")
	tracker.switch_to(a, 1100.0)
	tracker.switch_to(TaskData.BREAK_UID, 1160.0)
	tracker.switch_to(a, 1190.0)
	tracker.complete_current(1200.0)
	check(tracker.current, b, "moves on to the next part")
	tracker.complete_current(1240.0)
	check(tracker.current, "", "clock stops when all is done")
	var record := tracker.build_record(1300.0)
	check(record.splits[a], 70, "first part")
	check(record.splits[b], 40, "second part")
	check(record.break_seconds, 30, "break is separate")
	check(record.focus_seconds(), 110, "focus leaves out breaks")
	check(record.is_complete(), true, "complete")
	check(record.laps.size(), 4, "laps in order")


func test_tracker_reopens_a_part() -> void:
	var task := make_task()
	var tracker := SessionTracker.new(task)
	tracker.switch_to(task.subtasks[0].uid, 10.0)
	tracker.complete_current(20.0)
	tracker.switch_to(task.subtasks[0].uid, 30.0)
	check(tracker.done, [], "tapping a ticked part unticks it")
	tracker.complete_current(40.0)
	check(tracker.current, task.subtasks[1].uid, "then returns to the open one")


func test_tracker_asks_about_long_gaps() -> void:
	var task := make_task()
	var uid := task.subtasks[0].uid
	var tracker := SessionTracker.new(task)
	tracker.switch_to(uid, 1000.0)
	tracker.advance(1200.0)
	check(tracker.elapsed[uid], 200.0, "a short sleep counts by itself")
	tracker.advance(9200.0)
	check(tracker.elapsed[uid], 200.0, "a long sleep is held back")
	check(tracker.pending_gap, 8000.0, "and remembered")
	tracker.resolve_gap(true)
	check(tracker.elapsed[uid], 8200.0, "until it's confirmed")
	tracker.advance(9100.0)
	check(tracker.elapsed[uid], 8200.0, "clock set back never subtracts")


func test_tracker_survives_restart() -> void:
	var task := make_task()
	var tracker := SessionTracker.new(task)
	tracker.switch_to(task.subtasks[0].uid, 1000.0)
	tracker.complete_current(1060.0)
	tracker.advance(1070.0)
	var copy := SessionTracker.from_dict(task, tracker.to_dict())
	copy.advance(5000.0)
	copy.advance(5005.0)
	check(copy.focus_seconds(), 75.0, "time away isn't counted")
	check(copy.done.size(), 1, "ticks are kept")


func test_best_run() -> void:
	var task := make_task()
	check(Stats.best_session(task), null, "no runs")
	task.sessions.append(make_run(task, [10, 10], 100, false))
	check(Stats.best_session(task), null, "giving up early is no record")
	task.sessions.append(make_run(task, [100, 100]))
	task.sessions.append(make_run(task, [120, 60]))
	check(Stats.best_session(task).focus_seconds(), 180, "race: fastest")
	check(Stats.best_split(task, task.subtasks[0].uid), 100, "best part from another run")
	task.goal_mode = TaskData.GoalMode.PRACTICE
	check(Stats.best_session(task).focus_seconds(), 200, "practice: longest")
	task.goal_mode = TaskData.GoalMode.RACE
	task.add_subtask("Math")
	check(Stats.best_session(task), null, "new parts make it a new race")


func test_streak() -> void:
	var user := User.new()
	var task := make_task()
	user.add_task(task)
	var monday := 102 * 7 + 4
	check(Utils.weekday(monday), 0, "test day is a Monday")
	for day in [monday - 4, monday - 3]:
		task.sessions.append(make_run(task, [60, 60], day))
	check(Stats.streak(user, monday), 2, "a quiet weekend and an unplayed today are fine")
	check(Stats.streak(user, monday + 1), 0, "a missed Monday isn't")
	task.sessions.append(make_run(task, [60, 60], monday))
	check(Stats.streak(user, monday), 3, "keeps going")


func test_rewards() -> void:
	var user := User.new()
	var task := make_task()
	user.add_task(task)
	var first := Rewards.finish_session(user, task, make_run(task, [300, 300]))
	check(first.beat_best, false, "a first run beats nothing")
	check(first.session.xp, 120, "10 minutes and finished")
	check(first.stars, 3, "first run stars")
	check(first.new_badges[0].id, "first", "first badge")
	check(first.level_after, 2, "level up at 100 XP")
	var second := Rewards.finish_session(user, task, make_run(task, [240, 320]))
	check(second.beat_best, true, "faster run")
	check(second.golds, [task.subtasks[0].uid] as Array[String], "only the faster part is gold")
	var slow := Rewards.finish_session(user, task, make_run(task, [600, 600]))
	check(slow.stars, 2, "slow but finished")
	var spam := Rewards.finish_session(user, task, make_run(task, [1, 1]))
	check(spam.beat_best, false, "and is no record")
	check(Stats.best_session(task).focus_seconds(), 560, "so the real best stays")
	check(spam.session.xp <= 2, true, "tapping through earns next to nothing")
	check(Rewards.focus_xp(36000), 600, "a forgotten timer is capped")


func test_chart_data() -> void:
	var user := User.new()
	var task := make_task()
	user.add_task(task)
	task.sessions.append(make_run(task, [60, 30], 100))
	task.sessions.append(make_run(task, [10, 0], 101, false))
	task.sessions.append(make_run(task, [99, 99], -1))
	var removed := make_task()
	user.add_task(removed)
	removed.sessions.append(make_run(removed, [5, 5], 101))
	removed.archived = true
	var all := Stats.focus_over_time(user, null, 100, 102, 1)
	check(all.series[0].values, [90, 10, 0] as Array[int], "per day")
	check(all.series[1].name, "Other", "removed quests are grouped")
	check(all.series[1].values, [0, 10, 0] as Array[int], "and still counted")
	var parts := Stats.focus_over_time(user, task, 100, 102, 7)
	check(parts.series[0].values, [70] as Array[int], "per week and part")
	check(Stats.run_times(task).size(), 2, "unfinished races stay off the run chart")


func test_save_round_trip() -> void:
	var state := GameState.new()
	state.version = GameState.CURRENT_VERSION
	var user := User.new()
	user.user_name = "Ada"
	state.user_profiles["Ada"] = user
	var task := make_task()
	user.add_task(task)
	Rewards.finish_session(user, task, make_run(task, [300, 200]))
	check(Utils.save_game_state(state, SAVE), true, "saves")
	check(Utils.save_game_state(state, SAVE), true, "saves over itself")
	var loaded: User = Utils.load_game_state(SAVE).user_profiles["Ada"]
	check(loaded.task_list[0].sessions[0].focus_seconds(), 500, "runs are kept")
	check(loaded.xp, user.xp, "XP is kept")
	check(loaded.task_list[0].uid, task.uid, "ids are kept")


func test_broken_save_falls_back() -> void:
	var state := GameState.new()
	state.version = GameState.CURRENT_VERSION
	state.user_profiles["Ada"] = User.new()
	Utils.save_game_state(state, SAVE)
	Utils.save_game_state(state, SAVE)
	print("(an error about a broken file is expected here)")
	FileAccess.open(SAVE, FileAccess.WRITE).store_string("[gd_resource broken")
	check(Utils.load_game_state(SAVE).user_profiles.has("Ada"), true, "uses the backup")


func test_old_save_is_upgraded() -> void:
	# What the first version of the app wrote.
	var state := GameState.new()
	var user := User.new()
	user.user_name = "Ada"
	state.user_profiles["Ada"] = user
	var task := TaskData.new()
	task.task_name = "Homework"
	task.break_subtask.history = [5, 0] as Array[int]
	var reading := SubtaskData.new()
	reading.task_name = "Reading"
	reading.history = [600, 300] as Array[int]
	task.subtasks = [reading] as Array[SubtaskData]
	var empty := TaskData.new()
	empty.task_name = "Chores"
	user.task_list = [task, empty] as Array[TaskData]
	ResourceSaver.save(state, SAVE)

	var loaded := Utils.load_game_state(SAVE)
	var upgraded := loaded.user_profiles["Ada"].task_list[0]
	check(upgraded.sessions.size(), 2, "each past time becomes a run")
	check(upgraded.sessions[0].focus_seconds(), 600, "with its time")
	check(upgraded.sessions[0].break_seconds, 5, "and break")
	check(upgraded.sessions[0].local_day, -1, "but no date")
	check(Stats.best_session(upgraded).focus_seconds(), 300, "old runs can be beaten")
	check(loaded.user_profiles["Ada"].xp, 150, "old time earns XP")
	check(loaded.user_profiles["Ada"].task_list[1].subtasks.size(), 1, "every quest is playable")
	check(FileAccess.file_exists("user://test_save.v1.tres"), true, "original is kept")
	var again := Utils.load_game_state(SAVE)
	check(again.user_profiles["Ada"].task_list[0].sessions.size(), 2, "only upgraded once")
