extends CenterContainer

@onready var name_editor: TextEdit = $CenterContainer/VBoxContainer/TextEdit
@onready var sprite_choice: OptionButton = $CenterContainer/VBoxContainer/SpriteOptionButton
@onready var create_button: Button = $CenterContainer/VBoxContainer/HBoxContainer/CreateButton

signal create_profile

@onready var avatars = preload("res://resources/avatars.tres")


func _ready() -> void:
	for avatar in avatars.options:
		sprite_choice.add_icon_item(avatar.icon, avatar.name)


func _physics_process(_delta: float) -> void:
	create_button.disabled = name_editor.text.length() == 0


func _on_create_button_pressed() -> void:
	emit_signal("create_profile", name_editor.text, sprite_choice.selected)
	queue_free()


func _on_cancel_button_pressed() -> void:
	queue_free()
