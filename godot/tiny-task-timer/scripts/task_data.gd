extends Resource
class_name TaskData

@export var task_name: String
@export var subtasks: Array[SubtaskData]
@export var break_subtask: SubtaskData


func get_subtasks() -> Array[SubtaskData]:
	var out: Array[SubtaskData] = [break_subtask]
	out.append_array(subtasks)
	return out


func _init():
	if not break_subtask:
		break_subtask = SubtaskData.new()
		break_subtask.task_name = "Break"


func current_time() -> int:
	var total: int = break_subtask.current_time
	for subtask in subtasks:
		total += subtask.current_time
	return total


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
