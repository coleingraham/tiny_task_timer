extends Node
class_name Utils

const save_path: String = "user://ttt_save.tres"


static func seconds_to_hms(total_seconds: int) -> String:
	@warning_ignore("integer_division")
	var hours: int = total_seconds / 3600
	@warning_ignore("integer_division")
	var minutes: int = (total_seconds % 3600) / 60
	var seconds: int = total_seconds % 60

	return "%02d:%02d:%02d" % [hours, minutes, seconds]


static func save_game_state(game_state: GameState):
	var error = ResourceSaver.save(game_state, save_path)
	if error != OK:
		print("Error saving player data: ", error)
	else:
		pass
		# print("Player data saved successfully to: ", save_path)


static func load_game_state() -> GameState:
	if ResourceLoader.exists(save_path):
		var game_state: GameState = ResourceLoader.load(save_path)
		# print("Player data loaded successfully.")
		return game_state
	else:
		print("No player data found at: ", save_path)
		return null
