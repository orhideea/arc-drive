extends Node3D
## The small things that make the car read as a car: headlamps, tail lights that
## brighten under braking, door lines, mirrors, exhaust flames when boosting,
## and the bubble that shows while a shield pickup is running.
## Rebuilt by the car whenever its design changes, so the parts follow the body's shape.

var headlamp_material := glow_material(Color(1, 0.95, 0.85), 5.0)
var tail_material := glow_material(Color(1, 0.05, 0.1), 2.0)
var flame_material := glow_material(Color(0.3, 0.8, 1), 6.0)
var trim_material := StandardMaterial3D.new()
var shield_material := StandardMaterial3D.new()

var flames: Array[MeshInstance3D] = []
var shield: MeshInstance3D

@onready var car: Car = get_parent()


func _init() -> void:
	trim_material.albedo_color = Color(0.02, 0.02, 0.03)
	trim_material.roughness = 0.4
	shield_material.albedo_color = Color(0.2, 0.9, 1, 0.18)
	shield_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shield_material.emission_enabled = true
	shield_material.emission = Color(0.2, 0.9, 1)
	shield_material.emission_energy_multiplier = 0.6
	shield_material.cull_mode = BaseMaterial3D.CULL_DISABLED


## `front` and `rear` are the z of the nose and tail, `width` the half width of the body.
func build(front: float, rear: float, width: float) -> void:
	for child in get_children():
		child.free()
	flames.clear()

	for side: float in [-1.0, 1.0]:
		# Headlamps: a slim bar on each side of the nose, angled back along the wing.
		add_box(Vector3(0.38, 0.05, 0.08), Vector3(side * 0.5, 0.56, front - 0.14), headlamp_material, side * 0.35)
		# Tail lights across the back.
		add_box(Vector3(0.55, 0.07, 0.04), Vector3(side * 0.48, 0.74, rear + 0.01), tail_material)
		# Door lines: a front and back edge, a line along the bottom and a handle.
		var door_x := side * (width + 0.006)
		add_box(Vector3(0.012, 0.34, 0.012), Vector3(door_x, 0.64, 0.95), trim_material)
		add_box(Vector3(0.012, 0.3, 0.012), Vector3(door_x, 0.66, -0.55), trim_material)
		add_box(Vector3(0.012, 0.012, 1.5), Vector3(door_x, 0.47, 0.2), trim_material)
		add_box(Vector3(0.02, 0.03, 0.16), Vector3(door_x, 0.74, -0.3), trim_material)
		# Mirrors on short arms.
		add_box(Vector3(0.16, 0.08, 0.1), Vector3(side * (width + 0.1), 0.9, 0.85), trim_material)
		# Exhaust flames, shown only while boosting.
		var flame := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.09
		cone.height = 0.7
		flame.mesh = cone
		flame.material_override = flame_material
		flame.position = Vector3(side * 0.32, 0.5, rear - 0.35)
		flame.rotation.x = -PI / 2
		flame.hide()
		add_child(flame)
		flames.append(flame)
	# A lit strip joining the tail lights.
	add_box(Vector3(0.4, 0.025, 0.03), Vector3(0, 0.74, rear + 0.01), tail_material)

	shield = MeshInstance3D.new()
	var bubble := SphereMesh.new()
	bubble.radius = 2.8
	bubble.height = 3.2
	shield.mesh = bubble
	shield.material_override = shield_material
	shield.position = Vector3(0, 0.7, 0)
	shield.hide()
	add_child(shield)


func _process(_delta: float) -> void:
	var boosting := car.is_boosting or car.nitro_time > 0.0
	for flame in flames:
		flame.visible = boosting
		flame.scale = Vector3.ONE * randf_range(0.8, 1.3)
	flame_material.emission = Color(1, 0.55, 0.15) if car.nitro_time > 0.0 else Color(0.3, 0.8, 1)
	tail_material.emission_energy_multiplier = 6.0 if car.throttle < 0.0 or car.handbrake else 2.0
	shield.visible = car.shield_time > 0.0
	# Knocked-out lights flicker while an EMP has the engine down.
	headlamp_material.emission_energy_multiplier = randf_range(0.0, 2.0) if car.stun_time > 0.0 else 5.0


func add_box(size: Vector3, at: Vector3, material: Material, yaw := 0.0) -> void:
	var piece := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	piece.mesh = box
	piece.material_override = material
	piece.position = at
	piece.rotation.y = yaw
	add_child(piece)


static func glow_material(color: Color, energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	return material
