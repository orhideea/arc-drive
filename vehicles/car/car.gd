class_name Car
extends VehicleBody3D
## A car driven by the player or by a rival driver.
## Rival drivers set throttle, steer_input, handbrake and wants_boost every frame.

## Sent when the car fires a pickup, so the race can apply effects that reach other cars.
signal item_used(car: Car, item: String)
## Sent when the car drives through a pickup box, and when it hits a boost pad.
signal item_picked(car: Car, item: String)
signal boosted(car: Car)

const ITEMS := ["NITRO", "SHIELD", "EMP"]

@export var player_controlled := true
@export var neon_color := Color(0, 0.9, 1)
@export var engine_power := 4500.0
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
## How fast the wheels straighten when the steering key is let go. Faster than turning in,
## so the car settles instead of drifting on after a turn.
@export var steer_return_speed := 5.0
## Brake force when S is held while still rolling forward. S only reverses once nearly stopped.
@export var brake_power := 30.0
## Pushes the car into the road harder the faster it goes, for grip in fast corners.
@export var downforce := 1.2
## Air resistance. Together with engine power it sets the top speed.
@export var drag := 1.0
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
## Where along the race line the car was last on the road, or -1 if it hasn't been yet.
var road_offset := -1.0
## The road's rails start this far from the centre line.
const ROAD_HALF_WIDTH := 10.0
## How well the car's parts resist Overclock, from 0 to 1.
var shielding := 0.0
## The pickups the car is carrying ("NITRO", "SHIELD" or "EMP"), used in the order collected.
var held_items: Array[String] = []
var nitro_time := 0.0
## While above zero, Overclock's hacks and EMPs can't touch the car.
var shield_time := 0.0
## While above zero, the engine is knocked out by an EMP.
var stun_time := 0.0
## The garage design the car was last built with.
var current_design := {}
## From the garage design. Thicker armour shortens EMP hits.
var armour := 0.0
## Set by the race when the car is tucked in behind another one.
var in_slipstream := false
## Added to the player's steering while Overclock has hold of the car, from -1 to 1.
var hack_pull := 0.0
## The engine's hum, started by the race. Its pitch rises with speed.
var engine_sound: AudioStreamPlayer3D

@onready var rear_left: VehicleWheel3D = $RearLeft
@onready var rear_right: VehicleWheel3D = $RearRight
@onready var normal_grip := rear_left.wheel_friction_slip


func _ready() -> void:
	var details := preload("res://vehicles/car/car_details.gd").new()
	details.name = "Details"
	add_child(details)
	place_details(Game.DEFAULT_DESIGN)
	set_neon_color(neon_color)


## Fits the lamps, neon strips and trim to the body's current shape.
func place_details(design: Dictionary) -> void:
	$Details.build($Body, design)
	# The headlight beams follow the lamps.
	var lamp: Vector3 = $Details.lamp_position
	for side: float in [1.0, -1.0]:
		var beam: SpotLight3D = $HeadlightLeft if side > 0.0 else $HeadlightRight
		beam.position = Vector3(side * lamp.x, lamp.y + 0.05, lamp.z + 0.05)
		beam.light_color = $Details.LIGHT_COLOURS[design.light_colour]
	var nose: Array = $Body.shape[0]
	var tail: Array = $Body.shape[-1]
	# The side strips run along the widest part of the body they cover.
	var width: float = maxf($Body.section_at(1.1)[1], $Body.section_at(-1.1)[1]) + 0.015
	$Neon/LeftStrip.position = Vector3(width, $Body.section_at(0.0)[2] + 0.08, -0.1)
	$Neon/RightStrip.position = Vector3(-width, $Neon/LeftStrip.position.y, -0.1)
	$Neon/FrontStrip.position = Vector3(0, nose[2] + 0.04, nose[0] + 0.015)
	$Neon/RearStrip.position = Vector3(0, tail[2] + 0.07, tail[0] - 0.015)
	$Splitter.position = Vector3(0, nose[2] - 0.03, nose[0] - 0.08)


func _physics_process(delta: float) -> void:
	if player_controlled:
		read_player_input()
		if can_drive and Input.is_action_just_pressed("reset_car"):
			reset()
		if Input.is_action_just_pressed("use_item"):
			use_item()

	if race_line and is_on_road():
		road_offset = race_line.curve.get_closest_offset(race_line.to_local(global_position))

	nitro_time = maxf(nitro_time - delta, 0.0)
	shield_time = maxf(shield_time - delta, 0.0)
	stun_time = maxf(stun_time - delta, 0.0)
	if stun_time > 0.0:
		throttle = 0.0
		wants_boost = false

	if not can_drive:
		throttle = 0.0
		handbrake = true
		wants_boost = false

	var was_boosting := is_boosting
	is_boosting = wants_boost and throttle > 0.0 and boost > 0.0
	if is_boosting and not was_boosting and player_controlled:
		Sound.play("boost", -8.0)
	if is_boosting:
		boost = maxf(boost - boost_drain * delta, 0.0)
	else:
		var refill := boost_refill * (2.5 if in_slipstream else 1.0)
		boost = minf(boost + refill * delta, 1.0)

	# S brakes while the car is rolling forward and only reverses once it has almost stopped.
	var forward_speed := global_basis.z.dot(linear_velocity)
	var braking := throttle < 0.0 and forward_speed > 1.5
	engine_force = 0.0 if braking else throttle * engine_power
	for wheel in [$FrontLeft, $FrontRight]:
		wheel.brake = brake_power if braking else 0.0
	apply_central_force(-global_basis.y * downforce * forward_speed * forward_speed)
	apply_central_force(-linear_velocity * linear_velocity.length() * drag)
	if is_boosting:
		engine_force += boost_power
	if nitro_time > 0.0:
		engine_force += boost_power * 1.5
	if in_slipstream and throttle > 0.0:
		engine_force *= 1.2

	var speed_ratio := clampf(get_speed() / high_speed, 0.0, 1.0)
	var steer_limit := lerpf(max_steer_angle, high_speed_steer_angle, speed_ratio)
	var steer_rate := steer_return_speed if absf(steer_input) < absf(steering / maxf(steer_limit, 0.01)) else steer_speed
	steering = move_toward(steering, steer_input * steer_limit, steer_rate * delta)

	rear_left.brake = handbrake_power if handbrake else (brake_power if braking else 0.0)
	rear_right.brake = handbrake_power if handbrake else (brake_power if braking else 0.0)
	rear_left.wheel_friction_slip = drift_grip if handbrake else normal_grip
	rear_right.wheel_friction_slip = drift_grip if handbrake else normal_grip

	if engine_sound:
		var revs := clampf(get_speed() / (high_speed * 2.0), 0.0, 1.0)
		engine_sound.pitch_scale = 0.7 + revs * 1.6 + (0.15 if is_boosting else 0.0)


func start_engine_sound() -> void:
	var stream: AudioStreamWAV = preload("res://audio/sfx/engine.wav")
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	engine_sound = AudioStreamPlayer3D.new()
	engine_sound.stream = stream
	engine_sound.bus = "Effects"
	engine_sound.volume_db = -4.0 if player_controlled else -10.0
	engine_sound.unit_size = 12.0
	add_child(engine_sound)
	engine_sound.play()


func read_player_input() -> void:
	throttle = Input.get_axis("brake", "accelerate")
	steer_input = clampf(Input.get_axis("steer_right", "steer_left") + hack_pull, -1.0, 1.0)
	handbrake = Input.is_action_pressed("handbrake")
	wants_boost = Input.is_action_pressed("boost")


## Speed in metres per second.
func get_speed() -> float:
	return linear_velocity.length()


## True while the car is upright with at least two wheels down on the road,
## not up on the rails or beyond them.
func is_on_road() -> bool:
	var wheels_down := 0
	for wheel: VehicleWheel3D in [$FrontLeft, $FrontRight, $RearLeft, $RearRight]:
		if wheel.is_in_contact():
			wheels_down += 1
	var spot := race_line.to_local(global_position)
	var road := race_line.curve.get_closest_point(spot)
	var from_centre := Vector2(spot.x - road.x, spot.z - road.z).length()
	return global_basis.y.y > 0.3 and wheels_down >= 2 and from_centre < ROAD_HALF_WIDTH and absf(spot.y - road.y) < 0.6


## Puts the car back on its wheels. On a race track it goes back to
## where it was last on the road, facing the way the race goes, rolling slowly,
## and other cars pass through it for two seconds so it isn't hit while recovering.
func reset() -> void:
	var spot := global_position
	var forward := global_basis.z
	if race_line:
		var curve := race_line.curve
		var offset := road_offset if road_offset >= 0.0 else curve.get_closest_offset(race_line.to_local(spot))
		var point := curve.sample_baked_with_rotation(offset)
		spot = race_line.to_global(point.origin)
		forward = race_line.global_basis * -point.basis.z
	forward.y = 0.0
	if forward.is_zero_approx():
		forward = Vector3.FORWARD
	global_transform = Transform3D(Basis.looking_at(-forward), spot + Vector3.UP * 1.0)
	linear_velocity = forward.normalized() * 6.0 if race_line else Vector3.ZERO
	angular_velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 1
	await get_tree().create_timer(2.0).timeout
	collision_layer = 2
	collision_mask = 3


## Fires the oldest held pickup.
func use_item() -> void:
	if held_items.is_empty():
		return
	var item: String = held_items.pop_front()
	match item:
		"NITRO":
			nitro_time = 2.5
		"SHIELD":
			shield_time = 8.0
	item_used.emit(self, item)


## A kick forward from a boost pad on the road.
func speed_burst() -> void:
	apply_central_impulse(global_basis.z * mass * 6.0)
	boost = minf(boost + 0.25, 1.0)
	nitro_time = maxf(nitro_time, 0.6)
	boosted.emit(self)


## Shapes, paints and weighs the car from a garage design (see Game.DEFAULT_DESIGN).
func apply_design(design: Dictionary) -> void:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = design.paint
	match design.finish:
		"gloss":
			paint.roughness = 0.15
			paint.clearcoat_enabled = true
		"matte":
			paint.roughness = 0.8
		"metallic":
			paint.metallic = 0.8
			paint.roughness = 0.3
	if design.material == "carbon":
		# Bare carbon weave shows through as a darker, glossier coat.
		paint.albedo_color = design.paint.darkened(0.45)
		paint.clearcoat_enabled = true
	$Body.paint = paint
	$Body.build(design)
	place_details(design)

	# The wing rises with the spoiler setting and disappears at zero.
	var wing_height := lerpf(0.0, 0.25, design.spoiler)
	for part in [$Wing, $LeftStrut, $RightStrut]:
		part.visible = design.spoiler > 0.05
	$Wing.position.y = 1.0 + wing_height
	$LeftStrut.scale.y = 1.0 + wing_height * 4.0
	$RightStrut.scale.y = 1.0 + wing_height * 4.0

	# Take off the last design's weight and grip before adding this one's.
	if not current_design.is_empty():
		mass -= design_mass_change(current_design)
		for wheel in [$FrontLeft, $FrontRight, $RearLeft, $RearRight]:
			wheel.wheel_friction_slip -= design_grip(current_design)
	current_design = design.duplicate()
	mass += design_mass_change(design)
	for wheel in [$FrontLeft, $FrontRight, $RearLeft, $RearRight]:
		wheel.wheel_friction_slip += design_grip(design)
	normal_grip = rear_left.wheel_friction_slip
	armour = design.armour + (0.3 if design.material == "titanium" else 0.0)
	set_neon_color(design.neon)


## How much heavier or lighter the design makes the car, in kilograms.
static func design_mass_change(design: Dictionary) -> float:
	var material_change: float = {"steel": 0.0, "carbon": -180.0, "titanium": -90.0}[design.material]
	return material_change + design.armour * 350.0


## Extra grip from the design: a wider body and a bigger spoiler hold the road better.
static func design_grip(design: Dictionary) -> float:
	return (design.width - 0.5) * 0.6 + design.spoiler * 0.8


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
