extends Node
## Drives its parent car around the race line.

@export var race_line: Path3D
## Multiplies the car's engine power. Above 1 is faster than the player's default car.
@export var skill := 1.0
## How far to the side of the centre line this driver likes to drive, in metres.
@export var lane_offset := 0.0
@export var look_ahead := 10.0

var stuck_time := 0.0
## Set once the rival has done its laps. It pulls over and stops instead of racing on.
var finished := false
## How much further a finished rival drives before it stops.
var parking_distance := 0.0
## Where a finished rival parks: this far to the side of the centre line, in metres.
const PARKING_LANE := 8.5
## In races where ramming is allowed, the car this driver tries to hit from the side.
var ram_target: Car

@onready var car: Car = get_parent()


func _ready() -> void:
	car.player_controlled = false
	car.engine_power *= skill


func _physics_process(delta: float) -> void:
	if not race_line:
		return
	if finished:
		pull_over(delta)
		return

	var offset := race_line.curve.get_closest_offset(race_line.to_local(car.global_position))
	var steer_angle := angle_to_track(offset + look_ahead + car.get_speed() * 0.4)
	car.steer_input = clampf(steer_angle * 2.5, -1.0, 1.0)
	# Alongside the target, swerve into its side.
	if ram_target and car.can_drive:
		var to_target := car.to_local(ram_target.global_position)
		if absf(to_target.z) < 4.0 and absf(to_target.x) < 6.0:
			car.steer_input = clampf(signf(to_target.x) * 0.8, -1.0, 1.0)

	# Look further ahead to brake before corners: the sharper the bend, the slower to go.
	var corner_angle := absf(angle_to_track(offset + 25.0 + car.get_speed() * 1.2))
	var safe_speed := lerpf(60.0, 18.0, clampf(corner_angle / 0.9, 0.0, 1.0))
	# A car with more grip can take the same bend faster: speed² grows with cornering force.
	if corner_angle > 0.1:
		safe_speed *= sqrt(car.cornering)
	car.throttle = -1.0 if car.get_speed() > safe_speed + 3.0 else 1.0
	car.wants_boost = corner_angle < 0.1
	car.handbrake = false

	# Rivals fire their pickups after a short random wait.
	if not car.held_items.is_empty() and randf() < delta * 0.4:
		car.use_item()

	if car.can_drive and (car.get_speed() < 2.0 or car.global_basis.y.y < 0.5):
		stuck_time += delta
	else:
		stuck_time = 0.0
	if stuck_time > 3.0:
		car.reset()
		stuck_time = 0.0


## Called when the rival crosses the line after its last lap, with how far on to park.
func finish(distance: float) -> void:
	finished = true
	parking_distance = distance
	lane_offset = PARKING_LANE if lane_offset >= 0.0 else -PARKING_LANE
	ram_target = null
	car.wants_boost = false
	car.handbrake = false
	car.nitro_time = 0.0
	car.held_items.clear()


## Drives gently to the side of the road, clear of the racing line, and stops there.
func pull_over(delta: float) -> void:
	parking_distance -= car.get_speed() * delta
	var offset := race_line.curve.get_closest_offset(race_line.to_local(car.global_position))
	var steer_angle := angle_to_track(offset + look_ahead)
	car.steer_input = clampf(steer_angle * 2.5, -1.0, 1.0)
	var target_speed := 12.0 if parking_distance > 0.0 else 0.0
	if car.get_speed() > target_speed + 1.6:
		car.throttle = -1.0
	else:
		car.throttle = 0.6 if car.get_speed() < target_speed else 0.0
	car.handbrake = target_speed == 0.0 and car.get_speed() < 2.0


## The angle from the car's nose to a point on the race line, `distance` metres along it.
## The car faces +Z and +X is its left, so a positive angle means the point is to the left.
func angle_to_track(distance: float) -> float:
	var curve := race_line.curve
	var point := curve.sample_baked_with_rotation(fposmod(distance, curve.get_baked_length()))
	var target := race_line.to_global(point.origin + point.basis.x * lane_offset)
	var to_target := car.to_local(target)
	return atan2(to_target.x, to_target.z)
