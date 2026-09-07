extends VBoxContainer

@export var data: TaskData

signal done

@onready var task_name: TextEdit = $HBoxContainer/TextEdit
@onready var delete_button: Button = $HBoxContainer/DeleteButton
@onready var subtask_container: VBoxContainer = $MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer
@onready var subtask_row = preload("res://scenes/prototype/task_editor/SubtaskEditRow.tscn")


func init_new_subtask_history(subtask):
	if subtask.history.size() != data.break_subtask.history.size():
		var hist: Array[int] = []
		for _x in data.break_subtask.history:
			hist.append(0)
		subtask.history = hist


func add_subtask(subtask):
	var tmp = subtask_row.instantiate()
	init_new_subtask_history(subtask)
	tmp.data = subtask
	subtask_container.add_child(tmp)


func _ready():
	if not data:
		data = TaskData.new()

	task_name.text = data.task_name
	
	for subtask in data.subtasks:
		add_subtask(subtask)


func _on_delete_button_pressed() -> void:
	queue_free()


func _on_add_task_button_pressed() -> void:
	add_subtask(SubtaskData.new())


func _on_done_button_pressed() -> void:
	var new_subtasks: Array[SubtaskData] = []
	for child in subtask_container.get_children():
		new_subtasks.append(child.data)
	data.subtasks = new_subtasks
	emit_signal("done")


func _on_text_edit_text_changed() -> void:
	data.task_name = task_name.text
