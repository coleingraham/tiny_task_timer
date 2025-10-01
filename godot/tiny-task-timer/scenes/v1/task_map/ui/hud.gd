extends Control

@export var task: TaskData
@export var subtask: SubtaskData

signal task_finished

@onready var label = $HBoxContainer/Label


func _process(_delta: float) -> void:
	if subtask and task:
		label.text = "%s: %s (Total: %s)" % [
			subtask.task_name,
			Utils.seconds_to_hms(subtask.current_time),
			Utils.seconds_to_hms(task.current_time())]


func _on_finished_button_pressed() -> void:
	emit_signal("task_finished")
