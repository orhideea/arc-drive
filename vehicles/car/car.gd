class_name Car
extends VehicleBody3D
## A car driven by the player or by a rival driver.
## Rival drivers set throttle, steer_input, handbrake and wants_boost every frame.

@export var player_controlled := true
@export var neon_color := Color(0, 0.9, 1)
@export var engine_power := 2500.0
@export var boost_power := 2500.0
## How fast boost drains while held, and refills while not, per second.
@export var boost_drain := 0.4
@export var boost_refill := 0.1
@export var max_steer_angle := 0.45
## Steering angle at high speed, kept small so the car does not roll over.
@export var high_speed_steer_angle := 0.12
## Speed in m/s where steering reaches high_speed_steer_angle.
@export var high_speed := 30.0
@export var steer_speed := 2.5
@export var handbrake_power := 40.0
## Rear wheel grip while the handbrake is held. Lower values slide more.
@export var drift_grip := 2.0

var throttle := 0.0
var steer_input := 0.0
var handbrake := false
var wants_boost := false
var boost := 1.0
var is_boosting := false
## Set to false to hold the car in place, for example before a race starts.
var can_drive := true
## The track's centre line. When set, resetting puts the car back on the track.
var race_line: Path3D
## How well the car's parts resist Overclock, from 0 to 1.
var shielding := 0.0

@onready var rear_left: VehicleWheel3D = $RearLeft
@onready var rear_right: VehicleWheel3D = $RearRight
@onready var normal_grip := rear_left.wheel_friction_slip


func _ready() -> void:
	set_neon_color(neon_color)


func _physics_process(delta: float) -> void:
	if player_controlled:
		read_player_input()
		if Input.is_action_just_pressed("reset_car"):
			reset()

	if not can_drive:
		throttle = 0.0
		handbrake = true
		wants_boost = false

	is_boosting = wants_boost and throttle > 0.0 and boost > 0.0
	if is_boosting:
		boost = maxf(boost - boost_drain * delta, 0.0)
	else:
		boost = minf(boost + boost_refill * delta, 1.0)

	engine_force = throttle * engine_power
	if is_boosting:
		engine_force += boost_power

	var speed_ratio := clampf(get_speed() / high_speed, 0.0, 1.0)
	var steer_limit := lerpf(max_steer_angle, high_speed_steer_angle, speed_ratio)
	steering = move_toward(steering, steer_input * steer_limit, steer_speed * delta)

	rear_left.brake = handbrake_power if handbrake else 0.0
	rear_right.brake = handbrake_power if handbrake else 0.0
	rear_left.wheel_friction_slip = drift_grip if handbrake else normal_grip
	rear_right.wheel_friction_slip = drift_grip if handbrake else normal_grip


func read_player_input() -> void:
	throttle = Input.get_axis("brake", "accelerate")
	steer_input = Input.get_axis("steer_right", "steer_left")
	handbrake = Input.is_action_pressed("handbrake")
	wants_boost = Input.is_action_pressed("boost")


## Speed in metres per second.
func get_speed() -> float:
	return linear_velocity.length()


## Puts the car back on its wheels. On a race track it goes back to
## the nearest point of the track, facing the way the race goes.
func reset() -> void:
	var spot := global_position
	var forward := global_basis.z
	if race_line:
		var curve := race_line.curve
		var point := curve.sample_baked_with_rotation(curve.get_closest_offset(race_line.to_local(spot)))
		spot = race_line.to_global(point.origin)
		forward = race_line.global_basis * -point.basis.z
	forward.y = 0.0
	if forward.is_zero_approx():
		forward = Vector3.FORWARD
	global_transform = Transform3D(Basis.looking_at(-forward), spot + Vector3.UP * 1.0)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO


## Adds the stats of each part to the car.
func apply_parts(parts: Array[Part]) -> void:
	for part in parts:
		engine_power += part.engine_power
		boost_power += part.boost_power
		boost_refill += part.boost_refill
		mass += part.mass
		shielding += part.shielding
		for wheel in [$FrontLeft, $FrontRight, $RearLeft, $RearRight]:
			wheel.wheel_friction_slip += part.grip
	normal_grip = rear_left.wheel_friction_slip
	shielding = clampf(shielding, 0.0, 1.0)


func set_neon_color(color: Color) -> void:
	neon_color = color
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 4.0
	for strip in $Neon.get_children():
		strip.material_override = material
	$UnderGlow.light_color = color
