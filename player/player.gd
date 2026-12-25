class_name Player
extends CharacterBody3D
## Jax on foot: walking, jumping, dodging and using things nearby.
## Movement is relative to the camera. The model turns to face where Jax is going.

@export var run_speed := 6.5
@export var acceleration := 14.0
@export var jump_velocity := 6.5
@export var gravity := 18.0
@export var dodge_speed := 16.0
@export var dodge_duration := 0.25
@export var dodge_cooldown := 0.5
## The tallest step, kerb or stair Jax walks straight up without jumping.
@export var max_step_height := 0.4

## Set to false to freeze Jax, for example while a menu is open.
var can_move := true
var dodge_time_left := 0.0
var dodge_cooldown_left := 0.0
var dodge_direction := Vector3.ZERO
var nearest_interactable: Interactable
var start_position := Vector3.ZERO
## Where the model stands inside the body, to go back to after sitting.
var model_home := Vector3.ZERO

@onready var model: Person = $Model
@onready var reach: Area3D = $Reach


func _ready() -> void:
	add_to_group("player")
	start_position = global_position
	model_home = model.position


func _physics_process(delta: float) -> void:
	var busy := not can_move or Messages.is_busy()
	var direction := Vector3.ZERO if busy else get_move_direction()

	dodge_cooldown_left -= delta
	if dodge_time_left > 0.0:
		dodge_time_left -= delta
		velocity.x = dodge_direction.x * dodge_speed
		velocity.z = dodge_direction.z * dodge_speed
	else:
		var target_velocity := direction * run_speed
		velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * run_speed * delta)
		velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * run_speed * delta)

	if is_on_floor():
		if not busy and Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
			model.play_action("Jump_Start", 0.05, 1.5)
	else:
		velocity.y -= gravity * delta

	if not busy and Input.is_action_just_pressed("dodge") and dodge_cooldown_left <= 0.0:
		start_dodge(direction)

	var stepped := step_up(delta)
	move_and_slide()
	if stepped:
		# Put Jax back down on top of the step.
		move_and_collide(Vector3.DOWN * max_step_height)
	# If Jax ever slips through the world, put them back where they started.
	if global_position.y < -10.0:
		global_position = start_position
		velocity = Vector3.ZERO

	# A side or back dodge keeps the way Jax was facing.
	if direction != Vector3.ZERO and not is_dodging():
		face_towards(direction, delta)
	var flat_speed := Vector2(velocity.x, velocity.z).length()
	model.animate(flat_speed, is_on_floor(), delta)

	update_interaction(busy)


## Lifts Jax onto a step or stair in the way, if it is low enough and there is room on top.
## Returns true if Jax was lifted.
func step_up(delta: float) -> bool:
	var motion := Vector3(velocity.x, 0.0, velocity.z) * delta
	if not is_on_floor() or motion.length() < 0.001:
		return false
	if not test_move(global_transform, motion):
		return false
	var lift := Vector3.UP * max_step_height
	if test_move(global_transform, lift):
		return false
	if test_move(global_transform.translated(lift), motion):
		return false
	global_position += lift
	return true


func get_move_direction() -> Vector3:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var camera := get_viewport().get_camera_3d()
	if input == Vector2.ZERO or not camera:
		return Vector3.ZERO
	var forward := -camera.global_basis.z
	forward.y = 0.0
	var right := camera.global_basis.x
	right.y = 0.0
	var direction := right.normalized() * input.x - forward.normalized() * input.y
	return direction.limit_length(1.0)


func face_towards(direction: Vector3, delta: float) -> void:
	# The model faces -Z, so this world yaw points it along `direction`.
	# Global rotation is used because the player itself may be placed turned around.
	var yaw := atan2(-direction.x, -direction.z)
	model.global_rotation.y = lerp_angle(model.global_rotation.y, yaw, minf(12.0 * delta, 1.0))


func get_facing() -> Vector3:
	return -model.global_basis.z


## Dodges the way the player is pressing, or straight back with nothing held.
func start_dodge(direction: Vector3) -> void:
	dodge_direction = direction.normalized() if direction != Vector3.ZERO else -get_facing()
	dodge_time_left = dodge_duration
	dodge_cooldown_left = dodge_cooldown
	# Positive angles are to Jax's left.
	var angle := get_facing().signed_angle_to(dodge_direction, Vector3.UP)
	if absf(angle) < PI / 4.0:
		model.play_action("Roll", 0.05, 1.6)
	elif absf(angle) > PI * 3.0 / 4.0:
		model.play_action("BackFlip", 0.05, 2.5)
	else:
		model.play_action("Dodge_Left" if angle > 0.0 else "Dodge_Right", 0.05, 1.6)


func is_dodging() -> bool:
	return dodge_time_left > 0.0


## Sits Jax on a stool: `seat` is where the sitting model goes, facing -Z, in the world.
func sit_down(seat: Vector3) -> void:
	# The body waits where the hips are, so the camera stays behind the stool.
	global_position = Vector3(seat.x, global_position.y, seat.z + 0.33)
	velocity = Vector3.ZERO
	model.global_position = seat
	model.global_rotation.y = 0.0
	model.bring_chair = false
	model.set_pose("Sitting_Talking")


func stand_up() -> void:
	model.position = model_home
	model.set_pose("Idle")


## Finds the closest thing in reach, shows its prompt, and uses it on [E].
func update_interaction(busy: bool) -> void:
	nearest_interactable = null
	if not busy:
		var best_distance := INF
		for area in reach.get_overlapping_areas():
			if area is Interactable and area.visible:
				var distance := global_position.distance_to(area.global_position)
				if distance < best_distance:
					best_distance = distance
					nearest_interactable = area

	if nearest_interactable:
		Messages.show_prompt("[E]  %s" % nearest_interactable.prompt)
		if Input.is_action_just_pressed("interact"):
			Messages.show_prompt("")
			nearest_interactable.interact()
	else:
		Messages.show_prompt("")


## A prompt left on screen mustn't follow Jax into the next scene.
func _exit_tree() -> void:
	Messages.show_prompt("")
