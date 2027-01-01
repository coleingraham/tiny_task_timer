extends Resource
class_name TaskData
## A quest: an ordered list of parts, plus every session ever recorded for it.

enum GoalMode {
	RACE, ## Less focus time is better (chores, homework).
	PRACTICE, ## More focus time is better (reading, piano).
}

const BREAK_UID := "break"

@export var uid: String = ""
@export var task_name: String
@export var subtasks: Array[SubtaskData]
@export var break_subtask: SubtaskData
@export var goal_mode: GoalMode = GoalMode.RACE
@export var color_idx: int = 0
## Removed quests are only hidden, so their time still counts in the stats.
@export var archived: bool = false
@export var sessions: Array[SessionRecord] = []


func _init() -> void:
	if not break_subtask:
		break_subtask = SubtaskData.new()
		break_subtask.task_name = "Break"


func subtask_by_uid(id: String) -> SubtaskData:
	for subtask in subtasks:
		if subtask.uid == id:
			return subtask
	return null


## Lowest colour slot no current part is using.
func next_color_idx() -> int:
	var used := subtasks.map(func(s: SubtaskData) -> int: return s.color_idx)
	var idx := 0
	while idx in used:
		idx += 1
	return idx


func add_subtask(part_name: String, spot := "") -> SubtaskData:
	var subtask := SubtaskData.new()
	subtask.uid = Utils.new_uid()
	subtask.task_name = part_name
	subtask.color_idx = next_color_idx()
	subtask.spot = spot
	subtasks.append(subtask)
	return subtask
