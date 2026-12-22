extends Node3D
## Crowds behind fences and in grandstands along the track, and tall light towers with
## cameras that watch the race. The crowd is drawn with MultiMeshes, so it costs very little.

@export var race_line: Path3D

const SHIRT_COLORS := [Color(0.85, 0.2, 0.3), Color(0.15, 0.6, 0.85), Color(0.9, 0.65, 0.15), Color(0.5, 0.25, 0.7), Color(0.2, 0.65, 0.35), Color(0.8, 0.8, 0.85), Color(0.2, 0.2, 0.28)]
const SKIN_COLORS := [Color(0.95, 0.76, 0.62), Color(0.85, 0.62, 0.45), Color(0.62, 0.42, 0.28), Color(0.4, 0.26, 0.18)]
const METAL := Color(0.2, 0.2, 0.24)
## How far from the centre line the fences stand. The road's rails are about 10 metres out.
const FENCE_DISTANCE := 12.5
const STAND_LENGTH := 24.0

var random := RandomNumberGenerator.new()
var bodies: Array[Transform3D] = []
var shirts: Array[Color] = []
var heads: Array[Transform3D] = []
var skins: Array[Color] = []
## Fence posts, rails, grandstand steps and tower poles, all stretched copies of one box.
var metalwork: Array[Transform3D] = []


func _ready() -> void:
	random.seed = 7
	add_fence_crowds()
	add_grandstands()
	fill_built_stands()
	add_towers()

	var body := CylinderMesh.new()
	body.top_radius = 0.16
	body.bottom_radius = 0.24
	body.height = 1.25
	body.radial_segments = 6
	body.rings = 1
	add_multimesh(body, bodies, shirts)
	var head := SphereMesh.new()
	head.radius = 0.18
	head.height = 0.36
	head.radial_segments = 6
	head.rings = 3
	add_multimesh(head, heads, skins)
	var colors: Array[Color] = []
	colors.resize(metalwork.size())
	colors.fill(METAL)
	add_multimesh(BoxMesh.new(), metalwork, colors)


func add_multimesh(mesh: PrimitiveMesh, transforms: Array[Transform3D], colors: Array[Color]) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	mesh.material = material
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
	add_child(instance)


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


func add_person(at: Vector3) -> void:
	var height := random.randf_range(0.9, 1.1)
	bodies.append(Transform3D(Basis.from_scale(Vector3(1, height, 1)), at + Vector3.UP * 0.62 * height))
	shirts.append(SHIRT_COLORS[random.randi() % SHIRT_COLORS.size()])
	heads.append(Transform3D(Basis.IDENTITY, at + Vector3.UP * 1.43 * height))
	skins.append(SKIN_COLORS[random.randi() % SKIN_COLORS.size()])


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
							add_person(spot.origin)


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
				add_person(frame * Vector3(side * step * 2.5, top, -11.4 + place * 1.2))


## The circuit's own grandstand by the start line gets its crowd too.
func fill_built_stands() -> void:
	for child in get_parent().get_children():
		if child is MeshInstance3D and child.name.begins_with("Stand"):
			var size: Vector3 = child.mesh.size
			for place in int(size.x / 1.2):
				if random.randf() < 0.85:
					add_person(child.transform * Vector3(-size.x / 2 + 0.6 + place * 1.2, size.y / 2, 0))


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
