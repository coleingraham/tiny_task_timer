extends CharacterBody2D

@onready var navigation_agent = $NavigationAgent2D
@onready var sprite = $AnimatedSprite2D
@onready var avatars = preload("res://resources/avatars.tres")

const movement_speed = 50.0
var target
var avatar_id: int = 0
var _bubble := Node2D.new()
var _bubble_icon: Texture2D


func set_avatar(idx: int) -> void:
	avatar_id = idx
	sprite.sprite_frames = avatars.get_anumation(avatar_id)
	_stand_still()


func _ready() -> void:
	set_avatar(avatar_id)
	_bubble.z_index = 5
	_bubble.visible = false
	_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_bubble.position = Vector2(0, -19)
	_bubble.draw.connect(_draw_bubble)
	add_child(_bubble)


func _stand_still() -> void:
	sprite.animation = "down"
	sprite.stop()


func set_bubble(icon_id: String) -> void:
	_bubble.visible = icon_id != ""
	if icon_id:
		_bubble_icon = UI.icon(icon_id)
		_bubble.queue_redraw()


func _draw_bubble() -> void:
	_bubble.draw_colored_polygon(
		PackedVector2Array([Vector2(-2, 7), Vector2(2, 7), Vector2(0, 11)]), UI.SURFACE)
	_bubble.draw_circle(Vector2.ZERO, 8, UI.SURFACE, true, -1, true)
	_bubble.draw_texture_rect(_bubble_icon, Rect2(-5, -5, 10, 10), false, UI.ACCENT)


func celebrate() -> void:
	target = null
	_stand_still()
	var tween := create_tween()
	for i in 5:
		tween.tween_property(sprite, "position:y", -7.0, 0.16).set_ease(Tween.EASE_OUT)
		tween.tween_property(sprite, "position:y", 0.0, 0.16).set_ease(Tween.EASE_IN)


func move_to(pos: Vector2) -> void:
	target = pos


func snap_to_angle(input_vector: Vector2, snap_angle_degrees: float = 90) -> Vector2:
	var angle_rad = input_vector.angle()
	var snap_angle_rad = deg_to_rad(snap_angle_degrees)

	# Round the input angle to the nearest multiple of the snap_angle_rad
	var rounded_angle_rad = round(angle_rad / snap_angle_rad) * snap_angle_rad

	# Create a new vector from the rounded angle
	return Vector2(cos(rounded_angle_rad), sin(rounded_angle_rad))


func handle_movement() -> void:
	if target:
		navigation_agent.target_position = target
		
		var current_position = global_position
		var next_position = navigation_agent.get_next_path_position()
		var new_velocity = current_position.direction_to(next_position) * movement_speed
		
		var direction = snap_to_angle(new_velocity)
		
		if direction.is_equal_approx(Vector2.UP):
			sprite.animation = 'up'
		elif direction.is_equal_approx(Vector2.LEFT):
			sprite.animation = 'left'
		elif direction.is_equal_approx(Vector2.DOWN):
			sprite.animation = 'down'
		elif direction.is_equal_approx(Vector2.RIGHT):
			sprite.animation = 'right'

		if navigation_agent.is_navigation_finished():
			target = null
			_stand_still()
			return

		sprite.play()

		if navigation_agent.avoidance_enabled:
			navigation_agent.set_velocity_forced(new_velocity)
		else:
			_on_navigation_agent_2d_velocity_computed(new_velocity)
		
		move_and_slide()


func _physics_process(_delta: float) -> void:
	handle_movement()


func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
