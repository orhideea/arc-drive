class_name Door
extends Node3D
## A door in its frame: a panelled leaf with a handle on both sides, hinged on the left,
## with a dim doorway behind it. open() and close() swing it on its hinge.
## The node sits at the bottom middle of the doorway and the door's front faces +Z.

@export var size := Vector2(1.1, 2.2)
@export var color := Color(0.25, 0.2, 0.17)
## How far it swings open, in degrees. Negative swings it out towards the front (+Z),
## positive swings it in, away from the front.
@export var swing := -95.0
## Off for a door that already has a frame round it, such as the garage's side door.
@export var has_frame := true
## A heavy steel door, with a push bar and a small wired-glass window instead of panels.
@export var steel := false

var hinge := Node3D.new()
var is_open := false
var tween: Tween


func _ready() -> void:
	if has_frame:
		add_child(make_frame(size, color.darkened(0.45)))
	hinge.name = "Hinge"
	hinge.position = Vector3(-size.x / 2.0, 0, 0)
	add_child(hinge)
	build_leaf()


## The frame round a doorway, and the dark hall behind it that shows when the door opens.
## Leave the hall out for a door with a real place behind it.
static func make_frame(doorway: Vector2, frame_color: Color, hall := true) -> Node3D:
	var frame := Node3D.new()
	frame.name = "Frame"
	var width := 0.1
	add_box(frame, Vector3(width, doorway.y + width, 0.16), Vector3(-(doorway.x + width) / 2.0, (doorway.y + width) / 2.0, 0), frame_color)
	add_box(frame, Vector3(width, doorway.y + width, 0.16), Vector3((doorway.x + width) / 2.0, (doorway.y + width) / 2.0, 0), frame_color)
	add_box(frame, Vector3(doorway.x + width * 2.0, width, 0.16), Vector3(0, doorway.y + width / 2.0, 0), frame_color)
	if not hall:
		return frame
	var backing := add_box(frame, Vector3(doorway.x, doorway.y, 0.01), Vector3(0, doorway.y / 2.0, -0.035), Color(0.03, 0.025, 0.02))
	var hall_light: StandardMaterial3D = backing.mesh.material
	hall_light.emission_enabled = true
	hall_light.emission = Color(1, 0.7, 0.4)
	hall_light.emission_energy_multiplier = 0.08
	return frame


func build_leaf() -> void:
	var leaf := StaticBody3D.new()
	leaf.name = "Leaf"
	leaf.position = Vector3(size.x / 2.0, size.y / 2.0, 0)
	hinge.add_child(leaf)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(size.x, size.y, 0.05)
	leaf.add_child(shape)
	add_box(leaf, Vector3(size.x, size.y, 0.05), Vector3.ZERO, color)
	var trim := color.lightened(0.12)
	var metal := Color(0.7, 0.68, 0.62)
	for side: float in [-1.0, 1.0]:
		var face := side * 0.03
		if steel:
			# A small window with wire in the glass, and a push bar across the middle.
			add_box(leaf, Vector3(0.3, 0.4, 0.012), Vector3(0, size.y * 0.25, face), Color(0.35, 0.45, 0.5, 0.6))
			for i in 3:
				add_box(leaf, Vector3(0.3, 0.006, 0.014), Vector3(0, size.y * 0.25 - 0.13 + i * 0.13, face), Color(0.2, 0.2, 0.2))
			add_box(leaf, Vector3(size.x * 0.75, 0.05, 0.05), Vector3(0, -0.1, side * 0.07), metal)
			# Rivets round the edge, and scuffs where it gets kicked open.
			for y in [-0.45, 0.45]:
				add_box(leaf, Vector3(size.x - 0.08, 0.02, 0.01), Vector3(0, size.y * y, face), trim)
			add_box(leaf, Vector3(size.x - 0.1, 0.25, 0.008), Vector3(0, -size.y / 2.0 + 0.16, face), Color(0.12, 0.11, 0.1))
		else:
			# Two raised panels, a kick plate and a lever handle.
			add_box(leaf, Vector3(size.x - 0.3, size.y * 0.36, 0.015), Vector3(0, size.y * 0.2, face), trim)
			add_box(leaf, Vector3(size.x - 0.3, size.y * 0.3, 0.015), Vector3(0, -size.y * 0.24, face), trim)
			add_box(leaf, Vector3(size.x - 0.06, 0.18, 0.01), Vector3(0, -size.y / 2.0 + 0.1, face), metal.darkened(0.3))
			add_box(leaf, Vector3(0.06, 0.06, 0.03), Vector3(size.x / 2.0 - 0.12, -0.1, side * 0.04), metal)
			add_box(leaf, Vector3(0.16, 0.025, 0.025), Vector3(size.x / 2.0 - 0.18, -0.1, side * 0.06), metal)
	# Hinges on the frame side.
	for y in [-0.35, 0.35]:
		add_box(leaf, Vector3(0.04, 0.14, 0.07), Vector3(-size.x / 2.0, size.y * y, 0), Color(0.15, 0.15, 0.15))


func open() -> void:
	swing_to(swing)
	is_open = true


func close() -> void:
	swing_to(0.0)
	is_open = false


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


func swing_to(angle: float) -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(hinge, "rotation_degrees:y", angle, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


static func add_box(parent: Node3D, box_size: Vector3, at: Vector3, box_color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = box_size
	var material := StandardMaterial3D.new()
	material.albedo_color = box_color
	material.roughness = 0.75
	if box_color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	parent.add_child(instance)
	return instance
