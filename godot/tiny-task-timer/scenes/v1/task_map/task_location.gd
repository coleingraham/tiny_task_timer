extends Node2D

signal task_location_clicked

@onready var area = $Area2D
@onready var sprite = $Area2D/Sprite2D


func _ready() -> void:
	sprite.modulate.r = 255
	sprite.modulate.g = 255


func _on_area_2d_mouse_entered() -> void:
	sprite.modulate.r = 0
	sprite.modulate.g = 0


func _on_area_2d_mouse_exited() -> void:
	sprite.modulate.r = 255
	sprite.modulate.g = 255


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			emit_signal("task_location_clicked", area.global_position)
