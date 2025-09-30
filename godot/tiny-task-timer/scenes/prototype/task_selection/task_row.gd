extends HBoxContainer

@export var data: TaskData

signal edit_task
signal start_task

@onready var label: Label = $TaskNameLabel
@onready var previous_time_label: Label = $PreviousTimeLabel
@onready var longest_time_label: Label = $LongestLabel


func _ready() -> void:
	label.text = data.task_name
	previous_time_label.text = 'Previous: ' + Utils.seconds_to_hms(data.previous_time())
	longest_time_label.text = 'Longest: ' + Utils.seconds_to_hms(data.longest_time())


func _on_button_pressed() -> void:
	emit_signal("start_task", data)


func _on_edit_button_pressed() -> void:
	emit_signal("edit_task", data)
