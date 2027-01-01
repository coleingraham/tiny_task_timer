extends Resource
class_name GameState

const CURRENT_VERSION := 2

## Saves made before versions existed load as 1.
@export var version: int = 1
@export var user_profiles: Dictionary[String, User] = {}
@export var sound_on: bool = true
