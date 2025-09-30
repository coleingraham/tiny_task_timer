extends CharacterBody2D

@onready var navigation_agent = $NavigationAgent2D
@onready var sprite = $AnimatedSprite2D

const movement_speed = 50.0
var target


func move_to(pos: Vector2):
	target = pos


func snap_to_angle(input_vector: Vector2, snap_angle_degrees: float = 90) -> Vector2:
	var angle_rad = input_vector.angle()
	var snap_angle_rad = deg_to_rad(snap_angle_degrees)

	# Round the input angle to the nearest multiple of the snap_angle_rad
	var rounded_angle_rad = round(angle_rad / snap_angle_rad) * snap_angle_rad

	# Create a new vector from the rounded angle
	return Vector2(cos(rounded_angle_rad), sin(rounded_angle_rad))


func handle_movement():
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
			sprite.animation = 'down'
			return

		if navigation_agent.avoidance_enabled:
			navigation_agent.set_velocity_forced(new_velocity)
		else:
			_on_navigation_agent_2d_velocity_computed(new_velocity)
		
		move_and_slide()


func _physics_process(_delta: float) -> void:
	handle_movement()


func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
