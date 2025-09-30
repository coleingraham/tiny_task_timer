extends VBoxContainer

@export var data: TaskData

signal finished

@onready var task_name: Label = $HBoxContainer/TextEdit
@onready var finished_button: Button = $FinishedButton
@onready var timer: Timer = $Timer
@onready var subtask_container: VBoxContainer = $SubtaskVBoxContainer
@onready var subtask_scene = preload("res://scenes/prototype/task_timer/Subtask.tscn")

var active_subtask


func add_subtask(subtask):
	var tmp = subtask_scene.instantiate()
	tmp.data = subtask
	tmp.connect("started", _on_subtask_started)
	subtask_container.add_child(tmp)

func load_subtasks():
	add_subtask(data.break_subtask)
	for subtask in data.subtasks:
		add_subtask(subtask)

func _ready() -> void:
	task_name.text = data.task_name
	load_subtasks()


func _on_subtask_started(node):
	if timer.is_stopped():
		timer.start()

	for child in subtask_container.get_children():
		child.active = false
	node.active = true
	active_subtask = node


func _on_timer_timeout() -> void:
	if active_subtask:
		active_subtask.tick()
	
	for child in subtask_container.get_children():
		print(child.data.task_name, ' ', Utils.seconds_to_hms(child.data.current_time))


func _on_finished_button_pressed() -> void:
	timer.stop()
	
	for child in subtask_container.get_children():
		child.finish()
	
	print(data.break_subtask.task_name, ' ', data.break_subtask.current_time, ' ', data.break_subtask.previous_time, ' ', data.break_subtask.longest_time)
	for subtask in data.subtasks:
		print(subtask.task_name, ' ', subtask.current_time, ' ', subtask.previous_time, ' ', subtask.longest_time)
	
	emit_signal("finished")
