extends HBoxContainer

@export var data: SubtaskData

@onready var icon_button: TextureButton = $TextureButton
@onready var name_editor: TextEdit = $TextEdit
@onready var delete_buton: Button = $DeleteButton
var default_icon: Texture2D = preload("res://icon.svg")

func _ready():
	if not data:
		data = SubtaskData.new()
		data.icon = default_icon
	
	name_editor.text = data.task_name
	icon_button.texture_normal = data.icon

func _on_delete_button_pressed() -> void:
	queue_free()


func _on_text_edit_text_changed() -> void:
	data.task_name = name_editor.text
