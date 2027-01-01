extends Node
class_name Main
## Owns the save data and decides which screen is showing.

var state: GameState
var user: User
var screen: Screen

@onready var house: House = $House
@onready var screens: CanvasLayer = $Screens


func _ready() -> void:
	# The back button is handled in _notification instead of closing the app.
	get_tree().quit_on_go_back = false
	state = Utils.load_game_state()
	Sfx.enabled = state.sound_on
	show_profiles()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_back()
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED:
			if screen is SessionScreen:
				screen.checkpoint()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()


func save() -> void:
	Utils.save_game_state(state)


func toggle_sound() -> bool:
	state.sound_on = not state.sound_on
	Sfx.enabled = state.sound_on
	save()
	return state.sound_on


func show_profiles() -> void:
	user = null
	_show(ProfileScreen.new())


func choose_user(chosen: User) -> void:
	user = chosen
	house.setup(user.avatar_id, Rewards.level_for_xp(user.xp))
	show_home()
	_offer_resume()


func show_home() -> void:
	_show(HomeScreen.new())


func show_editor(task: TaskData = null) -> void:
	_show(QuestEditor.new(task))


func show_stats(task: TaskData = null) -> void:
	_show(StatsScreen.new(task))


func show_badges() -> void:
	_show(BadgesScreen.new())


func show_session(task: TaskData, tracker: SessionTracker = null) -> void:
	_show(SessionScreen.new(tracker if tracker else SessionTracker.new(task)))


func show_results(summary: Dictionary) -> void:
	_show(ResultsScreen.new(summary))


func _back() -> void:
	var dialogs := get_tree().get_nodes_in_group("dialogs")
	if not dialogs.is_empty():
		dialogs[-1].answer(-1)
	elif screen:
		screen.go_back()


func _show(next: Screen) -> void:
	if screen:
		screen.queue_free()
	house.wandering = false
	house.set_spots_active(false)
	house.set_bubble("")
	screen = next
	screen.main = self
	screens.add_child(screen)
	screen.modulate.a = 0.0
	create_tween().tween_property(screen, "modulate:a", 1.0, 0.15)


## The app was closed mid-run: pick up where the clock was.
func _offer_resume() -> void:
	if user.active_session.is_empty():
		return
	var task := user.task_by_uid(user.active_session.task)
	if not task or task.archived:
		user.active_session = {}
		return
	var tracker := SessionTracker.from_dict(task, user.active_session)
	var answer := await Dialog.ask(self, "Keep going?",
		"You were in the middle of %s, with %s on the clock." % [
			task.task_name, Utils.format_time(tracker.focus_seconds())],
		[["Throw it away", "DangerButton"], ["Keep going", "GreenButton"]])
	if answer == 1:
		show_session(task, tracker)
	elif answer == 0:
		user.active_session = {}
		save()
