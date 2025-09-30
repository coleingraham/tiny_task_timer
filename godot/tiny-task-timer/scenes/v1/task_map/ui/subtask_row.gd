extends Button

@export var subtask: SubtaskData

signal chose_subtask


func _ready() -> void:
	text = subtask.task_name


func _on_pressed() -> void:
	emit_signal("chose_subtask", subtask)
