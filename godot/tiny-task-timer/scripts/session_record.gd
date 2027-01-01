extends Resource
class_name SessionRecord
## One finished (or stopped early) run of a quest.

@export var started_at: int = 0
@export var ended_at: int = 0
## Days since 1970-01-01 in the player's local time. -1 when unknown (old saves).
@export var local_day: int = -1
## Focus seconds per part uid. Breaks are kept apart in [member break_seconds].
@export var splits: Dictionary = {}
## Part names as they were at the time, so renamed or removed parts stay readable.
@export var names: Dictionary = {}
## Uids of the parts that were ticked off.
@export var done: Array = []
@export var break_seconds: int = 0
## What happened in order: [{"uid": String, "secs": int}], breaks included.
@export var laps: Array = []
@export var was_best: bool = false
@export var golds: int = 0
@export var xp: int = 0


func focus_seconds() -> int:
	var total := 0
	for secs: int in splits.values():
		total += secs
	return total


func is_complete() -> bool:
	return not splits.is_empty() and done.size() == splits.size()
