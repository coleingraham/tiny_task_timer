extends Node2D

signal clicked(spot_id: String)

@export var spot_id: String = ""

var active := false:
	set(value):
		active = value
		queue_redraw()
var _hovered := false

@onready var area: Area2D = $Area2D


func _process(_delta: float) -> void:
	if active:
		queue_redraw()


func _draw() -> void:
	if not active:
		return
	# A soft pulse, so touch players can see what is tappable without hovering.
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 400.0)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(1.0, 0.9, 0.4, 0.45 if _hovered else 0.08 + 0.14 * pulse)
	box.border_color = Color(1.0, 0.95, 0.7, 0.5 + 0.4 * pulse)
	box.set_border_width_all(1)
	box.set_corner_radius_all(3)
	draw_style_box(box, Rect2(-1, -1, 18, 18))


func _on_area_2d_mouse_entered() -> void:
	_hovered = true


func _on_area_2d_mouse_exited() -> void:
	_hovered = false


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if active and event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit(spot_id)
