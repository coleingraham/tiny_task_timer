extends Resource
class_name TaskData

@export var task_name: String
@export var subtasks: Array[SubtaskData]
@export var break_subtask: SubtaskData


func _init():
	if not break_subtask:
		break_subtask = SubtaskData.new()
		break_subtask.task_name = "Break"


func previous_time() -> int:
	var total: int = break_subtask.previous_time
	for subtask in subtasks:
		total += subtask.previous_time
	return total


func longest_time() -> int:
	var total: int = break_subtask.longest_time
	for subtask in subtasks:
		total += subtask.longest_time
	return total
