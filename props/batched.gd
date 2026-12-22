extends Node3D
## A base for big scenery out of reach, such as the two cities. Boxes, drums and balls are
## collected first and then drawn in one batch for each shape and material, with no
## collision and no shadows. Call draw_batches() once everything has been added.

var meshes := {}
## Everything still to be drawn: [shape, material] to a list of transforms.
var batches := {}


func _init() -> void:
	meshes["box"] = BoxMesh.new()
	meshes["drum"] = cylinder_mesh(1.0, 10)
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 8
	ball.rings = 4
	meshes["ball"] = ball


## A cylinder of height 1 and radius 1 at the bottom, narrowing to `top` at the top.
func cylinder_mesh(top: float, sides: int) -> CylinderMesh:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = top
	cylinder.bottom_radius = 1.0
	cylinder.height = 1.0
	cylinder.radial_segments = sides
	cylinder.rings = 1
	return cylinder


func block(size: Vector3, at: Vector3, material: Material, turn := 0.0) -> void:
	add_to("box", material, Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(size), at))


func drum(radius: float, height: float, at: Vector3, material: Material) -> void:
	add_to("drum", material, Transform3D(Basis.from_scale(Vector3(radius, height, radius)), at))


## A square bar from one point to another.
func beam(from: Vector3, to: Vector3, thick: float, material: Material) -> void:
	var along := to - from
	var side := Vector3.RIGHT if absf(along.normalized().x) < 0.9 else Vector3.BACK
	var basis := Basis.looking_at(along, along.cross(side).normalized())
	add_to("box", material, Transform3D(basis * Basis.from_scale(Vector3(thick, thick, along.length())), (from + to) / 2.0))


func add_to(shape: String, material: Material, transform_of_copy: Transform3D) -> void:
	var key := [shape, material]
	if not batches.has(key):
		batches[key] = []
	batches[key].append(transform_of_copy)


func draw_batches() -> void:
	for key: Array in batches:
		var copies := MultiMesh.new()
		copies.transform_format = MultiMesh.TRANSFORM_3D
		copies.mesh = meshes[key[0]]
		copies.instance_count = batches[key].size()
		for i in batches[key].size():
			copies.set_instance_transform(i, batches[key][i])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = copies
		instance.material_override = key[1]
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)
