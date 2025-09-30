extends CenterContainer

@onready var name_editor: TextEdit = $CenterContainer/VBoxContainer/TextEdit

signal create_profile


func _on_create_button_pressed() -> void:
	emit_signal("create_profile", name_editor.text)
	queue_free()


func _on_cancel_button_pressed() -> void:
	queue_free()
