class_name Furniture
extends RefCounted
## Kenney's furniture models (assets/furniture), sized to fit and dirtied up for the Kettle.

const FOLDER := "res://assets/furniture/%s.obj"


## A model standing on the ground at its centre, scaled so it is `height` metres tall.
## Seats face -Z, like people do. A `tint` other than white darkens and recolours it.
static func make(model: String, height: float, tint := Color.WHITE) -> Node3D:
	var mesh: Mesh = load(FOLDER % model)
	var bounds := mesh.get_aabb()
	var scale := height / bounds.size.y
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.scale = Vector3.ONE * scale
	# Move the model so its middle is over the origin and it stands on the ground.
	var middle := bounds.get_center()
	instance.position = Vector3(-middle.x, -bounds.position.y, -middle.z) * scale
	if tint != Color.WHITE:
		for surface in mesh.get_surface_count():
			var worn := StandardMaterial3D.new()
			var original := mesh.surface_get_material(surface) as BaseMaterial3D
			var base := original.albedo_color if original else Color.GRAY
			worn.albedo_color = base * tint
			worn.roughness = 0.9
			instance.set_surface_override_material(surface, worn)
	var holder := Node3D.new()
	holder.add_child(instance)
	return holder
