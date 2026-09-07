extends MarginContainer


@export var game_state: GameState

signal load_profile

@onready var new_profile_button: Button = $VBoxContainer/NewProfileButton
@onready var profile_container: VBoxContainer = $VBoxContainer/ScrollContainer/ProfileVBoxContainer

var profile_row = preload("res://scenes/prototype/profile_selection/ProfileRow.tscn")
var new_profile_scene = preload("res://scenes/prototype/profile_selection/NewProfile.tscn")
var confirm_delete_scene = preload("res://scenes/prototype/profile_selection/ConfirmDelete.tscn")
var profile_exists_scene = preload("res://scenes/prototype/profile_selection/HaveProfileWarning.tscn")


func save():
	Utils.save_game_state(game_state)

func load_data():
	var state = Utils.load_game_state()
	if not state:
		state = GameState.new()
		Utils.save_game_state(state)
	game_state = state


func populate_profiles():
	var tmp
	for child in profile_container.get_children():
		child.queue_free()
	
	for profile in game_state.user_profiles.values():
		tmp = profile_row.instantiate()
		tmp.user_data = profile
		profile_container.add_child(tmp)
		tmp.connect("load_profile", _on_load_profile)
		tmp.connect("delete_profile", _on_delete_profile_request)


func add_profile(profile_name, avatar_id):
	if game_state.user_profiles.has(profile_name):
		var tmp = profile_exists_scene.instantiate()
		add_child(tmp)
		return
	
	var profile: User = User.new()
	profile.user_name = profile_name
	profile.avatar_id = avatar_id
	game_state.user_profiles[profile_name] = profile
	save()
	populate_profiles()


func new_profile():
	var tmp = new_profile_scene.instantiate()
	add_child(tmp)
	tmp.connect("create_profile", _on_create_profile)


func delete_profile(user_name):
	game_state.user_profiles.erase(user_name)
	save()
	populate_profiles()


func _ready() -> void:
	load_data()
	populate_profiles()


func _on_create_profile(profile_name, avatar_id):
	add_profile(profile_name, avatar_id)


func _on_load_profile(user_data):
	emit_signal("load_profile", user_data)


func _on_delete_profile_request(user_data):
	var tmp = confirm_delete_scene.instantiate()
	tmp.user_name = user_data.user_name
	add_child(tmp)
	tmp.connect("confirm_delete", _on_confirm_delete_profile)


func _on_confirm_delete_profile(user_name):
	delete_profile(user_name)


func _on_new_profile_button_pressed() -> void:
	new_profile()
