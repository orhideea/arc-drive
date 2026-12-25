extends Node3D
## Turns a racing car into a hover bike for the Sky Lanes: the car's bodywork and wheels are
## hidden, and in their place floats a narrow bike with a rider, which leans into corners.
## [Space] hops sideways to the next rail instead of pulling the handbrake.

const PROPS := preload("res://cutscene/cutscene_props.gd")
const RIDERS := {"Jax": "jax", "Dex": "dex", "Nova": "nova", "Sable": "moth"}
const CAR_PARTS := ["Body", "Wing", "LeftStrut", "RightStrut", "Splitter", "Neon", "Details",
		"FrontLeft/Mesh", "FrontRight/Mesh", "RearLeft/Mesh", "RearRight/Mesh"]
## How far the bike leans at full steer, in radians.
const LEAN := 0.55
const HOP_UP := 4.5
const HOP_SIDE := 5.5
const HOP_WAIT := 1.0

## Sent when the player hops, for Dex's lesson on the practice rail.
signal hopped

var hop_wait := 0.0

@onready var car: Car = get_parent()


func _ready() -> void:
	name = "BikeLook"
	car.is_bike = true
	for path: String in CAR_PARTS:
		if car.has_node(path):
			car.get_node(path).hide()
	var paint: Color = car.neon_color.darkened(0.45)
	var neon: Color = car.neon_color
	# The fuselage, nose, seat and tail.
	PROPS.add_box(self, Vector3(0.42, 0.38, 1.9), Vector3(0, 0.72, 0), paint)
	PROPS.add_box(self, Vector3(0.3, 0.26, 0.7), Vector3(0, 0.82, 1.2), paint.lightened(0.15))
	PROPS.add_box(self, Vector3(0.34, 0.12, 0.8), Vector3(0, 0.95, -0.35), Color(0.05, 0.05, 0.06))
	PROPS.add_box(self, Vector3(0.14, 0.4, 0.5), Vector3(0, 1.0, -1.15), paint)
	PROPS.add_box(self, Vector3(0.44, 0.06, 1.95), Vector3(0, 0.6, 0), neon, 3.0)
	# The handlebar.
	PROPS.add_box(self, Vector3(0.08, 0.5, 0.08), Vector3(0, 1.0, 0.75), Color(0.3, 0.32, 0.36))
	PROPS.add_box(self, Vector3(0.95, 0.07, 0.07), Vector3(0, 1.28, 0.72), Color(0.3, 0.32, 0.36))
	# Magnet pods front and back, glowing underneath.
	for z: float in [1.3, -1.1]:
		PROPS.add_box(self, Vector3(0.8, 0.14, 0.5), Vector3(0, 0.46, z), Color(0.12, 0.13, 0.16))
		PROPS.add_box(self, Vector3(0.6, 0.03, 0.34), Vector3(0, 0.37, z), neon, 4.0)
	var rider: Person = load("res://characters/%s.tscn" % RIDERS.get(str(car.name), "moth")).instantiate()
	rider.bring_chair = false
	rider.idle_animation = "Driving"
	rider.position = Vector3(0, 0.45, -0.25)
	# People face -Z, and cars drive towards +Z.
	rider.rotation.y = PI
	add_child(rider)


func _physics_process(delta: float) -> void:
	hop_wait -= delta
	rotation.z = lerpf(rotation.z, -car.steer_input * LEAN * clampf(car.get_speed() / 15.0, 0.0, 1.0), 6.0 * delta)
	position.y = sin(Time.get_ticks_msec() / 250.0) * 0.04
	if car.player_controlled and car.can_drive and Input.is_action_just_pressed("handbrake"):
		hop()


## Up and over, the way the bike is being steered, or straight up with no steering.
func hop() -> void:
	if hop_wait > 0.0:
		return
	hop_wait = HOP_WAIT
	var side := car.global_basis.x * signf(car.steer_input) * HOP_SIDE
	car.apply_central_impulse((Vector3.UP * HOP_UP + side) * car.mass)
	Sound.play("boost", -10.0, 1.6)
	hopped.emit()
