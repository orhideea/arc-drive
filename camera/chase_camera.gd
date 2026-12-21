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
## When walking, swing round behind the way the target faces once the player stops using the mouse.
## Fights use this all the time, not only while moving.
@export var follow_facing_always := false
@export var min_pitch := -1.0
@export var max_pitch := 0.2
## The views the player can switch between with V, the middle mouse button or the VIEW button. Each has a camera distance,
## a height above the target, how far in front of and to the left of the target's
## centre it sits, and whether the target is hidden (for first person).
const DRIVING_VIEWS := [
	{"name": "CHASE", "distance": 7.0, "height": 1.6, "forward": 0.0, "left": 0.0, "hide_target": false},
	{"name": "CLOSE CHASE", "distance": 4.2, "height": 1.2, "forward": 0.0, "left": 0.0, "hide_target": false},
	{"name": "COCKPIT (FIRST PERSON)", "distance": 0.0, "height": 1.08, "forward": 0.05, "left": 0.38, "hide_target": false},
	{"name": "HOOD", "distance": 0.0, "height": 1.05, "forward": 0.6, "left": 0.0, "hide_target": false},
]
const WALKING_VIEWS := [
	{"name": "THIRD PERSON", "distance": 4.5, "height": 1.6, "forward": 0.0, "left": 0.0, "hide_target": false},
	{"name": "OVER THE SHOULDER", "distance": 2.2, "height": 1.7, "forward": 0.0, "left": 0.0, "hide_target": false},
	{"name": "FIRST PERSON", "distance": 0.0, "height": 1.65, "forward": 0.15, "left": 0.0, "hide_target": true},
]
## The last view picked for driving and for walking, kept between scenes.
static var saved_view := {"driving": 0, "walking": 0}

var views: Array = DRIVING_VIEWS
var view_index := 0
## Extra distance from the mouse wheel, added to the view's own distance.
var zoom := 0.0

var look_yaw := 0.0
var look_pitch := -0.2
var follow_yaw := 0.0
var time_since_look := 0.0

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var view_label: Label = $ViewLabel


func _ready() -> void:
	top_level = true
	view_label.hide()
	views = DRIVING_VIEWS if follow_target_rotation else WALKING_VIEWS
	view_index = saved_view[view_kind()]
	apply_view()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	add_to_group("chase_camera")
	if target:
		global_position = target.global_position
		follow_yaw = yaw_behind(target)
		if not follow_target_rotation:
			look_yaw = target.global_rotation.y


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("camera_view"):
		next_view()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_MIDDLE:
		next_view()
		return
	# Holding Alt lets go of the mouse so the player can click the buttons on screen.
	if event is InputEventKey and event.keycode == KEY_ALT and not event.echo:
		if event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif not get_tree().paused:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if event is InputEventMouseButton and event.pressed and views[view_index].distance > 0.0:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom = maxf(zoom - 0.5, -views[view_index].distance + 1.5)
			apply_view()
			return
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = minf(zoom + 0.5, 8.0)
			apply_view()
			return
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

	var forward := get_target_forward()
	var offset: Vector3 = forward * views[view_index].forward + forward.cross(Vector3.DOWN) * views[view_index].left
	# First person views sit exactly in place. Trailing behind, even slightly, would leave the car or the head.
	var first_person: bool = views[view_index].distance == 0.0
	if first_person:
		global_position = target.global_position + offset
	else:
		global_position = global_position.lerp(target.global_position + offset, follow_speed * delta)
	spring_arm.rotation.x = look_pitch

	if follow_target_rotation:
		if time_since_look > recenter_delay:
			look_yaw = lerp_angle(look_yaw, 0.0, turn_speed * delta)
		if first_person:
			follow_yaw = yaw_behind(target)
		else:
			follow_yaw = lerp_angle(follow_yaw, yaw_behind(target), turn_speed * delta)
		rotation.y = follow_yaw + look_yaw
	else:
		if time_since_look > recenter_delay and target.has_method("get_facing"):
			var moving: bool = Vector2(target.velocity.x, target.velocity.z).length() > 0.5
			if moving or follow_facing_always:
				look_yaw = lerp_angle(look_yaw, yaw_along(target.get_facing()), turn_speed * 0.6 * delta)
		rotation.y = look_yaw


## Switches to the next camera view.
func next_view() -> void:
	view_index = (view_index + 1) % views.size()
	saved_view[view_kind()] = view_index
	zoom = 0.0
	apply_view()
	show_view_name()


func apply_view() -> void:
	var view: Dictionary = views[view_index]
	spring_arm.spring_length = view.distance + zoom
	spring_arm.position = Vector3(0, view.height, 0)
	if target:
		target.visible = not view.hide_target


func view_kind() -> String:
	return "driving" if follow_target_rotation else "walking"


func show_view_name() -> void:
	view_label.text = "VIEW:  " + views[view_index].name
	view_label.show()
	view_label.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(1.0)
	tween.tween_property(view_label, "modulate:a", 0.0, 0.5)


## The spring arm points along +Z, so to sit behind the target
## the rig must face the opposite way to the target's forward (+Z).
## Which way the target faces: cars drive along their +Z, and on foot
## "forward" is wherever the camera looks.
func get_target_forward() -> Vector3:
	if follow_target_rotation:
		return target.global_basis.z
	return Vector3.FORWARD.rotated(Vector3.UP, rotation.y)


func yaw_behind(node: Node3D) -> float:
	return yaw_along(node.global_basis.z)


## The rig yaw that puts the camera behind something looking along `forward`.
func yaw_along(forward: Vector3) -> float:
	return atan2(-forward.x, -forward.z)
