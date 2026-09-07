extends Resource
class_name AvatarOptions


@export var options: Array[Avatar] = []


func get_avatar_name(idx: int) -> String:
	return options[idx].name


func get_icon(idx: int) -> Texture2D:
	return options[idx].icon


func get_anumation(idx: int) -> SpriteFrames:
	return options[idx].animation
