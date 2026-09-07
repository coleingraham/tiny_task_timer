extends Control

@export var task: TaskData
@export var subtask: SubtaskData

signal task_finished

@onready var label = $HBoxContainer/Label
@onready var timer = $Timer


func _process(_delta: float) -> void:
	if subtask and task:
		label.text = "%s: %s (Total: %s)" % [
			subtask.task_name,
			Utils.seconds_to_hms(subtask.current_time),
			Utils.seconds_to_hms(task.current_time())]


func _on_finished_button_pressed() -> void:
	if not timer.is_stopped():
		for x in task.get_subtasks():
			x.done()
	emit_signal("task_finished")


func _on_timer_timeout() -> void:
	if subtask:
		subtask.tick()
