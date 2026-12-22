extends "res://race/spectators.gd"
## The crowd on Kettle Street: people looking in at the shops and people walking the
## pavements, some under umbrellas. They are the same cheap figures as the race crowds, with
## no collision, and they keep off the road and away from every door.

## People stopped at a shopfront: [x, on the north side, how many].
const GROUPS := [
	[-55.0, true, 2], [-41.8, true, 3], [-36.0, true, 2], [11.6, true, 3], [19.0, true, 2],
	[32.0, true, 2], [43.0, true, 3], [49.0, true, 2],
	[-55.0, false, 2], [-50.0, false, 2], [-34.5, false, 3], [-18.5, false, 2], [0.5, false, 2],
	[18.0, false, 3], [35.5, false, 3], [43.0, false, 2], [51.0, false, 2],
]
## Stretches of pavement walked up and down: [west end, east end, z, how many]. They stop
## short of the garage and the noodle stall.
const LANES := [
	[-55.0, -10.0, -1.4, 7], [10.0, 55.0, -1.4, 7], [-55.0, -10.0, 0.3, 4], [10.0, 55.0, 0.3, 4],
	[-55.0, -18.0, 17.3, 5], [-10.0, 55.0, 17.3, 8], [-55.0, -18.0, 18.1, 3], [-10.0, 55.0, 18.1, 4],
]
const COAT_COLORS := [Color(0.1, 0.1, 0.13), Color(0.16, 0.13, 0.1), Color(0.07, 0.14, 0.17), Color(0.2, 0.06, 0.08),
		Color(0.13, 0.15, 0.09), Color(0.3, 0.26, 0.2), Color(0.55, 0.1, 0.35), Color(0.06, 0.35, 0.42)]
const UMBRELLA_COLORS := [Color(0.85, 0.12, 0.45), Color(0.05, 0.55, 0.7), Color(0.75, 0.45, 0.08), Color(0.4, 0.15, 0.65),
		Color(0.07, 0.07, 0.09), Color(0.07, 0.07, 0.09)]
const PAVEMENT := 0.15
## Swings each leg from the hip. The instance data holds where in its step the walker is, and
## 1 while walking or 0 while waiting.
const LEG_SHADER := """
shader_type spatial;

void vertex() {
	float below_hip = max(0.86 - VERTEX.y, 0.0);
	VERTEX.z += sin(TIME * 5.0 + INSTANCE_CUSTOM.x) * sign(VERTEX.x) * below_hip * 0.4 * INSTANCE_CUSTOM.y;
}

void fragment() {
	ALBEDO = COLOR.rgb;
}
"""


class Walker:
	var at: Vector3
	var west: float
	var east: float
	## 1 walking east, -1 walking west.
	var direction: float
	var speed: float
	var height: float
	## This walker's umbrella in the walkers' umbrellas, or -1 without one.
	var umbrella := -1


var walkers: Array[Walker] = []
## The walkers' legs, tops, skin and hair.
var walker_parts: Array[MultiMeshInstance3D]
var walker_umbrellas: MultiMeshInstance3D


func _ready() -> void:
	random.seed = 41
	add_shoppers()
	add_walkers()
	for instance: MultiMeshInstance3D in get_children():
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func add_shoppers() -> void:
	var under_umbrellas: Array[Transform3D] = []
	for group: Array in GROUPS:
		# Facing the shop, a step back from its counter.
		var turn := PI if group[1] else 0.0
		var z := -2.75 if group[1] else 18.8
		for i in int(group[2]):
			var x: float = group[0] + (i - (group[2] - 1) / 2.0) * 0.85 + random.randf_range(-0.15, 0.15)
			var spot := figure(Vector3(x, PAVEMENT, z + random.randf_range(-0.25, 0.25)),
					turn + random.randf_range(-0.7, 0.7), random.randf_range(0.9, 1.08))
			standing.append(spot)
			if random.randf() < 0.3:
				under_umbrellas.append(spot)
	add_people(standing, false, COAT_COLORS, true)
	add_umbrellas(under_umbrellas)


func add_walkers() -> void:
	var spots: Array[Transform3D] = []
	var under_umbrellas: Array[Transform3D] = []
	for lane: Array in LANES:
		for i in int(lane[3]):
			var walker := Walker.new()
			walker.west = lane[0]
			walker.east = lane[1]
			# Spread along the lane, so they don't set off in a bunch.
			walker.at = Vector3(lerpf(lane[0], lane[1], (i + random.randf()) / lane[3]), PAVEMENT, lane[2])
			walker.direction = 1.0 if random.randf() < 0.5 else -1.0
			walker.speed = random.randf_range(0.8, 1.4)
			walker.height = random.randf_range(0.9, 1.08)
			var spot := figure(walker.at, walker.direction * PI / 2.0, walker.height)
			if random.randf() < 0.45:
				walker.umbrella = under_umbrellas.size()
				under_umbrellas.append(spot)
			walkers.append(walker)
			spots.append(spot)
	walker_parts = add_people(spots, false, COAT_COLORS, true)
	walker_umbrellas = add_umbrellas(under_umbrellas)

	var shader := Shader.new()
	shader.code = LEG_SHADER
	var swinging := ShaderMaterial.new()
	swinging.shader = shader
	var legs := walker_parts[0]
	legs.material_override = swinging
	# Custom data can only be turned on while there are no instances.
	var copies := legs.multimesh
	var colors := pick(TROUSER_COLORS, spots.size())
	copies.instance_count = 0
	copies.use_custom_data = true
	copies.instance_count = spots.size()
	for i in spots.size():
		copies.set_instance_transform(i, spots[i])
		copies.set_instance_color(i, colors[i])
		copies.set_instance_custom_data(i, Color(random.randf() * TAU, 0, 0))


## A figure's transform: standing on `at`, turned by `turn` from facing +Z.
func figure(at: Vector3, turn: float, height: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, turn).scaled_local(Vector3(1, height, 1)), at)


## An umbrella held in the right hand over each of the people at `spots`.
func add_umbrellas(spots: Array[Transform3D]) -> MultiMeshInstance3D:
	var mesh := join([
		[tube(0.03, 0.62, 0.22), Vector3(0.12, 2.04, 0.05), 0.0, 1.0],
		[tube(0.012, 0.012, 1.0), Vector3(0.22, 1.45, 0.1), 0.0, 1.0],
	])
	return add_multimesh(mesh, spots, pick(UMBRELLA_COLORS, spots.size()))


func _process(delta: float) -> void:
	# A cutscene's street has no player. Only the people at the shops stay, so that no one
	# stands frozen in front of the camera.
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if not player:
		for instance in walker_parts + [walker_umbrellas]:
			instance.hide()
		set_process(false)
		return
	var legs := walker_parts[0].multimesh
	for i in walkers.size():
		var walker := walkers[i]
		# Stop and wait rather than walk into the player.
		var ahead := (player.global_position.x - walker.at.x) * walker.direction
		var waiting := ahead > 0.0 and ahead < 1.4 and absf(player.global_position.z - walker.at.z) < 0.9
		var custom := legs.get_instance_custom_data(i)
		custom.g = 0.0 if waiting else 1.0
		legs.set_instance_custom_data(i, custom)
		if waiting:
			continue
		walker.at.x += walker.direction * walker.speed * delta
		if walker.at.x > walker.east:
			walker.direction = -1.0
		elif walker.at.x < walker.west:
			walker.direction = 1.0
		var spot := figure(walker.at, walker.direction * PI / 2.0, walker.height)
		for part in walker_parts:
			part.multimesh.set_instance_transform(i, spot)
		if walker.umbrella >= 0:
			walker_umbrellas.multimesh.set_instance_transform(walker.umbrella, spot)
