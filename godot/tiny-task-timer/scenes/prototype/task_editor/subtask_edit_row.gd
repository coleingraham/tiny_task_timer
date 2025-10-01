extends HBoxContainer

@export var data: SubtaskData

@onready var name_editor: TextEdit = $TextEdit
@onready var delete_buton: Button = $DeleteButton

func _ready():
	if not data:
		data = SubtaskData.new()
	name_editor.text = data.task_name

func _on_delete_button_pressed() -> void:
	queue_free()


func _on_text_edit_text_changed() -> void:
	data.task_name = name_editor.text
