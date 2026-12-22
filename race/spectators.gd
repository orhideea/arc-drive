extends Node3D
## Crowds behind fences and in grandstands along the track, and tall light towers with
## cameras that watch the race. The crowd is drawn with MultiMeshes, so it costs very little:
## each person is a pair of legs, a top with arms, skin and hair, each in its own colour.

@export var race_line: Path3D

const SHIRT_COLORS := [Color(0.62, 0.14, 0.22), Color(0.1, 0.42, 0.62), Color(0.68, 0.46, 0.1), Color(0.34, 0.16, 0.5), Color(0.12, 0.45, 0.24), Color(0.55, 0.55, 0.6), Color(0.14, 0.14, 0.2)]
const SKIN_COLORS := [Color(0.95, 0.76, 0.62), Color(0.85, 0.62, 0.45), Color(0.62, 0.42, 0.28), Color(0.4, 0.26, 0.18)]
const TROUSER_COLORS := [Color(0.1, 0.12, 0.2), Color(0.16, 0.16, 0.18), Color(0.3, 0.24, 0.18), Color(0.12, 0.2, 0.3)]
const HAIR_COLORS := [Color(0.07, 0.05, 0.04), Color(0.3, 0.17, 0.08), Color(0.7, 0.55, 0.3), Color(0.9, 0.15, 0.55), Color(0.1, 0.7, 0.9)]
const METAL := Color(0.2, 0.2, 0.24)
## How far from the centre line the fences stand. The road's rails are about 10 metres out.
const FENCE_DISTANCE := 12.5
const STAND_LENGTH := 24.0

var random := RandomNumberGenerator.new()
## Where each person stands. Some cheer with their arms up, so there are two lists.
var standing: Array[Transform3D] = []
var cheering: Array[Transform3D] = []
## Fence posts, rails, grandstand steps and tower poles, all stretched copies of one box.
var metalwork: Array[Transform3D] = []


func _ready() -> void:
	random.seed = 7
	add_fence_crowds()
	add_grandstands()
	fill_built_stands()
	add_towers()

	add_people(standing, false)
	add_people(cheering, true)
	var colors: Array[Color] = []
	colors.resize(metalwork.size())
	colors.fill(METAL)
	add_multimesh(BoxMesh.new(), metalwork, colors)


## Draws one person at each spot, with random clothes, skin and hair. Returns the legs, tops,
## skin and hair, in that order.
func add_people(spots: Array[Transform3D], arms_up: bool, shirts := SHIRT_COLORS, coats := false) -> Array[MultiMeshInstance3D]:
	var legs: Array[Array] = []
	var top: Array[Array] = [[capsule(0.18, 0.66), Vector3(0, 1.14, 0), 0.0, 0.62]]
	var skin: Array[Array] = [[ball(0.12), Vector3(0, 1.63, 0), 0.0, 1.0], [tube(0.045, 0.05, 0.1), Vector3(0, 1.48, 0), 0.0, 1.0]]
	var hair: Array[Array] = [[ball(0.13), Vector3(0, 1.67, -0.035), 0.0, 1.0]]
	for side: float in [-1.0, 1.0]:
		legs.append([tube(0.085, 0.055, 0.86), Vector3(side * 0.09, 0.43, 0), 0.0, 1.0])
		legs.append([tube(0.06, 0.07, 0.07), Vector3(side * 0.09, 0.04, 0.05), 0.0, 1.9])
		var lean := side * (2.6 if arms_up else 0.14)
		var shoulder := Vector3(side * 0.21, 1.38, 0)
		var reach := Vector3(0, -0.56, 0).rotated(Vector3.BACK, lean)
		top.append([tube(0.06, 0.038, 0.56), shoulder + reach / 2.0, lean, 1.0])
		skin.append([ball(0.045), shoulder + reach * 1.06, 0.0, 1.0])
	if coats:
		top.append([tube(0.17, 0.27, 0.42), Vector3(0, 0.74, 0), 0.0, 0.75])
	return [
		add_multimesh(join(legs), spots, pick(TROUSER_COLORS, spots.size())),
		add_multimesh(join(top), spots, pick(shirts, spots.size())),
		add_multimesh(join(skin), spots, pick(SKIN_COLORS, spots.size())),
		add_multimesh(join(hair), spots, pick(HAIR_COLORS, spots.size())),
	]


## A rounded body.
func capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	mesh.rings = 3
	return mesh


## A tapered limb or body part.
func tube(top_radius: float, bottom_radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 1
	return mesh


func ball(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 10
	mesh.rings = 6
	return mesh


## One mesh from several shapes, each listed as [shape, position, lean sideways, depth].
func join(parts: Array[Array]) -> ArrayMesh:
	var surface := SurfaceTool.new()
	for part in parts:
		var turned := Basis(Vector3.BACK, part[2]) * Basis.from_scale(Vector3(1, 1, part[3]))
		surface.append_from(part[0], 0, Transform3D(turned, part[1]))
	return surface.commit()


func pick(colors: Array, count: int) -> Array[Color]:
	var result: Array[Color] = []
	for i in count:
		result.append(colors[random.randi() % colors.size()])
	return result


func add_multimesh(mesh: Mesh, transforms: Array[Transform3D], colors: Array[Color]) -> MultiMeshInstance3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	for i in transforms.size():
		multimesh.set_instance_transform(i, transforms[i])
		multimesh.set_instance_color(i, colors[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multimesh
	instance.material_override = material
	add_child(instance)
	return instance


## A spot beside the track: `side` is metres to the left of the centre line, negative for right.
func beside_track(distance: float, side: float) -> Transform3D:
	var spot := race_line.curve.sample_baked_with_rotation(fposmod(distance, race_line.curve.get_baked_length()))
	spot.origin += spot.basis.x * side
	return race_line.transform * spot


## True when a spot is at least `clearance` metres from every part of the road, so nothing
## stands on the track where it bends back, and not inside a building.
func is_clear(point: Vector3, clearance: float) -> bool:
	var local := race_line.to_local(point)
	var road := race_line.curve.get_closest_point(local)
	if Vector2(local.x - road.x, local.z - road.z).length() < clearance:
		return false
	for block in get_parent().get_node("City").get_children():
		var shape: CollisionShape3D = block.get_node("CollisionShape3D")
		var inside := shape.global_transform.affine_inverse() * point
		if absf(inside.x) < 0.55 and absf(inside.z) < 0.55:
			return false
	return true


## A person at `at`, turned towards `watching`.
func add_person(at: Vector3, watching: Vector3) -> void:
	var facing := Vector2(watching.x - at.x, watching.z - at.z)
	var turn := atan2(facing.x, facing.y) + random.randf_range(-0.3, 0.3)
	var height := random.randf_range(0.9, 1.1)
	var spot := Transform3D(Basis(Vector3.UP, turn).scaled_local(Vector3(1, height, 1)), at)
	(cheering if random.randf() < 0.25 else standing).append(spot)


## Adds a box of the given size, placed relative to `frame`.
func add_metal(frame: Transform3D, at: Vector3, size: Vector3) -> void:
	metalwork.append(frame * Transform3D(Basis.from_scale(size), at))


## Every 40 metres, on both sides, a stretch of fence with two rows of people behind it.
func add_fence_crowds() -> void:
	for start in range(0, int(race_line.curve.get_baked_length()), 40):
		for side: float in [-1.0, 1.0]:
			for i in 8:
				var distance := start + i * 3.0
				var fence := beside_track(distance, side * FENCE_DISTANCE)
				if not is_clear(fence.origin, FENCE_DISTANCE - 0.5):
					continue
				add_metal(fence, Vector3(0, 0.55, 0), Vector3(0.1, 1.1, 0.1))
				add_metal(fence, Vector3(0, 1.05, 0), Vector3(0.08, 0.08, 3.1))
				for row: float in [1.0, 2.4]:
					for place: float in [-0.9, 0.3, 1.5]:
						var spot := beside_track(distance + place + random.randf_range(-0.2, 0.2), side * (FENCE_DISTANCE + row))
						if random.randf() < 0.8 and is_clear(spot.origin, FENCE_DISTANCE):
							add_person(spot.origin, beside_track(distance + place, 0.0).origin)


## Up to three stepped grandstands behind the fences, wherever there is room for one.
func add_grandstands() -> void:
	var stands := 0
	var distance := 150.0
	while distance < race_line.curve.get_baked_length() and stands < 3:
		for side: float in [-1.0, 1.0]:
			if has_room_for_stand(distance, side):
				add_grandstand(beside_track(distance, side * 18.0), side)
				stands += 1
				distance += 200.0
				break
		distance += 10.0


func has_room_for_stand(distance: float, side: float) -> bool:
	var frame := beside_track(distance, side * 18.0)
	for along: float in [-STAND_LENGTH / 2, 0.0, STAND_LENGTH / 2]:
		for back: float in [0.0, 9.0]:
			if not is_clear(frame * Vector3(side * back, 0, along), 16.0):
				return false
	return true


## Four steps rising away from the track, with a row of people on each.
func add_grandstand(frame: Transform3D, side: float) -> void:
	for step in 4:
		var top := 0.8 + step
		add_metal(frame, Vector3(side * step * 2.5, top / 2.0, 0), Vector3(2.5, top, STAND_LENGTH))
		for place in 20:
			if random.randf() < 0.85:
				var z := -11.4 + place * 1.2
				add_person(frame * Vector3(side * step * 2.5, top, z), frame * Vector3(-side * 18.0, top, z))


## The circuit's own grandstand by the start line gets its crowd too.
func fill_built_stands() -> void:
	for child in get_parent().get_children():
		if child is MeshInstance3D and child.name.begins_with("Stand"):
			var size: Vector3 = child.mesh.size
			for place in int(size.x / 1.2):
				if random.randf() < 0.85:
					var x := -size.x / 2 + 0.6 + place * 1.2
					var at: Vector3 = child.transform * Vector3(x, size.y / 2, 0)
					var road := race_line.to_global(race_line.curve.get_closest_point(race_line.to_local(at)))
					add_person(at, road)


## Light towers every 130 metres, each with a camera on an arm reaching towards the road.
func add_towers() -> void:
	var number := 0
	for distance in range(20, int(race_line.curve.get_baked_length()), 130):
		var side := 1.0 if number % 2 == 0 else -1.0
		number += 1
		if not is_clear(beside_track(distance, side * 17.0).origin, 16.0):
			side = -side
		var frame := beside_track(distance, side * 17.0)
		if is_clear(frame.origin, 16.0):
			add_tower(frame, side)


func add_tower(frame: Transform3D, side: float) -> void:
	add_metal(frame, Vector3(0, 9, 0), Vector3(0.6, 18, 0.6))
	add_metal(frame, Vector3(-side * 3.0, 17.8, 0), Vector3(6, 0.25, 0.25))
	var lamps := TrackLook.add_box(self, Vector3(0.6, 1.2, 3.6), frame * Vector3(0, 18.6, 0), Color(0.9, 0.95, 1), 3.0)
	lamps.basis = frame.basis

	var camera := Node3D.new()
	camera.name = "TowerCamera"
	camera.position = frame * Vector3(-side * 6.0, 17.3, 0)
	var road := frame * Vector3(-side * 17.0, 0, 0)
	camera.basis = Basis.looking_at(road - camera.position)
	add_child(camera, true)
	TrackLook.add_box(camera, Vector3(0.6, 0.55, 1.1), Vector3.ZERO, Color(0.08, 0.08, 0.1))
	TrackLook.add_box(camera, Vector3(0.3, 0.3, 0.2), Vector3(0, 0, -0.62), Color(0.02, 0.02, 0.03))
	TrackLook.add_box(camera, Vector3(0.24, 0.24, 0.24), Vector3(0.18, 0.38, -0.5), Color(1, 0.05, 0.05), 6.0)

	var light := SpotLight3D.new()
	light.light_color = Color(0.85, 0.9, 1)
	light.light_energy = 4.0
	light.spot_range = 40.0
	light.spot_angle = 45.0
	camera.add_child(light)
