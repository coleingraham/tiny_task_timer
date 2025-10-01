extends CenterContainer

@export var task_data: TaskData

signal chose_task

@onready var subtask_container = $VBoxContainer/SubtaskVBoxContainer

var row_scene = preload("res://scenes/v1/task_map/ui/SubtaskRow.tscn")
var pos


func _ready() -> void:
	var tmp = row_scene.instantiate()
	tmp.subtask = task_data.break_subtask
	subtask_container.add_child(tmp)
	tmp.connect("chose_subtask", _on_chose_subtask)
	
	for subtask in task_data.subtasks:
		tmp = row_scene.instantiate()
		tmp.subtask = subtask
		subtask_container.add_child(tmp)
		tmp.connect("chose_subtask", _on_chose_subtask)


func _on_chose_subtask(subtask):
	emit_signal("chose_task", subtask, pos)
	queue_free()


func _on_cancel_button_pressed() -> void:
	queue_free()
