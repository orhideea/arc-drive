extends VehicleBody3D

@export var engine_power := 2500.0
@export var boost_power := 2500.0
@export var max_steer_angle := 0.45
## Steering angle at high speed, kept small so the car does not roll over.
@export var high_speed_steer_angle := 0.12
## Speed in m/s where steering reaches high_speed_steer_angle.
@export var high_speed := 30.0
@export var steer_speed := 2.5
@export var handbrake_power := 40.0
## Rear wheel grip while the handbrake is held. Lower values slide more.
@export var drift_grip := 2.0

@onready var rear_left: VehicleWheel3D = $RearLeft
@onready var rear_right: VehicleWheel3D = $RearRight
@onready var normal_grip := rear_left.wheel_friction_slip


func _physics_process(delta: float) -> void:
	var throttle := Input.get_axis("brake", "accelerate")
	engine_force = throttle * engine_power
	if Input.is_action_pressed("boost") and throttle > 0.0:
		engine_force += boost_power

	var steer_input := Input.get_axis("steer_right", "steer_left")
	var speed_ratio := clampf(linear_velocity.length() / high_speed, 0.0, 1.0)
	var steer_limit := lerpf(max_steer_angle, high_speed_steer_angle, speed_ratio)
	steering = move_toward(steering, steer_input * steer_limit, steer_speed * delta)

	var handbrake := Input.is_action_pressed("handbrake")
	rear_left.brake = handbrake_power if handbrake else 0.0
	rear_right.brake = handbrake_power if handbrake else 0.0
	rear_left.wheel_friction_slip = drift_grip if handbrake else normal_grip
	rear_right.wheel_friction_slip = drift_grip if handbrake else normal_grip

	if Input.is_action_just_pressed("reset_car"):
		reset()


## Puts the car back on its wheels, facing the same way.
func reset() -> void:
	var forward := global_basis.z
	forward.y = 0.0
	if forward.is_zero_approx():
		forward = Vector3.FORWARD
	global_transform = Transform3D(Basis.looking_at(-forward), global_position + Vector3.UP * 2.0)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
