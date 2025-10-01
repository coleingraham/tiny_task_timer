extends Node2D

@export var data: TaskData

signal finished

@onready var character = $Character
@onready var task_locations = $TaskLocations
@onready var ui_layer = $UICanvasLayer
@onready var timer: Timer = $Timer
@onready var hud = $UICanvasLayer/Hud

var subtask_select_scene = preload("res://scenes/v1/task_map/ui/SubtaskSelection.tscn")
var active_subtask


func _ready() -> void:
	hud.task = data
	for location in task_locations.get_children():
		location.connect("task_location_clicked", _on_task_location_task_location_clicked)


func _on_task_location_task_location_clicked(pos) -> void:
	var tmp = subtask_select_scene.instantiate()
	tmp.task_data = data
	tmp.pos = pos
	ui_layer.add_child(tmp)
	tmp.connect("chose_task", _on_chose_subtask)


func _on_timer_timeout() -> void:
	if active_subtask:
		active_subtask.tick()


func _on_chose_subtask(subtask, pos):
	if timer.is_stopped():
		timer.start()
	
	active_subtask = subtask
	hud.subtask = subtask
	character.move_to(pos)


func _on_task_finished() -> void:
	timer.stop()
	
	for subtask in data.get_subtasks():
		subtask.done()
	
	emit_signal("finished")
