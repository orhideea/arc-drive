extends Node3D
## An armoured figure built from simple shapes and animated in code.
## Used for Jax and for everyone else in the city. It faces -Z.

@export var suit_color := Color(0.12, 0.13, 0.16)
@export var glow_color := Color(0, 0.9, 1)

var walk_phase := 0.0
var is_swinging := false

@onready var left_arm: Node3D = $LeftArm
@onready var right_arm: Node3D = $RightArm
@onready var left_leg: Node3D = $LeftLeg
@onready var right_leg: Node3D = $RightLeg
@onready var upper_body: Node3D = $UpperBody


func _ready() -> void:
	set_colors(suit_color, glow_color)


func set_colors(suit: Color, glow: Color) -> void:
	suit_color = suit
	glow_color = glow
	var suit_material := StandardMaterial3D.new()
	suit_material.albedo_color = suit
	suit_material.metallic = 0.6
	suit_material.roughness = 0.35
	var glow_material := StandardMaterial3D.new()
	glow_material.albedo_color = glow
	glow_material.emission_enabled = true
	glow_material.emission = glow
	glow_material.emission_energy_multiplier = 3.0
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D"):
		mesh.material_override = glow_material if mesh.name.begins_with("Glow") else suit_material


## Swings arms and legs to match how fast the figure is moving.
func animate(speed: float, on_floor: bool, delta: float) -> void:
	var stride := clampf(speed / 7.0, 0.0, 1.0)
	walk_phase += delta * (4.0 + speed * 1.2)
	var swing := sin(walk_phase) * stride * 0.9

	if on_floor:
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
	else:
		left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.6, delta * 8.0)
		right_leg.rotation.x = lerpf(right_leg.rotation.x, -0.3, delta * 8.0)

	if not is_swinging:
		left_arm.rotation.x = -swing * 0.8
		right_arm.rotation.x = swing * 0.8

	# A slow breathing bob when standing still, a faster one when running.
	upper_body.position.y = sin(walk_phase * 2.0) * (0.015 + stride * 0.03)


## Plays a quick punch or slash with one arm.
func swing(use_right_arm: bool, heavy: bool) -> void:
	var arm := right_arm if use_right_arm else left_arm
	var reach := 2.2 if heavy else 1.6
	var time := 0.22 if heavy else 0.12
	is_swinging = true
	var tween := create_tween()
	tween.tween_property(arm, "rotation:x", reach, time).set_trans(Tween.TRANS_BACK)
	tween.parallel().tween_property(upper_body, "rotation:y", 0.4 if use_right_arm else -0.4, time)
	tween.tween_property(arm, "rotation:x", 0.0, time * 1.5)
	tween.parallel().tween_property(upper_body, "rotation:y", 0.0, time * 1.5)
	tween.tween_callback(func(): is_swinging = false)


## Raises both arms in a guard, used for parrying.
func guard() -> void:
	is_swinging = true
	var tween := create_tween()
	tween.tween_property(left_arm, "rotation:x", 1.4, 0.08)
	tween.parallel().tween_property(right_arm, "rotation:x", 1.4, 0.08)
	tween.tween_interval(0.25)
	tween.tween_property(left_arm, "rotation:x", 0.0, 0.15)
	tween.parallel().tween_property(right_arm, "rotation:x", 0.0, 0.15)
	tween.tween_callback(func(): is_swinging = false)
