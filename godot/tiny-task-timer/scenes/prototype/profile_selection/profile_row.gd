extends HBoxContainer


@export var user_data: User

signal load_profile
signal delete_profile

@onready var load_button: Button = $LoadButton


func _ready() -> void:
	load_button.text = user_data.user_name


func _on_load_button_pressed() -> void:
	emit_signal("load_profile", user_data)


func _on_delete_button_pressed() -> void:
	emit_signal("delete_profile", user_data)
