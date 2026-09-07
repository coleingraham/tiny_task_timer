extends Control

@export var user_data: User

var editor_scene = preload("res://scenes/prototype/task_editor/TaskEditRow.tscn")
var profile_scene = preload("res://scenes/prototype/profile_selection/ProfileSelection.tscn")
var choose_selection_scene = preload("res://scenes/prototype/task_selection/TaskSelection.tscn")
#var task_scene = preload("res://scenes/prototype/task_timer/Task.tscn")
var task_scene = preload("res://scenes/v1/task_map/TestMap.tscn")

var current_scene
var game_state: GameState


func save():
	if game_state:
		Utils.save_game_state(game_state)


func profile_selection():
	if current_scene:
		current_scene.queue_free()
		
	var tmp = profile_scene.instantiate()
	add_child(tmp)
	tmp.connect("load_profile", _on_load_profile)
	current_scene = tmp


func edit_task(data):
	if current_scene:
		current_scene.queue_free()
	
	var tmp = editor_scene.instantiate()
	tmp.data = data
	add_child(tmp)
	tmp.connect("done", _on_edit_done)
	current_scene = tmp


func task_selection():
	if current_scene:
		current_scene.queue_free()
		
	var tmp = choose_selection_scene.instantiate()
	tmp.user_data = user_data
	add_child(tmp)
	tmp.connect("edit_task", _on_edit_task)
	tmp.connect("start_task", _on_start_task)
	tmp.connect("exit_tasks", _on_exit_tasks)
	current_scene = tmp
	
	save()


func do_task(data):
	if current_scene:
		current_scene.queue_free()
		
	var tmp = task_scene.instantiate()
	tmp.data = data
	tmp.avatar_id = user_data.avatar_id
	add_child(tmp)
	tmp.connect("finished", _on_finished_task)
	current_scene = tmp


func _ready() -> void:
	profile_selection()


func _on_load_profile(user):
	user_data = user
	game_state = current_scene.game_state
	task_selection()


func _on_edit_task(data):
	edit_task(data)


func _on_edit_done():
	task_selection()


func _on_start_task(data):
	do_task(data)


func _on_finished_task():
	task_selection()


func _on_exit_tasks():
	profile_selection()
