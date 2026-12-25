extends MeshInstance3D
## Builds the car's smooth body and its top by joining cross-sections from front to back.
## The garage design changes the shape: a longer, lower nose, a wider body, a lower roof,
## and thicker armour that bulks the body out. The top is a glass canopy, a painted hard
## top with side windows, or open, and the windows come in several tints.

## Body sections, front to back: z position, half width, bottom height, top height.
const BODY_SECTIONS := [
	[2.25, 0.78, 0.44, 0.58],
	[2.1, 0.92, 0.41, 0.66],
	[1.7, 0.98, 0.4, 0.79],
	[1.1, 0.96, 0.4, 0.83],
	[0.4, 0.93, 0.4, 0.85],
	[-0.4, 0.95, 0.4, 0.87],
	[-1.1, 0.99, 0.4, 0.92],
	[-1.7, 0.98, 0.42, 0.93],
	[-2.1, 0.93, 0.46, 0.91],
	[-2.27, 0.86, 0.52, 0.86],
]

## Canopy sections, front to back: z position, half width, base height, top height.
const CANOPY_SECTIONS := [
	[1.0, 0.74, 0.83, 0.83],
	[0.45, 0.7, 0.845, 1.2],
	[-0.2, 0.66, 0.86, 1.3],
	[-0.9, 0.62, 0.885, 1.22],
	[-1.6, 0.54, 0.925, 0.96],
	[-1.85, 0.5, 0.93, 0.93],
]

## Window tints: colour (with how see-through it is) and how mirror-like.
const WINDOW_TINTS := {
	"smoke": [Color(0.1, 0.11, 0.13, 0.6), 0.6],
	"dark": [Color(0.02, 0.03, 0.05, 0.92), 1.0],
	"cyan": [Color(0.0, 0.55, 0.65, 0.5), 0.5],
	"amber": [Color(0.7, 0.4, 0.0, 0.5), 0.5],
	"mirror": [Color(0.75, 0.8, 0.85, 0.95), 1.0],
}
## Which strips of a canopy ring are the side windows, and which are the roof.
const SIDE_STRIPS := [0, 1, 4, 5]
const ROOF_STRIPS := [2, 3]

@export var paint: Material

## The body as last built, front to back: [z, half width, bottom height, top height].
var shape := []


func _ready() -> void:
	build(Game.DEFAULT_DESIGN)


func build(design: Dictionary) -> void:
	var nose_stretch := lerpf(0.92, 1.12, design.nose)
	var width_scale := lerpf(0.92, 1.08, design.width)
	var roof_offset := lerpf(-0.12, 0.08, design.roof)
	var armour_bulk := lerpf(0.0, 0.07, design.armour)

	var body_rings := []
	shape = []
	for section in BODY_SECTIONS:
		var z: float = section[0]
		var top: float = section[3]
		if z > 0.0:
			z *= nose_stretch
			# A longer nose also sits lower at the very front.
			top -= (nose_stretch - 1.0) * z * 0.25
		var width: float = section[1] * width_scale + armour_bulk
		shape.append([z, width, section[2] - armour_bulk * 0.5, top + armour_bulk * 0.5])
		body_rings.append(body_ring(z, width, shape[-1][2], shape[-1][3]))
	var canopy_rings := []
	for section in CANOPY_SECTIONS:
		var top: float = section[3]
		if top > section[2]:
			top = maxf(top + roof_offset, section[2] + 0.1)
		canopy_rings.append(canopy_ring(section[0], section[1] * width_scale, section[2] + armour_bulk * 0.5, top + armour_bulk * 0.5))

	var glass := window_material(design.windows)
	var array_mesh := ArrayMesh.new()
	add_surface(array_mesh, body_rings, true, paint)
	match design.top:
		"canopy":
			add_surface(array_mesh, canopy_rings, false, glass)
		"hardtop":
			add_surface(array_mesh, canopy_rings, false, glass, SIDE_STRIPS)
			add_surface(array_mesh, canopy_rings, false, paint, ROOF_STRIPS)
		"open":
			# Only the windscreen stays.
			add_surface(array_mesh, canopy_rings.slice(0, 2), false, glass)
	mesh = array_mesh


## The body's [z, half width, bottom height, top height] at any point along it, so lamps and
## trim can sit on the surface whatever shape the design gives it.
func section_at(z: float) -> Array:
	for i in shape.size() - 1:
		var front: Array = shape[i]
		var back: Array = shape[i + 1]
		if z >= back[0]:
			var along := clampf(inverse_lerp(front[0], back[0], z), 0.0, 1.0)
			return [z, lerpf(front[1], back[1], along), lerpf(front[2], back[2], along), lerpf(front[3], back[3], along)]
	return shape[-1]


static func window_material(tint: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = WINDOW_TINTS[tint][0]
	material.metallic = WINDOW_TINTS[tint][1]
	material.roughness = 0.05
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


## A closed loop around the body: up the right side from the bottom centre
## to the top centre, then back down the left side.
func body_ring(z: float, width: float, bottom: float, top: float) -> PackedVector3Array:
	var height := top - bottom
	var right_side := [
		Vector2(0.0, bottom),
		Vector2(0.85 * width, bottom),
		Vector2(width, bottom + 0.2 * height),
		Vector2(width, bottom + 0.6 * height),
		Vector2(0.92 * width, bottom + 0.9 * height),
		Vector2(0.6 * width, top),
		Vector2(0.0, top + 0.02),
	]
	var ring := PackedVector3Array()
	for point in right_side:
		ring.append(Vector3(point.x, point.y, z))
	for i in range(right_side.size() - 2, 0, -1):
		ring.append(Vector3(-right_side[i].x, right_side[i].y, z))
	return ring


## An open arch over the top of the car, from the left base to the right base.
func canopy_ring(z: float, width: float, base: float, top: float) -> PackedVector3Array:
	var height := top - base
	var left_side := [
		Vector2(-width, base),
		Vector2(-0.85 * width, base + 0.6 * height),
		Vector2(-0.5 * width, base + 0.95 * height),
	]
	var ring := PackedVector3Array()
	for point in left_side:
		ring.append(Vector3(point.x, point.y, z))
	ring.append(Vector3(0.0, top, z))
	for i in range(left_side.size() - 1, -1, -1):
		ring.append(Vector3(-left_side[i].x, left_side[i].y, z))
	return ring


## Joins the rings into a surface. `strips` picks which strips around the ring to fill;
## leave it empty for all of them.
func add_surface(array_mesh: ArrayMesh, rings: Array, closed: bool, material: Material, strips := []) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring_size: int = rings[0].size()
	if strips.is_empty():
		strips = range(ring_size if closed else ring_size - 1)
	for r in rings.size() - 1:
		var front: PackedVector3Array = rings[r]
		var back: PackedVector3Array = rings[r + 1]
		for i: int in strips:
			var next := (i + 1) % ring_size
			add_quad(surface, front[i], front[next], back[next], back[i])

	if closed:
		add_cap(surface, rings[0], true)
		add_cap(surface, rings[rings.size() - 1], false)

	surface.generate_normals()
	surface.set_material(material)
	surface.commit(array_mesh)


func add_quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for point in [a, b, c, a, c, d]:
		surface.add_vertex(point)


## Closes the end of the body with a fan of triangles around its centre.
func add_cap(surface: SurfaceTool, ring: PackedVector3Array, is_front: bool) -> void:
	var centre := Vector3.ZERO
	for point in ring:
		centre += point
	centre /= ring.size()
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if is_front:
			for point in [centre, b, a]:
				surface.add_vertex(point)
		else:
			for point in [centre, a, b]:
				surface.add_vertex(point)
