extends Resource
class_name SubtaskData

@export var task_name: String
@export var history: Array[int] = []
@export var previous_time: int = 0
@export var longest_time: int = 0

var current_time: int = 0


func tick():
	current_time += 1


func peek():
	print(
		task_name,
		' ',
		current_time,
		' ',
		history,
		' ',
		previous_time,
		' ',
		longest_time,
		' ',
		self)


func done():
	history.append(current_time)
	previous_time = current_time
	if longest_time > 0:
		longest_time = max(longest_time, previous_time)
	else:
		longest_time = previous_time
	current_time = 0
