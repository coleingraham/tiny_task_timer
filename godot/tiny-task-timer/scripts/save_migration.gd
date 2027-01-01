extends RefCounted
class_name SaveMigration
## Upgrades version 1 saves, where each part only had a list of past times.


static func upgrade(state: GameState) -> void:
	if state.version >= GameState.CURRENT_VERSION:
		return
	for user: User in state.user_profiles.values():
		_upgrade_user(user)
	state.version = GameState.CURRENT_VERSION


static func _upgrade_user(user: User) -> void:
	for i in user.task_list.size():
		var task := user.task_list[i]
		task.uid = Utils.new_uid()
		task.color_idx = i
		if task.task_name.strip_edges() == "":
			task.task_name = "Quest %d" % (i + 1)
		for j in task.subtasks.size():
			var subtask := task.subtasks[j]
			subtask.uid = Utils.new_uid()
			subtask.color_idx = j
			if subtask.task_name.strip_edges() == "":
				subtask.task_name = "Part %d" % (j + 1)
		_convert_history(task)
		# A quest needs at least one part to be playable.
		if task.subtasks.is_empty():
			task.add_subtask(task.task_name)
		for session in task.sessions:
			user.xp += Rewards.focus_xp(session.focus_seconds())


static func _convert_history(task: TaskData) -> void:
	var breaks := task.break_subtask.history
	for i in breaks.size():
		var record := SessionRecord.new()
		record.break_seconds = breaks[i]
		for subtask in task.subtasks:
			var secs := subtask.history[i] if i < subtask.history.size() else 0
			record.splits[subtask.uid] = secs
			record.names[subtask.uid] = subtask.task_name
			# The old app had no "done" tick; time spent is the best evidence we have.
			if secs > 0:
				record.done.append(subtask.uid)
		if record.focus_seconds() > 0:
			task.sessions.append(record)
	for subtask: SubtaskData in task.subtasks + [task.break_subtask]:
		subtask.history = [] as Array[int]
		subtask.longest_time = 0
