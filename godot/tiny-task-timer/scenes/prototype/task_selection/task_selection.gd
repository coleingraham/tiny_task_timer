extends VBoxContainer

@export var user_data: User

signal edit_task
signal start_task
signal exit_tasks

@onready var profile_label: Label = $ProfileLabel
@onready var task_rows: VBoxContainer = $ScrollContainer/VBoxContainer
@onready var row_scene = preload("res://scenes/prototype/task_selection/TaskRow.tscn")


func add_row(data):
	var tmp = row_scene.instantiate()
	tmp.data = data
	tmp.connect("edit_task", _on_edit_task)
	tmp.connect("start_task", _on_start_task)
	task_rows.add_child(tmp)


func _ready() -> void:
	profile_label.text = user_data.user_name
	for data in user_data.task_list:
		add_row(data)

func _on_edit_task(data):
	emit_signal("edit_task", data)


func _on_start_task(data):
	emit_signal("start_task", data)


func _on_add_button_pressed() -> void:
	var data: TaskData = TaskData.new()
	user_data.task_list.append(data)
	emit_signal("edit_task", data)


func _on_end_button_pressed() -> void:
	emit_signal("exit_tasks")
