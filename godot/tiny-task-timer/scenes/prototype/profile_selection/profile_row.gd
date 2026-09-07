extends HBoxContainer

@export var user_data: User

signal load_profile
signal delete_profile

@onready var load_button: Button = $LoadButton
@onready var texture_rect: TextureRect = $TextureRect
@onready var avatars = preload("res://resources/avatars.tres")


func _ready() -> void:
	load_button.text = user_data.user_name
	texture_rect.texture = avatars.get_icon(user_data.avatar_id)


func _on_load_button_pressed() -> void:
	emit_signal("load_profile", user_data)


func _on_delete_button_pressed() -> void:
	emit_signal("delete_profile", user_data)
