extends VBoxContainer

@export var data: SubtaskData

signal started

@onready var task_name: Label = $HBoxContainer/TextEdit
@onready var start_button: Button = $HBoxContainer/StartButton

var active = false


func tick():
	if active:
		data.current_time += 1


func finish():
	active = false
	data.previous_time = data.current_time
	data.longest_time = max(data.longest_time, data.previous_time)
	data.current_time = 0


func _ready() -> void:
	task_name.text = data.task_name
	data.current_time = 0


func _on_start_button_pressed() -> void:
	emit_signal("started", self)
