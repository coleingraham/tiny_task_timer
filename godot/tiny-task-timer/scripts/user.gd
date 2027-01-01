extends Resource
class_name User

@export var user_name: String
@export var avatar_id: int = 0
@export var task_list: Array[TaskData] = []
@export var xp: int = 0
## Badge id -> unix time it was earned.
@export var badges: Dictionary = {}
## SessionTracker snapshot of a session in progress, or empty.
@export var active_session: Dictionary = {}


func open_tasks() -> Array[TaskData]:
	return task_list.filter(func(t: TaskData) -> bool: return not t.archived)


func task_by_uid(id: String) -> TaskData:
	for task in task_list:
		if task.uid == id:
			return task
	return null


func add_task(task: TaskData) -> void:
	var used := open_tasks().map(func(t: TaskData) -> int: return t.color_idx)
	task.color_idx = 0
	while task.color_idx in used:
		task.color_idx += 1
	if task.uid == "":
		task.uid = Utils.new_uid()
	task_list.append(task)
