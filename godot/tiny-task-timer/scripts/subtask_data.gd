extends Resource
class_name SubtaskData
## One "part" (split) of a quest. Times live in [SessionRecord], keyed by [member uid].

@export var uid: String = ""
@export var task_name: String
## Slot in UI.SERIES. Stays with the part so its colour never changes between charts.
@export var color_idx: int = 0
## Which spot in the house the avatar walks to while doing this part.
@export var spot: String = ""

## Legacy (save version 1) fields. SaveMigration moves these into SessionRecords.
@export var history: Array[int] = []
@export var longest_time: int = 0
