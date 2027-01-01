extends RefCounted
class_name Utils

const SAVE_PATH := "user://ttt_save.tres"


## 75 -> "1:15", 3675 -> "1:01:15"
static func format_time(total_seconds: float) -> String:
	var secs := maxi(int(total_seconds), 0)
	@warning_ignore("integer_division")
	var hours := secs / 3600
	@warning_ignore("integer_division")
	var minutes := (secs % 3600) / 60
	if hours > 0:
		return "%d:%02d:%02d" % [hours, minutes, secs % 60]
	return "%d:%02d" % [minutes, secs % 60]


## Signed difference, like "+0:12" or "−1:05".
static func format_delta(seconds: float) -> String:
	var secs := int(seconds)
	return ("−" if secs < 0 else "+") + format_time(absi(secs))


## 5400 -> "1h 30m", for totals where seconds are noise.
static func format_hours(total_seconds: int) -> String:
	@warning_ignore("integer_division")
	var minutes := total_seconds / 60
	if total_seconds > 0 and minutes == 0:
		return "<1m"
	if minutes < 60:
		return "%dm" % minutes
	@warning_ignore("integer_division")
	return "%dh %02dm" % [minutes / 60, minutes % 60]


static func now() -> float:
	return Time.get_unix_time_from_system()


static func local_day(unix_time: float) -> int:
	var bias_minutes: int = Time.get_time_zone_from_system().bias
	return floori((unix_time + bias_minutes * 60.0) / 86400.0)


static func today() -> int:
	return local_day(now())


## 0 = Monday ... 6 = Sunday
static func weekday(day: int) -> int:
	return posmod(day + 3, 7)


static func format_day(day: int) -> String:
	if day < 0:
		return "Earlier"
	const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
		"Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
	var date := Time.get_date_dict_from_unix_time(day * 86400)
	return "%s %d" % [MONTHS[date.month - 1], date.day]


static func new_uid() -> String:
	return "%08x%08x" % [randi(), randi()]


## Writes to a side file first and keeps the previous save as a backup, so a crash
## halfway through saving cannot lose a child's progress.
static func save_game_state(state: GameState, path := SAVE_PATH) -> bool:
	var tmp := path.get_basename() + ".tmp.tres"
	var error := ResourceSaver.save(state, tmp)
	if error != OK:
		push_error("Could not save: %s" % error_string(error))
		return false
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(path, _backup_path(path))
	error = DirAccess.rename_absolute(tmp, path)
	if error != OK:
		push_error("Could not replace save: %s" % error_string(error))
	return error == OK


static func load_game_state(path := SAVE_PATH) -> GameState:
	var found := false
	for candidate: String in [path, _backup_path(path)]:
		if not FileAccess.file_exists(candidate):
			continue
		found = true
		var state := ResourceLoader.load(
			candidate, "", ResourceLoader.CACHE_MODE_IGNORE) as GameState
		if state:
			if state.version < GameState.CURRENT_VERSION:
				DirAccess.copy_absolute(candidate, path.get_basename() + ".v1.tres")
				SaveMigration.upgrade(state)
				save_game_state(state, path)
			return state
	if found and FileAccess.file_exists(path):
		# Unreadable: set it aside rather than writing over it.
		DirAccess.rename_absolute(path, path.get_basename() + ".broken-%d.tres" % int(now()))
	var fresh := GameState.new()
	fresh.version = GameState.CURRENT_VERSION
	return fresh


static func _backup_path(path: String) -> String:
	return path.get_basename() + ".bak.tres"
