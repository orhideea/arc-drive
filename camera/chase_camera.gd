extends Node3D
## Third-person camera that follows a target.
## The player looks around with the mouse or right stick. When following a car,
## the camera also swings back behind it after a short pause.

@export var target: Node3D
## Turn with the target, as when driving. Off for walking, where the player steers the camera.
@export var follow_target_rotation := true
@export var follow_speed := 10.0
@export var turn_speed := 3.0
@export var look_speed := 2.5
@export var recenter_delay := 1.5
@export var min_pitch := -1.0
@export var max_pitch := 0.2

var look_yaw := 0.0
var look_pitch := -0.2
var follow_yaw := 0.0
var time_since_look := 0.0

@onready var spring_arm: SpringArm3D = $SpringArm3D


func _ready() -> void:
	top_level = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if target:
		global_position = target.global_position
		follow_yaw = yaw_behind(target)
		if not follow_target_rotation:
			look_yaw = target.global_rotation.y


func _unhandled_input(event: InputEvent) -> void:
	# Clicking the game window takes the mouse back after a menu or after alt-tabbing.
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sensitivity: float = Game.settings.mouse_sensitivity * 0.001
		var invert := -1.0 if Game.settings.invert_mouse_y else 1.0
		look_yaw -= event.relative.x * sensitivity
		look_pitch -= event.relative.y * sensitivity * invert
		time_since_look = 0.0


func _physics_process(delta: float) -> void:
	if not target:
		return

	var stick := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if stick != Vector2.ZERO:
		look_yaw -= stick.x * look_speed * delta
		look_pitch -= stick.y * look_speed * delta
		time_since_look = 0.0
	else:
		time_since_look += delta
	look_pitch = clamp(look_pitch, min_pitch, max_pitch)

	global_position = global_position.lerp(target.global_position, follow_speed * delta)
	spring_arm.rotation.x = look_pitch

	if follow_target_rotation:
		if time_since_look > recenter_delay:
			look_yaw = lerp_angle(look_yaw, 0.0, turn_speed * delta)
		follow_yaw = lerp_angle(follow_yaw, yaw_behind(target), turn_speed * delta)
		rotation.y = follow_yaw + look_yaw
	else:
		rotation.y = look_yaw


## The spring arm points along +Z, so to sit behind the target
## the rig must face the opposite way to the target's forward (+Z).
func yaw_behind(node: Node3D) -> float:
	var forward := node.global_basis.z
	return atan2(-forward.x, -forward.z)
