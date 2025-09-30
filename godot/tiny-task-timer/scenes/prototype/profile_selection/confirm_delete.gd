extends CenterContainer

var user_name: String

signal confirm_delete

@onready var label = $CenterContainer/VBoxContainer/Label


func _ready() -> void:
	label.text = "Delete %s?" % [user_name]


func _on_confirm_button_pressed() -> void:
	emit_signal("confirm_delete", user_name)
	queue_free()


func _on_cancel_button_pressed() -> void:
	queue_free()
