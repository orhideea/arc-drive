extends RefCounted
## Layers of clothing that go over a person's body: a jacket cut from the body's own shape,
## so it bends with them, and open tubes for coat tails, skirts, hoods and umbrellas.
## Sizes are in the body's own space: metres, standing straight, facing +Z.

## The jacket is this far out from the skin.
const THICKNESS := 0.022
const PersonScript := preload("res://characters/person.gd")

static var jackets := {}


## The body's chest and arms pushed outwards. jacket.gdshader trims its edges.
static func jacket(body: ArrayMesh, female: bool) -> ArrayMesh:
	if jackets.has(body):
		return jackets[body]
	var arrays := body.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var standing: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
	var covered: Array[bool] = []
	for i in vertices.size():
		var at := Vector3(standing[i * 4], standing[i * 4 + 1], standing[i * 4 + 2])
		var region := PersonScript.region_at(at, female)
		covered.append(region in [PersonScript.REGION_TOP, PersonScript.REGION_SLEEVE] \
				or region == PersonScript.REGION_BOTTOM and at.y > PersonScript.EDGES[female].waist_height - 0.09)
		vertices[i] += normals[i] * THICKNESS
	var indices := PackedInt32Array()
	var all: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for i in range(0, all.size(), 3):
		if covered[all[i]] or covered[all[i + 1]] or covered[all[i + 2]]:
			indices.append_array([all[i], all[i + 1], all[i + 2]])
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, body.surface_get_format(0))
	jackets[body] = mesh
	return mesh


## A tube through `rings`, each [height, half width, half depth], from the top down.
## `gap` leaves that much of the circle (in radians) open at the front.
static func wrap(rings: Array, gap := 0.0, sides := 16) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring: Array in rings:
		for i in sides + 1:
			var angle := gap / 2.0 + i * (TAU - gap) / sides
			surface.add_vertex(Vector3(sin(angle) * ring[1], ring[0], cos(angle) * ring[2]))
	for r in rings.size() - 1:
		for i in sides:
			var a := r * (sides + 1) + i
			var b := a + sides + 1
			for index in [a, b, a + 1, a + 1, b, b + 1]:
				surface.add_index(index)
	surface.generate_normals()
	return surface.commit()


## Makes a tube that hangs from the hips move with the legs, so it can be skinned to the body.
## `to_mesh` turns body space into the body mesh's own space.
static func hang_from_hips(tube: ArrayMesh, skin: Skin, to_mesh: Transform3D) -> ArrayMesh:
	var binds := {}
	for i in skin.get_bind_count():
		binds[String(skin.get_bind_name(i))] = i
	var arrays := tube.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	for i in vertices.size():
		# Lower down, the cloth follows the thigh on its own side more than the hips.
		var follow := clampf((1.02 - vertices[i].y) / 0.35, 0.0, 1.0) * 0.85
		var left := clampf(vertices[i].x / 0.1 * 0.5 + 0.5, 0.0, 1.0)
		bones.append_array([binds["pelvis"], binds["thigh_l"], binds["thigh_r"], 0])
		weights.append_array([1.0 - follow, follow * left, follow * (1.0 - left), 0.0])
		vertices[i] = to_mesh * vertices[i]
		normals[i] = to_mesh.basis * normals[i]
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals.duplicate()
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
