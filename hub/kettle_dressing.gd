extends Node3D
const Surfaces := preload("res://materials/surfaces.gd")
## Dresses Kettle Street and Jax's garage on top of hub.tscn.
##
## The Kettle is a whole city underground, built in one giant tunnel: its roof is the
## Kettle's sky, and the city climbs its walls on ledges and runs off down side tunnels.
## Nothing opens on to the Crown. The only ways up are ladders into the Crown's sewers, and
## Helix has sealed every one. Drones fly under the roof, cameras watch from the light
## poles, graffiti covers the walls and the windows are lit.
##
## In the garage: tools on the walls, a cluttered bench, Jax's chemistry corner, furniture,
## a proper roll-up garage door, the steel side door, and oil and grime everywhere.
##
## This runs in the game and in cutscenes that use the street as their set.

const GRAFFITI_FONT := preload("res://assets/fonts/SedgwickAveDisplay-Regular.ttf")
const STREET_LIGHT := preload("res://props/street_light.tscn")
const SMALL_BUILDING := preload("res://assets/city/Building_Small_1.gltf")
const MEDIUM_BUILDING := preload("res://assets/city/Building_Medium_2_001.gltf")
const LARGE_BUILDING := preload("res://assets/city/Building_Large_2.gltf")

const MAGENTA := Color(1, 0.1, 0.55)
const CYAN := Color(0, 0.9, 1)
const AMBER := Color(1, 0.65, 0.2)
const STEEL := Color(0.42, 0.43, 0.45)
const DARK_STEEL := Color(0.12, 0.12, 0.13)
const RUBBER := Color(0.05, 0.05, 0.05)
const WOOD := Color(0.35, 0.24, 0.14)

## The tunnel the Kettle is built in: a whole city underground. Its walls to the north and
## south, its two far ends, and the height of its roof. Kettle Street is one small district.
const TUNNEL_NORTH := -230.0
const TUNNEL_SOUTH := 250.0
const TUNNEL_END := 480.0
const TUNNEL_ROOF := 130.0
## The part of the tunnel floor Kettle Street's own buildings stand on. The rest of the city
## is built around it, out of reach.
const DISTRICT := Rect2(-100.0, -26.0, 200.0, 78.0)
## The two ends of the walkable street.
const STREET_END := 62.0
## Ladders up to the Crown's sewers, each sealed by Helix: [x, z]. The one in the back court
## is close enough to touch.
const LADDERS := [[-7.0, 46.2], [-44.0, -24.0], [12.0, -24.0], [44.0, -24.0], [-50.0, 40.0], [32.0, 40.0]]
## Each drone flies a loop: [middle of the loop, size of the loop, speed, has a searchlight].
const DRONE_PATHS := [
	[Vector3(-40, 22, 8), Vector2(18, 10), 0.35, false],
	[Vector3(10, 28, 8), Vector2(30, 14), 0.22, false],
	[Vector3(45, 18, 8), Vector2(12, 8), 0.5, false],
	[Vector3(-10, 34, 0), Vector2(50, 25), 0.12, false],
	[Vector3(30, 40, 20), Vector2(40, 20), 0.15, false],
	[Vector3(-45, 26, 20), Vector2(14, 12), 0.3, false],
	[Vector3(0, 15, 8), Vector2(26, 5), 0.25, true],
	[Vector3(-30, 17, 10), Vector2(16, 6), 0.3, true],
]
## Light poles along the north sidewalk, on top of the ones in the scene.
const NORTH_POLES := [-38.0, -18.0, 14.0, 34.0, 54.0]
## Graffiti: [where, turn in degrees, words, colour, letter size].
const TAGS := [
	[Vector3(-50, 1.6, -3.96), 0, "KETTLE KIDS", Color(1, 0.2, 0.7), 0.012],
	[Vector3(-36, 1.2, -3.96), 0, "HELIX LIES", Color(0.2, 0.9, 1), 0.01],
	[Vector3(-20, 1.5, -3.96), 0, "WAKE UP", Color(1, 0.9, 0.2), 0.011],
	[Vector3(18, 1.4, -3.96), 0, "FLUX 4 ALL", Color(0.5, 1, 0.3), 0.01],
	[Vector3(31, 1.3, -3.96), 0, "NO CROWN", Color(1, 0.55, 0.15), 0.011],
	[Vector3(45, 1.7, -3.96), 0, "OVERCLOCK\nSEES U", Color(1, 0.15, 0.35), 0.008],
	[Vector3(-5.6, 1.6, -3.76), 0, "JX7", Color(0.2, 0.9, 1), 0.016],
	[Vector3(5.6, 2.4, -3.76), 0, "K-ST", Color(1, 0.2, 0.7), 0.012],
	[Vector3(5.4, 1.1, -3.76), 0, "PIP <3", Color(1, 0.9, 0.2), 0.006],
	[Vector3(-55, 1.5, 19.96), 180, "RISE", Color(1, 0.2, 0.7), 0.014],
	[Vector3(-40, 1.3, 19.96), 180, "GUILD 4EVER", Color(1, 0.7, 0.2), 0.009],
	[Vector3(-8, 1.6, 19.96), 180, "ZERO", Color(0.6, 0.4, 1), 0.013],
	[Vector3(6, 1.2, 19.96), 180, "VOLT", Color(0.5, 1, 0.3), 0.012],
	[Vector3(29, 1.5, 19.96), 180, "WHO\nWATCHES?", Color(0.2, 0.9, 1), 0.009],
	[Vector3(50, 1.3, 19.96), 180, "13", Color(1, 0.2, 0.3), 0.02],
	[Vector3(-61.45, 2.0, 8), 90, "DEAD END", Color(1, 0.9, 0.2), 0.012],
	[Vector3(61.45, 2.0, 8), -90, "THE CROWN\nIS A LIE", Color(1, 0.2, 0.7), 0.01],
	[Vector3(-40, 2.5, 14.68), 180, "ARC", Color(0.2, 0.9, 1), 0.012],
	[Vector3(22, 2.2, 14.68), 180, "777", Color(1, 0.55, 0.15), 0.012],
	[Vector3(-12, 2.0, 14.68), 180, "NO GODS\nNO HELIX", Color(1, 1, 1), 0.006],
	[Vector3(-30, 2.0, 19.73), 180, "SPARK", Color(1, 0.2, 0.7), 0.01],
	[Vector3(-95.9, 22, 8), 90, "THE KETTLE\nREMEMBERS", Color(0.2, 0.9, 1), 0.05],
	[Vector3(95.9, 22, 8), -90, "HELIX OUT", Color(1, 0.2, 0.7), 0.06],
	[Vector3(-9.2, 3.6, 46.7), 180, "UP THERE IS\nTHE CROWN", Color(1, 0.9, 0.2), 0.008],
]

var materials := {}
var drones: Array[Node3D] = []
var blinkers: StandardMaterial3D
var time := 0.0

@onready var hub: Node3D = get_parent()
@onready var garage: Node3D = hub.get_node("Garage")


func _ready() -> void:
	blinkers = paint(Color(1, 0.1, 0.1), 4.0)
	Surfaces.wet_streets(hub.get_node("Street"))
	add_puddles()
	build_tunnel()
	add_wall_detail()
	for ladder: Array in LADDERS:
		add_sealed_ladder(ladder[0], ladder[1])
	for path: Array in DRONE_PATHS:
		add_drone(path[3])
	add_light_pole_cameras()
	light_windows()
	for tag: Array in TAGS:
		add_graffiti(tag[0], tag[1], tag[2], tag[3], tag[4])
	add_garage_door()
	add_garage_windows()
	add_side_door()
	add_bench_clutter()
	add_pegboards()
	add_chemistry_corner()
	add_furniture()
	add_back_room()
	add_loft()
	add_posters()
	add_grime()


func _process(delta: float) -> void:
	time += delta
	for i in drones.size():
		fly(drones[i], DRONE_PATHS[i])
	# The red lights on the cameras and drones pulse together.
	blinkers.emission_energy_multiplier = 1.0 + 4.0 * maxf(sin(time * 3.0), 0.0)


# ---------- The tunnel ----------

func build_tunnel() -> void:
	var rock := Surfaces.TUNNEL_ROCK
	var length := TUNNEL_END * 2.0
	var width := TUNNEL_SOUTH - TUNNEL_NORTH
	var middle_z := (TUNNEL_SOUTH + TUNNEL_NORTH) / 2.0
	# The roof and walls cast no shadows, so the dim light from above still reaches the street.
	shadowless(box(self, Vector3(length + 8, 4, width + 8), Vector3(0, TUNNEL_ROOF + 2, middle_z), rock))
	shadowless(box(self, Vector3(length, TUNNEL_ROOF, 4), Vector3(0, TUNNEL_ROOF / 2.0, TUNNEL_NORTH - 2), rock))
	shadowless(box(self, Vector3(length, TUNNEL_ROOF, 4), Vector3(0, TUNNEL_ROOF / 2.0, TUNNEL_SOUTH + 2), rock))
	for side: float in [-1.0, 1.0]:
		shadowless(box(self, Vector3(4, TUNNEL_ROOF, width + 8), Vector3(side * (TUNNEL_END + 2), TUNNEL_ROOF / 2.0, middle_z), rock))
	# The tunnel floor everywhere outside the street, under the rest of the city.
	shadowless(box(self, Vector3(length, 0.1, width), Vector3(0, -0.1, middle_z), paint(Color(0.07, 0.07, 0.08))))

	# Concrete ribs across the roof, with dim work lights strung under them.
	var lamps: Array[Vector3] = []
	var x := -TUNNEL_END + 30.0
	while x < TUNNEL_END:
		shadowless(box(self, Vector3(4, 6, width), Vector3(x, TUNNEL_ROOF - 3, middle_z), rock))
		var z := TUNNEL_NORTH + 20.0
		while z < TUNNEL_SOUTH:
			lamps.append(Vector3(x, TUNNEL_ROOF - 6.2, z))
			z += 30.0
		x += 60.0
	var strip := BoxMesh.new()
	strip.size = Vector3(0.6, 0.2, 10)
	strip.material = paint(Color(0.75, 0.85, 1.0), 1.5)
	add_many(strip, lamps)

	# Big pipes and cable runs along the roof.
	var pipe := paint(Color(0.18, 0.16, 0.15), 0.0, 0.6)
	for z in [-150.0, -60.0, -2.0, 30.0, 110.0, 190.0]:
		var run := cylinder(self, 1.6, length, Vector3(0, TUNNEL_ROOF - 10, z), pipe)
		run.rotation.z = PI / 2.0
		shadowless(run)

	add_city()
	add_street_ends()
	for mouth: Array in [[Vector3(-TUNNEL_END, 0, 20), 90.0, 40.0], [Vector3(TUNNEL_END, 0, -60), -90.0, 40.0],
			[Vector3(-260, 0, TUNNEL_NORTH), 0.0, 30.0], [Vector3(150, 0, TUNNEL_NORTH), 0.0, 30.0],
			[Vector3(-120, 0, TUNNEL_SOUTH), 180.0, 30.0], [Vector3(300, 0, TUNNEL_SOUTH), 180.0, 30.0]]:
		add_side_tunnel(mouth[0], mouth[1], mouth[2])


## The rest of the Kettle, beyond the street: blocks of flats and workshops on the tunnel
## floor, and more stacked on ledges up the tunnel walls, lit windows fading into the haze.
## None of it can be reached, so it has no collision and is drawn as a few big batches.
func add_city() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 2077
	var looks := [Color(1, 0.75, 0.45), Color(0.6, 0.8, 1), Color(1, 0.4, 0.75)]
	var blocks: Array = [[], [], []]
	# On the floor: one building in each 26 metre plot, taller towards the walls.
	var x := -TUNNEL_END + 15.0
	while x < TUNNEL_END - 10.0:
		var z := TUNNEL_NORTH + 15.0
		while z < TUNNEL_SOUTH - 10.0:
			var plot := Rect2(x - 13, z - 13, 26, 26)
			if not plot.intersects(DISTRICT):
				var toward_wall := minf(absf(z - 10.0) / 240.0, 1.0)
				var height := dice.randf_range(18, 40) + toward_wall * dice.randf_range(10, 50)
				var footprint := Vector2(dice.randf_range(14, 22), dice.randf_range(14, 22))
				blocks[dice.randi() % 3].append(Transform3D(Basis.from_scale(Vector3(footprint.x, height, footprint.y)), Vector3(x, height / 2.0, z)))
			z += 26.0
		x += 26.0
	# Ledges up the long walls, each with its own row of buildings: the city climbs the tunnel.
	var ledge := paint(Color(0.16, 0.16, 0.18))
	for wall_z: float in [TUNNEL_NORTH, TUNNEL_SOUTH]:
		var inward := 1.0 if wall_z < 0 else -1.0
		for tier in 3:
			var top := 32.0 + tier * 28.0
			var depth := 34.0 - tier * 8.0
			shadowless(box(self, Vector3(TUNNEL_END * 2.0, 2.0, depth), Vector3(0, top - 1.0, wall_z + inward * depth / 2.0), ledge))
			var along := -TUNNEL_END + 10.0
			while along < TUNNEL_END - 10.0:
				var size := Vector3(dice.randf_range(10, 18), dice.randf_range(10, 22), dice.randf_range(8, depth - 4))
				var at := Vector3(along, top + size.y / 2.0, wall_z + inward * (size.z / 2.0 + 1.0))
				blocks[dice.randi() % 3].append(Transform3D(Basis.from_scale(size), at))
				along += size.x + dice.randf_range(1, 6)
	for i in 3:
		var mesh := BoxMesh.new()
		mesh.material = window_material(looks[i], i)
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = mesh
		batch.instance_count = blocks[i].size()
		for k in blocks[i].size():
			batch.set_instance_transform(k, blocks[i][k])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = batch
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)


## Dark concrete with rows of windows, some lit in `color`. The windows are laid out in
## the world's own metres, so a stretched box still has windows of the same size.
func window_material(color: Color, seed_number: int) -> StandardMaterial3D:
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_number
	var wall := Image.create(64, 64, false, Image.FORMAT_RGB8)
	var glow := Image.create(64, 64, false, Image.FORMAT_RGB8)
	wall.fill(Color(0.1, 0.1, 0.11))
	glow.fill(Color.BLACK)
	for column in 8:
		for row in 8:
			var lit := dice.randf() < 0.45
			for px in range(column * 8 + 2, column * 8 + 6):
				for py in range(row * 8 + 2, row * 8 + 7):
					wall.set_pixel(px, py, Color(0.04, 0.04, 0.05))
					if lit:
						glow.set_pixel(px, py, Color.WHITE)
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(wall)
	material.emission_enabled = true
	material.emission_texture = ImageTexture.create_from_image(glow)
	material.emission = color
	material.emission_energy_multiplier = 1.6
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	# One copy of the picture is 24 metres: eight windows of three metres each way.
	material.uv1_scale = Vector3.ONE / 24.0
	material.roughness = 0.9
	return material


## Where the walkable street stops at each end: the road carries on past Helix's barrier,
## between more buildings, to a block across the road where the street turns away.
## Invisible walls follow the barrier so nobody walks off into the city.
func add_street_ends() -> void:
	var buildings := hub.get_node("Buildings")
	# Buildings to close the gaps between the last ones on each side and the street's end,
	# and more along the closed-off road beyond it.
	for spot: Array in [[SMALL_BUILDING, Vector3(64.93, 0, -4.3), 0.0], [SMALL_BUILDING, Vector3(-62.73, 0, -4.3), 0.0],
			[MEDIUM_BUILDING, Vector3(55.9, 0, 20.3), PI], [SMALL_BUILDING, Vector3(-67.28, 0, 20.3), PI],
			[LARGE_BUILDING, Vector3(80.5, 0, -4.3), 0.0], [LARGE_BUILDING, Vector3(-83.0, 0, -4.3), 0.0],
			[LARGE_BUILDING, Vector3(74.5, 0, 20.3), PI], [LARGE_BUILDING, Vector3(-82.0, 0, 20.3), PI]]:
		var building: Node3D = spot[0].instantiate()
		building.position = spot[1]
		building.rotation.y = spot[2]
		buildings.add_child(building)
	for side: float in [-1.0, 1.0]:
		# The road carries on out of reach, to a block across the road.
		shadowless(box(self, Vector3(40, 0.1, 24), Vector3(side * 82.0, -0.02, 8), paint(Color(0.1, 0.1, 0.11))))
		shadowless(box(self, Vector3(16, 34, 44), Vector3(side * 104.0, 17, 8), window_material(AMBER, 7)))
		# Rubble and a construction fence past the barrier, so the closed road looks closed.
		var rubble := paint(Color(0.24, 0.22, 0.2))
		var dice := RandomNumberGenerator.new()
		dice.seed = 11 if side < 0 else 17
		for i in 14:
			var chunk := box(self, Vector3(dice.randf_range(0.6, 2.2), dice.randf_range(0.4, 1.4), dice.randf_range(0.6, 2.2)),
					Vector3(side * dice.randf_range(65, 75), 0.3, dice.randf_range(-1, 17)), rubble)
			chunk.rotation = Vector3(dice.randf_range(-0.3, 0.3), dice.randf() * TAU, dice.randf_range(-0.3, 0.3))
		var fence := paint(Color(0.55, 0.57, 0.6, 0.5), 0.0, 0.6)
		shadowless(box(self, Vector3(0.05, 3.0, 26), Vector3(side * 62.1, 7.5, 8), fence))
		for z in range(-5, 22, 3):
			box(self, Vector3(0.1, 3.0, 0.1), Vector3(side * 62.1, 7.5, z), paint(STEEL, 0.0, 0.6))
		# The invisible wall: from the north buildings to the south ones, far above a jump.
		var wall := StaticBody3D.new()
		wall.position = Vector3(side * (STREET_END - 0.6), 15, 8)
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = Vector3(0.4, 30, 36)
		wall.add_child(shape)
		add_child(wall)


## A side tunnel branching off the main one: a dark bore with work lights round its mouth
## and the headlights of traffic far inside. `turn` faces the mouth into the main tunnel.
func add_side_tunnel(at: Vector3, turn: float, size: float) -> void:
	var mouth := Node3D.new()
	mouth.position = at
	mouth.rotation.y = deg_to_rad(turn)
	add_child(mouth)
	shadowless(box(mouth, Vector3(size, size * 0.6, 6), Vector3(0, size * 0.3, 2.9), paint(Color(0.01, 0.01, 0.012))))
	var frame := paint(Color(0.3, 0.3, 0.32))
	shadowless(box(mouth, Vector3(size + 6, 4, 2), Vector3(0, size * 0.6 + 2, 6.5), frame))
	for side: float in [-1.0, 1.0]:
		shadowless(box(mouth, Vector3(3, size * 0.6, 2), Vector3(side * (size / 2.0 + 1.5), size * 0.3, 6.5), frame))
	for i in 9:
		box(mouth, Vector3(0.8, 0.4, 0.4), Vector3(-size / 2.0 + i * size / 8.0, size * 0.6 - 0.3, 7.6), paint(AMBER, 4.0))
	for i in 3:
		sphere(mouth, 0.4, Vector3(-3 + i * 3, 1.2, 4 - i * 0.5), paint(Color(1, 0.95, 0.8), 3.0))


## Draws one mesh at many places in a single batch.
func add_many(mesh: Mesh, spots: Array[Vector3]) -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = spots.size()
	for i in spots.size():
		batch.set_instance_transform(i, Transform3D(Basis.IDENTITY, spots[i]))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = batch
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


## The bottom of the tunnel walls: a wet concrete plinth, a ledge higher up, pipes along
## and up the walls, and vents. The many pipes and vents are each drawn as one mesh.
func add_wall_detail() -> void:
	var length := TUNNEL_END * 2.0
	var pipes: Array[Transform3D] = []
	var vents: Array[Transform3D] = []
	for north: bool in [true, false]:
		var out := 1.0 if north else -1.0
		var wall_z := TUNNEL_NORTH if north else TUNNEL_SOUTH
		shadowless(box(self, Vector3(length, 1.5, 0.6), Vector3(0, 0.75, wall_z + out * 0.3), Surfaces.WET_CONCRETE))
		shadowless(box(self, Vector3(length, 0.6, 0.9), Vector3(0, 18.0, wall_z + out * 0.45), Surfaces.TUNNEL_ROCK))
		for height: float in [7.0, 7.8]:
			var run := cylinder(self, 0.22, length, Vector3(0, height, wall_z + out * 0.5), Surfaces.RUSTY_METAL)
			run.rotation.z = PI / 2.0
			shadowless(run)
		# Between the roof ribs, clear of the ladders.
		var x := -TUNNEL_END + 17.0
		while x < TUNNEL_END:
			if not has_ladder_near(x, north):
				pipes.append(Transform3D(Basis.IDENTITY, Vector3(x, TUNNEL_ROOF / 2.0, wall_z + out * 0.4)))
			if not has_ladder_near(x + 6.0, north):
				vents.append(Transform3D(Basis.IDENTITY, Vector3(x + 6.0, 4.0, wall_z + out * 0.15)))
			x += 24.0
	var pipe := CylinderMesh.new()
	pipe.top_radius = 0.25
	pipe.bottom_radius = 0.25
	pipe.height = TUNNEL_ROOF
	pipe.radial_segments = 12
	add_repeats(pipe, Surfaces.RUSTY_METAL, pipes)
	var vent := BoxMesh.new()
	vent.size = Vector3(2.4, 1.4, 0.3)
	add_repeats(vent, Surfaces.tinted(Surfaces.CORRUGATED_METAL, Color(0.3, 0.3, 0.32)), vents)


func has_ladder_near(x: float, north: bool) -> bool:
	for ladder: Array in LADDERS:
		if (ladder[1] < 0.0) == north and absf(ladder[0] - x) < 2.5:
			return true
	return false


## Water drips through the roof, so the street and pavements are covered in puddles:
## dark, mirror-smooth patches that pick up the neon.
func add_puddles() -> void:
	var water := Color(0.01, 0.01, 0.015)
	var shape := GradientTexture2D.new()
	shape.fill = GradientTexture2D.FILL_RADIAL
	shape.fill_from = Vector2(0.5, 0.5)
	shape.fill_to = Vector2(1.0, 0.5)
	shape.gradient = Gradient.new()
	shape.gradient.set_color(0, water)
	shape.gradient.set_color(1, Color(water, 0.0))
	shape.gradient.add_point(0.7, Color(water, 0.9))
	# Occlusion, roughness and metal: no roughness at all, so the water mirrors the lights.
	var smooth := GradientTexture2D.new()
	smooth.gradient = Gradient.new()
	smooth.gradient.set_color(0, Color(1, 0, 0))
	smooth.gradient.set_color(1, Color(1, 0, 0))
	var dice := RandomNumberGenerator.new()
	dice.seed = 31
	for i in 40:
		var puddle := Decal.new()
		puddle.texture_albedo = shape
		puddle.texture_orm = smooth
		puddle.albedo_mix = 0.6
		var width := dice.randf_range(1.0, 4.0)
		puddle.size = Vector3(width, 0.6, width * dice.randf_range(0.3, 0.8))
		puddle.position = Vector3(dice.randf_range(-62, 62), 0.25, dice.randf_range(-3, 19))
		puddle.rotation.y = dice.randf_range(0, PI)
		add_child(puddle)


## A ladder from the ground to a sewer hatch of the Crown, high in the tunnel roof. Helix
## has sealed both ends: a welded cage with a padlocked chain and warning signs at the
## bottom, and a striped steel plate bolted over the hatch at the top, with a beacon.
func add_sealed_ladder(x: float, z: float) -> void:
	var ladder := Node3D.new()
	ladder.position = Vector3(x, 0, z)
	add_child(ladder)
	var iron := paint(Color(0.3, 0.27, 0.24), 0.0, 0.6)
	for side in [-0.3, 0.3]:
		box(ladder, Vector3(0.06, TUNNEL_ROOF, 0.06), Vector3(side, TUNNEL_ROOF / 2.0, 0), iron)
	# Hundreds of rungs and the safety hoops round them, each drawn as one batch.
	var rung := BoxMesh.new()
	rung.size = Vector3(0.6, 0.04, 0.04)
	rung.material = iron
	var rungs: Array[Vector3] = []
	var y := 0.3
	while y < TUNNEL_ROOF:
		rungs.append(Vector3(x, y, z))
		y += 0.35
	add_many(rung, rungs)
	var hoop := TorusMesh.new()
	hoop.inner_radius = 0.45
	hoop.outer_radius = 0.5
	hoop.material = iron
	var hoops: Array[Vector3] = []
	y = 4.0
	while y < TUNNEL_ROOF:
		hoops.append(Vector3(x, y, z))
		y += 1.5
	add_many(hoop, hoops)

	# The bottom: a steel cage welded round the first three metres, chained and padlocked.
	var stripes := hazard_stripes()
	var bars := paint(Color(0.5, 0.5, 0.52), 0.0, 0.7)
	for i in 7:
		var along := -0.6 + i * 0.2
		box(ladder, Vector3(0.04, 3.0, 0.04), Vector3(along, 1.6, -0.6), bars)
		box(ladder, Vector3(0.04, 3.0, 0.04), Vector3(along, 1.6, 0.6), bars)
		box(ladder, Vector3(0.04, 3.0, 0.04), Vector3(-0.6, 1.6, along), bars)
		box(ladder, Vector3(0.04, 3.0, 0.04), Vector3(0.6, 1.6, along), bars)
	for band_y in [0.4, 1.6, 3.05]:
		box(ladder, Vector3(1.3, 0.1, 1.3), Vector3(0, band_y, 0), stripes)
	add_solid_in(ladder, Vector3(1.3, 3.2, 1.3), Vector3(0, 1.6, 0))
	var chain := paint(Color(0.6, 0.58, 0.5), 0.0, 0.8)
	for i in 6:
		var link := torus(ladder, 0.03, 0.05, Vector3(-0.25 + i * 0.1, 1.2, -0.64), chain)
		link.rotation.x = PI / 2.0 if i % 2 else 0.0
	box(ladder, Vector3(0.12, 0.14, 0.05), Vector3(0.1, 1.05, -0.67), paint(AMBER, 0.0, 0.8))
	for k in 4:
		var turn := k * PI / 2.0
		var facing := Vector3(sin(turn), 0, cos(turn))
		var plate := box(ladder, Vector3(1.1, 0.7, 0.02), facing * 0.64 + Vector3(0, 2.3, 0), paint(Color(0.95, 0.95, 0.9)))
		plate.rotation.y = turn
		var words := sign_text("SEALED\nHELIX CONSTRUCTION\nNO ACCESS TO THE CROWN", Color(0.8, 0.05, 0.3), 0.0035)
		words.position = facing * 0.66 + Vector3(0, 2.3, 0)
		words.rotation.y = turn
		ladder.add_child(words)
	sphere(ladder, 0.12, Vector3(0, 3.25, 0), paint(AMBER, 4.0))
	var low_glow := OmniLight3D.new()
	low_glow.light_color = AMBER
	low_glow.light_energy = 1.5
	low_glow.omni_range = 6.0
	low_glow.position = Vector3(0, 3.4, 0)
	ladder.add_child(low_glow)

	# The top: the sewer hatch in the roof, closed with a bolted plate and a flashing beacon.
	var hatch := Node3D.new()
	hatch.position = Vector3(0, TUNNEL_ROOF - 0.3, 0)
	ladder.add_child(hatch)
	cylinder(hatch, 1.6, 0.3, Vector3.ZERO, paint(DARK_STEEL, 0.0, 0.7))
	cylinder(hatch, 1.4, 0.32, Vector3.ZERO, stripes)
	for i in 10:
		var angle := i * TAU / 10.0
		cylinder(hatch, 0.08, 0.36, Vector3(cos(angle) * 1.5, 0, sin(angle) * 1.5), paint(STEEL, 0.0, 0.9))
	for angle in [0.6, -0.6]:
		var plank := box(hatch, Vector3(3.6, 0.2, 0.5), Vector3(0, -0.3, 0), stripes)
		plank.rotation.y = angle
	sphere(hatch, 0.35, Vector3(0, -0.6, 0), blinkers)
	var beacon := OmniLight3D.new()
	beacon.light_color = AMBER
	beacon.light_energy = 6.0
	beacon.omni_range = 18.0
	beacon.position = Vector3(0, -1.5, 0)
	hatch.add_child(beacon)


# ---------- Drones and cameras ----------

## A small quadcopter with blinking lights. Some carry a searchlight that sweeps the street.
func add_drone(searchlight: bool) -> void:
	var drone := Node3D.new()
	add_child(drone)
	drones.append(drone)
	var shell := paint(Color(0.1, 0.1, 0.12), 0.0, 0.7)
	box(drone, Vector3(0.6, 0.18, 0.8), Vector3.ZERO, shell)
	box(drone, Vector3(0.62, 0.03, 0.3), Vector3(0, 0.1, 0), paint(MAGENTA, 2.0))
	for corner in [Vector3(-0.55, 0, -0.55), Vector3(0.55, 0, -0.55), Vector3(-0.55, 0, 0.55), Vector3(0.55, 0, 0.55)]:
		var arm := box(drone, Vector3(0.06, 0.05, 0.8), corner / 2.0, shell)
		arm.rotation.y = atan2(corner.x, corner.z)
		cylinder(drone, 0.3, 0.02, corner + Vector3(0, 0.08, 0), paint(Color(0.5, 0.5, 0.55, 0.35)))
	sphere(drone, 0.06, Vector3(0, -0.1, -0.42), blinkers)
	sphere(drone, 0.05, Vector3(0, 0.05, 0.42), paint(Color.WHITE, 3.0))
	if searchlight:
		var beam := SpotLight3D.new()
		beam.light_color = Color(0.85, 0.9, 1)
		beam.light_energy = 5.0
		beam.spot_range = 30.0
		beam.spot_angle = 11.0
		beam.rotation.x = -1.2
		beam.position = Vector3(0, -0.15, -0.2)
		drone.add_child(beam)


func fly(drone: Node3D, path: Array) -> void:
	var middle: Vector3 = path[0]
	var size: Vector2 = path[1]
	var speed: float = path[2]
	var angle := time * speed + middle.x
	drone.position = middle + Vector3(cos(angle) * size.x, sin(time * 0.7 + middle.z) * 1.2, sin(angle) * size.y)
	# Face along the loop. Things in the game face -Z.
	var heading := Vector3(-sin(angle) * size.x, 0, cos(angle) * size.y)
	drone.rotation.y = atan2(-heading.x, -heading.z)
	drone.rotation.z = 0.15


## A Helix camera on every light pole, red light blinking, and a few more poles.
func add_light_pole_cameras() -> void:
	var poles: Array[Node3D] = []
	for child in hub.get_children():
		if child.name.begins_with("StreetLight"):
			poles.append(child)
	for x: float in NORTH_POLES:
		var pole: Node3D = STREET_LIGHT.instantiate()
		pole.position = Vector3(x, 0.15, 0.5)
		add_child(pole)
		poles.append(pole)
	for i in poles.size():
		var camera := Node3D.new()
		camera.position = Vector3(0, 5.3, 0.15)
		camera.rotation.x = 0.35
		poles[i].add_child(camera)
		box(camera, Vector3(0.08, 0.08, 0.3), Vector3(0, 0.12, -0.05), paint(DARK_STEEL))
		box(camera, Vector3(0.24, 0.22, 0.46), Vector3(0, 0, 0.22), paint(Color(0.85, 0.85, 0.82)))
		box(camera, Vector3(0.28, 0.03, 0.52), Vector3(0, 0.13, 0.24), paint(DARK_STEEL))
		var lens := cylinder(camera, 0.07, 0.04, Vector3(0, 0, 0.46), paint(Color(0.02, 0.02, 0.03)))
		lens.rotation.x = PI / 2.0
		sphere(camera, 0.025, Vector3(0.08, -0.07, 0.46), blinkers)
		# Named so cutscenes keep it lit in a blackout, like the other Helix cameras.
		var glow := OmniLight3D.new()
		glow.name = "CameraGlowPole%d" % (i + 1)
		glow.light_color = Color(1, 0.1, 0.1)
		glow.light_energy = 0.8
		glow.omni_range = 2.0
		glow.position = Vector3(0, 0, 0.6)
		camera.add_child(glow)


# ---------- Windows and graffiti ----------

## The street's buildings have painted rooms behind their windows. Light some of them up,
## each block of windows in its own colour, and leave others dark.
func light_windows() -> void:
	var looks := [Color(1, 0.75, 0.45), Color(0.6, 0.8, 1), Color(1, 0.35, 0.75), Color(0.4, 1, 0.7), Color.BLACK]
	var dice := RandomNumberGenerator.new()
	dice.seed = 114
	for part: MeshInstance3D in hub.get_node("Buildings").find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			var original := part.mesh.surface_get_material(surface) as StandardMaterial3D
			if not original or not original.resource_name.begins_with("MI_FakeInterior"):
				continue
			var lit := original.duplicate() as StandardMaterial3D
			var color: Color = looks[dice.randi() % looks.size()]
			lit.emission_enabled = color != Color.BLACK
			lit.emission_texture = original.albedo_texture
			lit.emission = color
			lit.emission_energy_multiplier = dice.randf_range(0.8, 2.2)
			part.set_surface_override_material(surface, lit)


## Spray paint on a wall. Graffiti is painted on, so it is a little crooked.
func add_graffiti(at: Vector3, turn: float, words: String, color: Color, letter_size: float) -> void:
	var tag := Label3D.new()
	tag.text = words
	tag.font = GRAFFITI_FONT
	tag.font_size = 96
	tag.pixel_size = letter_size
	tag.modulate = color * Color(0.85, 0.85, 0.85)
	tag.outline_modulate = color.darkened(0.75)
	tag.outline_size = 22
	tag.double_sided = false
	tag.position = at
	tag.rotation = Vector3(0, deg_to_rad(turn), sin(at.x * 3.1) * 0.12)
	add_child(tag)


# ---------- The garage door and windows ----------

## The roll-up shutter, mostly rolled up: guide rails, the drum housing, the bottom of the
## ribbed steel curtain, its handles and hazard stripe, and the keypad lock by the door.
func add_garage_door() -> void:
	var door := Node3D.new()
	door.name = "GarageDoor"
	door.position = Vector3(0, 0, -3.72)
	garage.add_child(door)
	var steel := paint(STEEL, 0.0, 0.6)
	var dark := paint(Color(0.2, 0.21, 0.22), 0.0, 0.6)
	for side: float in [-1.0, 1.0]:
		box(door, Vector3(0.14, 4.2, 0.16), Vector3(side * 3.07, 2.1, 0), dark)
	box(door, Vector3(6.5, 0.75, 0.7), Vector3(0, 3.92, 0.2), dark)
	# The curtain's slats, each a little dented, down to the bottom bar.
	var bottom := 2.9
	var y := 3.55
	while y > bottom:
		var slat := box(door, Vector3(6.0, 0.17, 0.05), Vector3(0, y, 0.0), steel)
		slat.rotation.x = sin(y * 13.0) * 0.04
		box(door, Vector3(6.0, 0.02, 0.06), Vector3(0, y - 0.09, 0.0), dark)
		y -= 0.19
	box(door, Vector3(6.0, 0.1, 0.09), Vector3(0, bottom - 0.05, 0.0), hazard_stripes())
	box(door, Vector3(6.0, 0.04, 0.1), Vector3(0, bottom - 0.12, 0.0), paint(RUBBER))
	for x in [-1.5, 1.5]:
		box(door, Vector3(0.3, 0.05, 0.08), Vector3(x, bottom + 0.1, 0.06), paint(DARK_STEEL, 0.0, 0.8))
	# Keypad lock on the wall to the right of the door.
	var keypad := Node3D.new()
	keypad.position = Vector3(3.6, 1.45, -0.05)
	door.add_child(keypad)
	box(keypad, Vector3(0.2, 0.3, 0.05), Vector3.ZERO, paint(Color(0.15, 0.15, 0.16), 0.0, 0.5))
	for row in 4:
		for column in 3:
			box(keypad, Vector3(0.035, 0.035, 0.02), Vector3(-0.05 + column * 0.05, 0.06 - row * 0.05, 0.03), paint(Color(0.6, 0.6, 0.6)))
	box(keypad, Vector3(0.12, 0.03, 0.02), Vector3(0, 0.12, 0.03), paint(Color(0.2, 1, 0.4), 2.0))


## A row of grimy windows over the shutter, and the flat's windows above that.
func add_garage_windows() -> void:
	var grimy := paint(Color(0.35, 0.32, 0.22), 0.5)
	var frame := paint(Color(0.1, 0.1, 0.1))
	for x in [-2.4, -1.2, 0.0, 1.2, 2.4]:
		box(garage, Vector3(1.0, 0.6, 0.04), Vector3(x, 4.85, -3.79), frame)
		box(garage, Vector3(0.9, 0.5, 0.04), Vector3(x, 4.85, -3.77), grimy)
		box(garage, Vector3(0.03, 0.5, 0.05), Vector3(x, 4.85, -3.76), frame)
	var looks := [Color(1, 0.7, 0.4), Color(0.05, 0.05, 0.06), Color(0.5, 0.75, 1), Color(1, 0.7, 0.4)]
	for i in 4:
		var x := -6.0 + i * 4.0
		box(garage, Vector3(1.5, 1.7, 0.05), Vector3(x, 8.0, -3.74), frame)
		box(garage, Vector3(1.3, 1.5, 0.05), Vector3(x, 8.0, -3.72), paint(looks[i], 0.9 if i != 1 else 0.0))
		box(garage, Vector3(1.6, 0.08, 0.2), Vector3(x, 7.12, -3.68), paint(Color(0.3, 0.3, 0.3)))
		box(garage, Vector3(0.04, 1.5, 0.06), Vector3(x, 8.0, -3.7), frame)
		box(garage, Vector3(1.3, 0.04, 0.06), Vector3(x, 8.0, -3.7), frame)


## The heavy steel side door to the alley. The scene's SideDoor node is its hinge, which
## cutscenes turn; the door can also swing open and shut on its own hinge in the game.
func add_side_door() -> void:
	var door := Door.new()
	door.name = "Door"
	door.size = Vector2(1.2, 2.3)
	door.color = Color(0.3, 0.32, 0.33)
	door.steel = true
	door.has_frame = false
	door.swing = 100.0
	door.position = Vector3(0, 0, 0.6)
	door.rotation.y = -PI / 2.0
	garage.get_node("SideDoor").add_child(door)
	var frame := Door.make_frame(Vector2(1.2, 2.3), DARK_STEEL, false)
	frame.position = Vector3(-7.78, 0, -15.0)
	frame.rotation.y = -PI / 2.0
	garage.add_child(frame)


# ---------- The workbench and tool walls ----------

## The bench: a vice, a soldering station, an oscilloscope, multimeters, wire, parts boxes,
## mugs and tools lying about. The bench top is at y 1.0, with its front edge at x 6.8.
func add_bench_clutter() -> void:
	box(garage, Vector3(0.95, 0.03, 4.05), Vector3(7.25, 1.015, -11), paint(Color(0.3, 0.3, 0.3), 0.0, 0.5))
	var top := 1.03
	# Vice, bolted to the front corner.
	var vice := Node3D.new()
	vice.position = Vector3(6.95, top, -12.5)
	garage.add_child(vice)
	var blue := paint(Color(0.15, 0.25, 0.4), 0.0, 0.4)
	box(vice, Vector3(0.2, 0.06, 0.14), Vector3(0, 0.03, 0), blue)
	box(vice, Vector3(0.06, 0.12, 0.16), Vector3(0.06, 0.12, 0), blue)
	box(vice, Vector3(0.06, 0.12, 0.16), Vector3(-0.04, 0.12, 0), blue)
	var screw := cylinder(vice, 0.012, 0.3, Vector3(-0.15, 0.12, 0), paint(STEEL, 0.0, 0.8))
	screw.rotation.z = PI / 2.0
	# Soldering station with its iron in the holder.
	box(garage, Vector3(0.18, 0.1, 0.16), Vector3(7.4, top + 0.05, -12.05), paint(Color(0.2, 0.2, 0.22)))
	box(garage, Vector3(0.01, 0.03, 0.08), Vector3(7.31, top + 0.07, -12.05), paint(Color(1, 0.2, 0.1), 3.0))
	torus(garage, 0.025, 0.035, Vector3(7.25, top + 0.12, -11.85), paint(STEEL, 0.0, 0.8)).rotation.z = 0.8
	var iron := cylinder(garage, 0.01, 0.2, Vector3(7.2, top + 0.13, -11.8), paint(Color(0.9, 0.4, 0.1)))
	iron.rotation.z = 0.8
	# Oscilloscope, its green trace facing the room.
	box(garage, Vector3(0.3, 0.22, 0.36), Vector3(7.45, top + 0.11, -11.35), paint(Color(0.55, 0.55, 0.5)))
	box(garage, Vector3(0.01, 0.13, 0.18), Vector3(7.29, top + 0.13, -11.39), paint(Color(0.05, 0.3, 0.1), 1.0))
	var trace := sign_text("~~~~", Color(0.3, 1, 0.4), 0.0025)
	trace.position = Vector3(7.28, top + 0.13, -11.39)
	trace.rotation.y = -PI / 2.0
	garage.add_child(trace)
	for i in 4:
		cylinder(garage, 0.012, 0.02, Vector3(7.29, top + 0.06, -11.24 - i * 0.04), paint(Color.BLACK)).rotation.z = PI / 2.0
	# Multimeters.
	for spot in [Vector3(6.95, top, -11.7), Vector3(6.92, top, -9.72)]:
		box(garage, Vector3(0.09, 0.03, 0.16), spot + Vector3(0, 0.015, 0), paint(Color(0.95, 0.75, 0.1)))
		box(garage, Vector3(0.06, 0.005, 0.05), spot + Vector3(0, 0.032, -0.04), paint(Color(0.6, 0.7, 0.6), 0.6))
	# Coils of wire, parts trays and mugs.
	torus(garage, 0.05, 0.09, Vector3(7.0, top + 0.02, -12.05), paint(Color(0.7, 0.1, 0.1)))
	torus(garage, 0.04, 0.07, Vector3(7.55, top + 0.02, -9.7), paint(Color(0.75, 0.45, 0.2), 0.0, 0.8))
	for spot in [Vector3(6.97, top, -10.62), Vector3(7.5, top, -10.75)]:
		box(garage, Vector3(0.22, 0.05, 0.15), spot + Vector3(0, 0.025, 0), paint(Color(0.2, 0.4, 0.7)))
		for i in 5:
			box(garage, Vector3(0.03, 0.02, 0.03), spot + Vector3(-0.08 + i * 0.04, 0.05, sin(i * 2.0) * 0.04), paint(Color(0.7, 0.6, 0.3), 0.0, 0.8))
	for spot in [Vector3(6.9, top, -11.15), Vector3(7.45, top, -12.6)]:
		cylinder(garage, 0.04, 0.1, spot + Vector3(0, 0.05, 0), paint(Color(0.85, 0.85, 0.8)))
		torus(garage, 0.02, 0.028, spot + Vector3(0, 0.05, 0.045), paint(Color(0.85, 0.85, 0.8))).rotation.x = PI / 2.0
	# Tools put down wherever.
	var flat := Vector3(-PI / 2.0, 0, 0)
	place(spanner(0.22), Vector3(6.88, top + 0.01, -10.95), flat + Vector3(0, 0.3, 0))
	place(screwdriver(Color(0.9, 0.2, 0.1)), Vector3(7.05, top + 0.02, -9.95), flat + Vector3(0, 1.2, 0))
	place(hammer(), Vector3(7.5, top + 0.02, -12.4), flat + Vector3(0, -0.4, 0))
	place(pliers(), Vector3(7.05, top + 0.01, -11.45), flat)


## Pegboards on the walls, crammed with spanners, pliers, hammers, saws, cable reels and
## hand-written notes: over the bench on the east wall, and the old tool wall on the west.
func add_pegboards() -> void:
	var board := pegboard_material()
	var over_bench := box(garage, Vector3(0.02, 1.0, 4.0), Vector3(7.79, 1.6, -11), board)
	over_bench.name = "BenchPegboard"
	garage.get_node("ToolBoard").material_override = board
	hang_tools(7.76, -PI / 2.0, -12.85, 1.15, 1.0, 4.0)
	hang_tools(-7.62, PI / 2.0, -12.8, 0.85, 1.9, 3.8)


## Hangs a wall's worth of tools along a pegboard, from `z_start` along +Z.
func hang_tools(wall_x: float, turn: float, z_start: float, bottom: float, height: float, length: float) -> void:
	var colors := [Color(0.9, 0.2, 0.1), Color(0.1, 0.4, 0.9), Color(0.95, 0.75, 0.1), Color(0.1, 0.1, 0.1)]
	var z := z_start
	var i := 0
	while z < z_start + length - 0.1:
		var top := bottom + height - 0.15
		var tool: Node3D
		match i % 8:
			0:
				# A row of spanners, smallest to biggest.
				for k in 5:
					place(spanner(0.12 + k * 0.03), Vector3(wall_x, top - 0.1, z + k * 0.05), Vector3(0, turn, 0))
				z += 0.25
			1:
				tool = pliers()
			2:
				tool = hammer()
			3:
				tool = saw()
				z += 0.15
			4:
				tool = cable_reel(colors[i % colors.size()])
				z += 0.1
			5:
				for k in 4:
					place(screwdriver(colors[k]), Vector3(wall_x, top - 0.05, z + k * 0.04), Vector3(0, turn, 0))
				z += 0.12
			6:
				tool = note(["FLUX 3:1 ??", "TEMP < 40!", "CORE #41", "ASK MARR", "DON'T TOUCH\n- ROOK"][i % 5])
			7:
				tool = spanner(0.35)
		if tool:
			place(tool, Vector3(wall_x, top - 0.25 if i % 8 != 6 else bottom + 0.3, z), Vector3(0, turn, 0))
		z += 0.22
		i += 1


# ---------- Jax's chemistry corner ----------

## A scavenged fume hood over a steel table: beakers and flasks of coloured Flux, a Bunsen
## burner, test tubes, a scale and a cracked spectrometer. Against the back wall.
func add_chemistry_corner() -> void:
	var lab := Node3D.new()
	lab.name = "ChemistryCorner"
	lab.position = Vector3(-0.4, 0.3, -17.43)
	garage.add_child(lab)
	var steel := paint(Color(0.55, 0.56, 0.58), 0.0, 0.7)
	# Table, with a solid body so Jax can't walk through it.
	var table := StaticBody3D.new()
	lab.add_child(table)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(2.0, 0.9, 0.7)
	shape.position.y = 0.45
	table.add_child(shape)
	box(lab, Vector3(2.0, 0.04, 0.7), Vector3(0, 0.88, 0), steel)
	box(lab, Vector3(1.9, 0.03, 0.6), Vector3(0, 0.3, 0), steel)
	for x in [-0.95, 0.95]:
		for z in [-0.3, 0.3]:
			box(lab, Vector3(0.04, 0.88, 0.04), Vector3(x, 0.44, z), steel)
	# The fume hood: canopy, glass sash, side panels, a duct into the ceiling and a strip light.
	box(lab, Vector3(2.0, 0.5, 0.72), Vector3(0, 2.35, 0), paint(Color(0.7, 0.72, 0.7), 0.0, 0.3))
	box(lab, Vector3(1.9, 0.04, 0.3), Vector3(0, 2.08, 0.1), paint(Color(0.8, 1, 0.95), 2.0))
	box(lab, Vector3(2.0, 0.75, 0.01), Vector3(0, 1.72, 0.36), paint(Color(0.6, 0.8, 0.8, 0.25)))
	for x in [-1.0, 1.0]:
		box(lab, Vector3(0.03, 1.4, 0.72), Vector3(x, 1.6, 0), paint(Color(0.6, 0.8, 0.8, 0.3)))
	cylinder(lab, 0.16, 2.6, Vector3(0, 3.9, -0.1), paint(Color(0.5, 0.5, 0.52), 0.0, 0.7))
	var light := OmniLight3D.new()
	light.name = "LabLight"
	light.light_color = Color(0.6, 1, 0.9)
	light.light_energy = 1.2
	light.omni_range = 3.0
	light.position = Vector3(0, 1.8, 0.3)
	lab.add_child(light)

	var top := 0.9
	var glass := paint(Color(0.8, 0.9, 1, 0.3))
	# Beakers and flasks of Flux in three colours.
	var flux := [CYAN, MAGENTA, AMBER, Color(0.5, 1, 0.3)]
	for i in 4:
		var at := Vector3(-0.8 + i * 0.16, top, 0.12 - (i % 2) * 0.14)
		cylinder(lab, 0.05, 0.14, at + Vector3(0, 0.07, 0), glass)
		cylinder(lab, 0.045, 0.07, at + Vector3(0, 0.04, 0), paint(flux[i], 1.5))
	for i in 2:
		var at := Vector3(-0.15 + i * 0.22, top, -0.15)
		cone(lab, 0.08, 0.02, 0.18, at + Vector3(0, 0.09, 0), glass)
		cone(lab, 0.07, 0.03, 0.08, at + Vector3(0, 0.04, 0), paint(flux[i + 1], 1.5))
		cylinder(lab, 0.02, 0.08, at + Vector3(0, 0.21, 0), glass)
	# Bunsen burner under a round flask on a ring stand.
	var burner := Vector3(0.35, top, 0.05)
	cylinder(lab, 0.04, 0.02, burner + Vector3(0, 0.01, 0), paint(DARK_STEEL))
	cylinder(lab, 0.015, 0.12, burner + Vector3(0, 0.07, 0), paint(STEEL, 0.0, 0.8))
	cone(lab, 0.0, 0.018, 0.07, burner + Vector3(0, 0.165, 0), paint(Color(0.3, 0.5, 1, 0.7), 3.0))
	cylinder(lab, 0.008, 0.45, burner + Vector3(0.12, 0.22, 0), paint(STEEL, 0.0, 0.8))
	torus(lab, 0.06, 0.07, burner + Vector3(0, 0.25, 0), paint(STEEL, 0.0, 0.8))
	sphere(lab, 0.07, burner + Vector3(0, 0.32, 0), glass)
	sphere(lab, 0.055, burner + Vector3(0, 0.31, 0), paint(CYAN, 2.5))
	# Test tube rack.
	box(lab, Vector3(0.3, 0.06, 0.07), Vector3(0.75, top + 0.05, 0.15), paint(WOOD))
	for i in 6:
		cylinder(lab, 0.012, 0.13, Vector3(0.65 + i * 0.04, top + 0.09, 0.15), paint(flux[i % flux.size()], 2.0))
	# Scale, and the cracked spectrometer with its colour bands.
	box(lab, Vector3(0.18, 0.04, 0.18), Vector3(0.75, top + 0.02, -0.15), paint(Color(0.85, 0.85, 0.85)))
	box(lab, Vector3(0.06, 0.02, 0.005), Vector3(0.75, top + 0.03, -0.06), paint(Color(0.3, 1, 0.5), 1.5))
	box(lab, Vector3(0.4, 0.25, 0.25), Vector3(-0.55, top + 0.125, -0.18), paint(Color(0.25, 0.27, 0.3)))
	var bands := [Color(0.6, 0, 1), Color(0, 0.4, 1), CYAN, Color(0.3, 1, 0.3), Color(1, 0.9, 0), AMBER, Color(1, 0.1, 0.1)]
	for i in bands.size():
		box(lab, Vector3(0.04, 0.1, 0.005), Vector3(-0.67 + i * 0.04, top + 0.15, -0.054), paint(bands[i], 1.2))
	var crack := box(lab, Vector3(0.3, 0.004, 0.006), Vector3(-0.55, top + 0.16, -0.05), paint(Color(0.9, 0.9, 0.9)))
	crack.rotation.z = 0.5
	# Gas bottles on the floor either side.
	for spot in [Vector3(1.25, 0, -0.1), Vector3(-1.3, 0, -0.12)]:
		cylinder(lab, 0.11, 1.15, spot + Vector3(0, 0.575, 0), paint(Color(0.2, 0.35, 0.25) if spot.x > 0 else Color(0.5, 0.1, 0.1), 0.0, 0.4))
		sphere(lab, 0.11, spot + Vector3(0, 1.15, 0), paint(Color(0.2, 0.35, 0.25) if spot.x > 0 else Color(0.5, 0.1, 0.1), 0.0, 0.4))
		cylinder(lab, 0.03, 0.1, spot + Vector3(0, 1.28, 0), paint(Color(0.75, 0.6, 0.3), 0.0, 0.9))
	# A chair pulled up to it.
	var chair := Furniture.make("chair", 0.9, Color(0.5, 0.45, 0.4))
	chair.position = Vector3(0.1, 0, 0.95)
	chair.rotation.y = 0.2
	lab.add_child(chair)


# ---------- The back room ----------

## The back room, through the door in the middle of the garage's back wall, under the
## loft. To a customer it's a storeroom door. Inside: the Mark One suit in its gantry,
## racks of suit parts, a bench, crates, pipes and room to move. The inside runs from
## x -5.6 to 7.8 and z -28 to -18.2, with the floor at 0.3 and the ceiling at 4.8.
func add_back_room() -> void:
	var walls: Material = garage.get_node("BackWall/Mesh").mesh.material
	var floor_material: Material = garage.get_node("Floor/Mesh").mesh.material
	solid_box(Vector3(14.2, 0.3, 10.2), Vector3(1.1, 0.15, -23.3), floor_material)
	solid_box(Vector3(14.2, 0.3, 10.2), Vector3(1.1, 4.95, -23.3), walls)
	solid_box(Vector3(0.4, 5.1, 10.2), Vector3(-5.8, 2.55, -23.3), walls)
	solid_box(Vector3(0.4, 5.1, 10.2), Vector3(8.0, 2.55, -23.3), walls)
	solid_box(Vector3(14.2, 5.1, 0.4), Vector3(1.1, 2.55, -28.2), walls)

	# The door: plain grey, like a cupboard. [E] opens and closes it from either side.
	var door := Door.new()
	door.name = "BackRoomDoor"
	door.size = Vector2(1.2, 2.3)
	door.color = Color(0.36, 0.36, 0.35)
	door.has_frame = false
	door.swing = 95.0
	door.position = Vector3(2.6, 0.3, -18.0)
	garage.add_child(door)
	var frame := Door.make_frame(Vector2(1.2, 2.3), Color(0.2, 0.2, 0.2), false)
	frame.position = door.position
	garage.add_child(frame)
	var stencil := sign_text("STORE", Color(0.75, 0.75, 0.7), 0.0035)
	stencil.position = Vector3(2.6, 2.2, -17.74)
	garage.add_child(stencil)
	var handle := Interactable.new()
	handle.name = "BackRoomDoorHandle"
	handle.prompt = "Open the back room"
	handle.collision_layer = 8
	handle.collision_mask = 0
	handle.monitoring = false
	var reach := CollisionShape3D.new()
	reach.shape = SphereShape3D.new()
	reach.shape.radius = 0.9
	handle.add_child(reach)
	handle.position = Vector3(2.6, 1.0, -18.0)
	handle.interacted.connect(func() -> void:
		door.toggle()
		handle.prompt = "Close the back room door" if door.is_open else "Open the back room")
	garage.add_child(handle)

	# Strip lights, and a cyan work light on the suit.
	for x in [-1.4, 4.4]:
		box(garage, Vector3(2.6, 0.08, 0.35), Vector3(x, 4.75, -23.1), paint(Color(0.9, 0.95, 1), 2.5))
		var light := OmniLight3D.new()
		light.name = "BackRoomLight"
		light.light_color = Color(1, 0.85, 0.6)
		light.light_energy = 1.6
		light.omni_range = 8.0
		light.position = Vector3(x, 4.3, -23.1)
		garage.add_child(light)
	var suit_light := OmniLight3D.new()
	suit_light.name = "SuitBayLight"
	suit_light.light_color = CYAN
	suit_light.light_energy = 1.2
	suit_light.omni_range = 4.0
	suit_light.position = Vector3(4.6, 3.2, -26.4)
	garage.add_child(suit_light)

	add_suit_gantry()
	add_suit_racks()
	add_back_room_bench()
	# Crates in a corner, pipes along the ceiling, and a mat where Jax tries the suit out.
	for spot in [Vector3(-4.9, 0.3, -27.4), Vector3(-4.2, 0.3, -27.4), Vector3(-4.55, 0.9, -27.4), Vector3(-4.9, 0.3, -26.7)]:
		crate(spot)
	add_solid(Vector3(1.4, 1.5, 1.4), Vector3(-4.55, 1.05, -27.0))
	for run: Array in [[4.55, -27.75, 0.1, Color(0.7, 0.42, 0.25)], [4.3, -27.8, 0.07, Color(0.3, 0.28, 0.26)], [4.5, -18.45, 0.12, Color(0.3, 0.28, 0.26)]]:
		var pipe := cylinder(garage, run[2], 13.2, Vector3(1.1, run[0], run[1]), paint(run[3], 0.0, 0.7))
		pipe.rotation.z = PI / 2.0
	box(garage, Vector3(0.6, 0.5, 9.6), Vector3(-3.6, 4.5, -23.2), paint(Color(0.5, 0.52, 0.55), 0.0, 0.6))
	box(garage, Vector3(6.0, 0.02, 4.4), Vector3(0.6, 0.31, -23.0), paint(Color(0.08, 0.08, 0.09)))
	for z in [-25.15, -20.85]:
		box(garage, Vector3(6.0, 0.022, 0.08), Vector3(0.6, 0.31, z), paint(AMBER))
	var rule := note("NO SUIT TESTS\nWHEN I'M EATING\n- ROOK")
	rule.scale = Vector3.ONE * 3.0
	place(rule, Vector3(1.0, 1.6, -18.22), Vector3(0, PI, 0.05))


## The Mark One stands in a steel gantry against the far wall, inside a painted bay, with a
## chain hoist over it.
func add_suit_gantry() -> void:
	var steel := paint(Color(0.85, 0.65, 0.1), 0.0, 0.4)
	for x in [3.5, 5.7]:
		box(garage, Vector3(0.15, 3.4, 0.15), Vector3(x, 2.0, -27.7), steel)
		box(garage, Vector3(0.15, 0.15, 1.2), Vector3(x, 0.38, -27.2), steel)
		add_solid(Vector3(0.2, 3.4, 0.2), Vector3(x, 2.0, -27.7))
	box(garage, Vector3(2.4, 0.2, 0.2), Vector3(4.6, 3.75, -27.7), steel)
	box(garage, Vector3(0.3, 0.25, 0.3), Vector3(4.6, 3.55, -27.5), paint(DARK_STEEL, 0.0, 0.6))
	var chain := paint(Color(0.6, 0.58, 0.5), 0.0, 0.8)
	for i in 8:
		var link := torus(garage, 0.02, 0.035, Vector3(4.6, 3.35 - i * 0.07, -27.5), chain)
		link.rotation.x = PI / 2.0 if i % 2 else 0.0
	for x in [3.35, 5.85]:
		box(garage, Vector3(0.08, 0.02, 1.9), Vector3(x, 0.31, -27.0), paint(AMBER))
	box(garage, Vector3(2.58, 0.02, 0.08), Vector3(4.6, 0.31, -26.05), paint(AMBER))


## Racks of spare suit parts along the west wall: helmets, gauntlets, chest plates and servos.
func add_suit_racks() -> void:
	var steel := paint(Color(0.35, 0.36, 0.38), 0.0, 0.6)
	var plate := paint(Color(0.55, 0.57, 0.6), 0.0, 0.5)
	var carbon := paint(Color(0.12, 0.12, 0.13), 0.0, 0.3)
	for rack_z in [-26.6, -23.4]:
		for corner in [Vector2(-5.5, -1.1), Vector2(-4.95, -1.1), Vector2(-5.5, 1.1), Vector2(-4.95, 1.1)]:
			box(garage, Vector3(0.05, 2.4, 0.05), Vector3(corner.x, 1.5, rack_z + corner.y), steel)
		for shelf_y in [0.45, 1.15, 1.85, 2.6]:
			box(garage, Vector3(0.6, 0.04, 2.25), Vector3(-5.22, shelf_y, rack_z), steel)
		add_solid(Vector3(0.65, 2.4, 2.3), Vector3(-5.22, 1.5, rack_z))
		for i in 3:
			var at := Vector3(-5.2, 2.79, rack_z - 0.7 + i * 0.7)
			sphere(garage, 0.17, at, plate if i != 1 else carbon)
			box(garage, Vector3(0.05, 0.08, 0.2), at + Vector3(0.15, 0.0, 0), paint(Color(0.1, 0.4, 0.5), 1.2))
		for i in 4:
			box(garage, Vector3(0.14, 0.26, 0.12), Vector3(-5.2, 2.0, rack_z - 0.8 + i * 0.52), carbon if i % 2 else plate)
		for i in 2:
			var chest := box(garage, Vector3(0.08, 0.55, 0.7), Vector3(-5.35, 1.45, rack_z - 0.5 + i * 0.95), plate)
			chest.rotation.z = -0.15
		for i in 5:
			var servo := cylinder(garage, 0.08, 0.16, Vector3(-5.2, 0.55, rack_z - 0.9 + i * 0.45), paint(DARK_STEEL, 0.0, 0.7))
			servo.rotation.x = PI / 2.0


## A workbench along the east wall for suit work, with tools on a pegboard above.
func add_back_room_bench() -> void:
	box(garage, Vector3(0.8, 0.08, 4.0), Vector3(7.35, 1.0, -22.8), paint(Color(0.3, 0.3, 0.3), 0.0, 0.5))
	for z in [-24.7, -20.9]:
		for x in [7.0, 7.7]:
			box(garage, Vector3(0.06, 0.96, 0.06), Vector3(x, 0.78, z), paint(DARK_STEEL, 0.0, 0.6))
	add_solid(Vector3(0.8, 1.0, 4.0), Vector3(7.35, 0.8, -22.8))
	box(garage, Vector3(0.02, 1.0, 4.0), Vector3(7.79, 1.75, -22.8), pegboard_material())
	hang_tools(7.76, -PI / 2.0, -24.7, 1.3, 1.0, 3.8)
	sphere(garage, 0.16, Vector3(7.35, 1.2, -23.9), paint(Color(0.55, 0.57, 0.6), 0.0, 0.5))
	box(garage, Vector3(0.3, 0.2, 0.25), Vector3(7.45, 1.14, -22.4), paint(Color(0.2, 0.2, 0.22)))
	var laptop := Furniture.make("laptop", 0.22, Color(0.5, 0.5, 0.5))
	laptop.position = Vector3(7.35, 1.04, -21.3)
	laptop.rotation.y = PI / 2.0
	garage.add_child(laptop)


# ---------- The loft ----------

## Steel stairs along the front of the loft, from beside the back room door up to a landing
## by the east wall. Jax walks on one smooth ramp hidden under the treads.
func add_loft() -> void:
	var steel := paint(Color(0.2, 0.21, 0.22), 0.0, 0.6)
	var tread_material := paint(Color(0.45, 0.46, 0.47), 0.0, 0.7)
	# Fifteen steps of 18 cm, from x 2.0 up to the landing at x 6.4, 3 m up.
	var run := 4.4 / 15.0
	for i in 15:
		box(garage, Vector3(run + 0.02, 0.05, 1.1), Vector3(2.0 + (i + 0.5) * run, 0.3 + 0.18 * (i + 1) - 0.025, -13.8), tread_material)
	var slope := atan2(2.7, 4.55)
	var length := sqrt(2.7 * 2.7 + 4.55 * 4.55)
	for z in [-14.37, -13.23]:
		var stringer := box(garage, Vector3(length, 0.25, 0.05), Vector3(4.125, 1.5, z), steel)
		stringer.rotation.z = slope
	var ramp := StaticBody3D.new()
	ramp.name = "StairRamp"
	ramp.position = Vector3(4.125 + sin(slope) * 0.05, 1.65 - cos(slope) * 0.05, -13.8)
	ramp.rotation.z = slope
	var ramp_shape := CollisionShape3D.new()
	ramp_shape.shape = BoxShape3D.new()
	ramp_shape.shape.size = Vector3(length, 0.1, 1.2)
	ramp.add_child(ramp_shape)
	garage.add_child(ramp)
	# The landing, the loft floor with boards on top, and the beam and posts holding it up.
	solid_box(Vector3(1.4, 0.15, 1.2), Vector3(7.1, 2.925, -13.8), steel)
	solid_box(Vector3(6.0, 0.15, 3.4), Vector3(4.8, 2.925, -16.1), steel)
	for i in 12:
		box(garage, Vector3(0.48, 0.02, 3.38), Vector3(2.05 + i * 0.5, 3.01, -16.1), paint(WOOD.lightened(0.05 * (i % 3))))
	box(garage, Vector3(6.0, 0.2, 0.15), Vector3(4.8, 2.75, -14.47), steel)
	for x in [1.88, 4.3]:
		box(garage, Vector3(0.14, 2.55, 0.14), Vector3(x, 1.575, -14.5), steel)
		add_solid(Vector3(0.14, 2.55, 0.14), Vector3(x, 1.575, -14.5))
	add_railing(Vector3(1.85, 3.0, -14.42), Vector3(6.4, 3.0, -14.42))
	add_railing(Vector3(1.85, 3.0, -17.8), Vector3(1.85, 3.0, -14.42))
	add_railing(Vector3(6.4, 3.0, -13.22), Vector3(7.8, 3.0, -13.22))
	add_railing(Vector3(2.0, 0.39, -13.22), Vector3(6.4, 3.0, -13.22))
	add_loft_furniture()


## A railing from `from` to `to` (both at floor level): posts, a top rail and a middle rail,
## with an invisible wall so nobody falls through.
func add_railing(from: Vector3, to: Vector3) -> void:
	var steel := paint(Color(0.2, 0.21, 0.22), 0.0, 0.6)
	var flat := Vector3(to.x - from.x, 0, to.z - from.z)
	var along := flat.length()
	var turn := atan2(-flat.z, flat.x)
	var tilt := atan2(to.y - from.y, along)
	var length := (to - from).length()
	var middle := (from + to) / 2.0
	for height in [1.0, 0.5]:
		var rail := box(garage, Vector3(length, 0.045, 0.045), middle + Vector3(0, height, 0), steel)
		rail.rotation = Vector3(0, turn, tilt)
	var posts := ceili(along)
	for i in posts + 1:
		box(garage, Vector3(0.045, 1.0, 0.045), from.lerp(to, float(i) / posts) + Vector3(0, 0.5, 0), steel)
	var wall := StaticBody3D.new()
	wall.position = middle + Vector3(0, 0.55, 0)
	wall.rotation = Vector3(0, turn, tilt)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(length, 1.1, 0.06)
	wall.add_child(shape)
	garage.add_child(wall)


## Jax's sleeping loft: a bed, drawers with a lamp, a desk with a laptop and books, a shelf
## with the snowglobe on top, boxes, a rug and a hanging bulb.
func add_loft_furniture() -> void:
	var floor_y := 3.02
	for item: Array in [["bedSingle", 0.6, Vector3(7.2, 0, -16.8), Color(0.55, 0.5, 0.6)],
			["sideTableDrawers", 0.55, Vector3(6.15, 0, -17.6), Color(0.6, 0.5, 0.42)],
			["lampSquareTable", 0.4, Vector3(6.15, 0.55, -17.62), Color(0.9, 0.85, 0.75)],
			["desk", 0.75, Vector3(4.2, 0, -17.4), Color(0.55, 0.45, 0.35)],
			["laptop", 0.22, Vector3(4.0, 0.75, -17.45), Color(0.45, 0.45, 0.5)],
			["books", 0.15, Vector3(4.7, 0.75, -17.55), Color(0.8, 0.6, 0.5)],
			["chairDesk", 0.95, Vector3(4.2, 0, -16.65), Color(0.4, 0.38, 0.36)],
			["bookcaseOpen", 1.4, Vector3(2.3, 0, -17.55), Color(0.5, 0.45, 0.4)],
			["cardboardBoxClosed", 0.38, Vector3(2.35, 0, -14.95), Color(0.75, 0.62, 0.48)],
			["cardboardBoxClosed", 0.38, Vector3(2.85, 0, -14.9), Color(0.75, 0.62, 0.48)],
			["cardboardBoxClosed", 0.38, Vector3(2.6, 0.38, -14.95), Color(0.75, 0.62, 0.48)],
			["rugRectangle", 0.012, Vector3(4.6, 0, -15.6), Color(0.6, 0.3, 0.35)]]:
		var thing := Furniture.make(item[0], item[1], item[3])
		thing.position = item[2] + Vector3(0, floor_y, 0)
		garage.add_child(thing)
	add_solid(Vector3(0.95, 0.5, 1.85), Vector3(7.2, floor_y + 0.25, -16.8))
	add_solid(Vector3(0.8, 0.55, 0.35), Vector3(6.15, floor_y + 0.27, -17.6))
	add_solid(Vector3(1.45, 0.75, 0.78), Vector3(4.2, floor_y + 0.375, -17.4))
	add_solid(Vector3(0.66, 1.4, 0.42), Vector3(2.3, floor_y + 0.7, -17.55))
	add_solid(Vector3(1.0, 0.8, 0.5), Vector3(2.6, floor_y + 0.4, -14.95))
	var bulb := OmniLight3D.new()
	bulb.name = "LoftLight"
	bulb.light_color = Color(1, 0.8, 0.55)
	bulb.light_energy = 1.0
	bulb.omni_range = 5.0
	bulb.position = Vector3(4.8, 4.6, -16.0)
	garage.add_child(bulb)
	box(garage, Vector3(0.01, 0.6, 0.01), Vector3(4.8, 5.05, -16.0), paint(RUBBER))
	sphere(garage, 0.07, Vector3(4.8, 4.72, -16.0), paint(Color(1, 0.85, 0.6), 3.0))


## A box Jax can't walk through.
func solid_box(size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	add_solid(size, at)
	return box(garage, size, at, material)


# ---------- Furniture and clutter ----------

func add_furniture() -> void:
	# A sagging sofa against the front wall.
	var sofa := Furniture.make("loungeSofa", 0.85, Color(0.32, 0.27, 0.25))
	sofa.position = Vector3(-5.3, 0.3, -4.78)
	sofa.rotation = Vector3(0, 0, 0.02)
	sofa.scale = Vector3(1.0, 0.9, 1.0)
	garage.add_child(sofa)
	add_solid(Vector3(1.8, 0.6, 0.75), Vector3(-5.3, 0.6, -4.78))
	# The parts rack by the terminal, with boxes of parts on its shelves.
	var rack := Furniture.make("bookcaseOpen", 2.0, Color(0.45, 0.47, 0.5))
	rack.position = Vector3(-7.3, 0.3, -17.5)
	garage.add_child(rack)
	add_solid(Vector3(0.9, 2.0, 0.55), Vector3(-7.3, 1.3, -17.5))
	for shelf_y in [0.3, 0.84, 1.38]:
		var parts_box := Furniture.make("cardboardBoxOpen" if shelf_y > 1.0 else "cardboardBoxClosed", 0.25, Color(0.7, 0.6, 0.5))
		parts_box.position = Vector3(-7.45 + shelf_y * 0.1, 0.3 + shelf_y, -17.5)
		garage.add_child(parts_box)
	# Jax's battered wheeled stool by the bench.
	var stool := Furniture.make("chairDesk", 0.95, Color(0.4, 0.38, 0.36))
	stool.position = Vector3(5.8, 0.3, -12.3)
	stool.rotation.y = -1.9
	garage.add_child(stool)
	# A cabinet under the old radio, beside the bench.
	box(garage, Vector3(0.8, 0.7, 1.0), Vector3(7.35, 0.65, -8.0), paint(Color(0.25, 0.27, 0.25), 0.0, 0.4))
	box(garage, Vector3(0.01, 0.04, 0.3), Vector3(6.94, 0.85, -8.0), paint(STEEL, 0.0, 0.8))
	add_solid(Vector3(0.8, 0.7, 1.0), Vector3(7.35, 0.65, -8.0))
	# Wooden crates by the shutter, a bin and an oil drum.
	for spot in [Vector3(5.6, 0.3, -4.75), Vector3(4.75, 0.3, -4.75), Vector3(5.2, 0.9, -4.78)]:
		crate(spot)
	add_solid(Vector3(1.7, 1.2, 0.6), Vector3(5.18, 0.9, -4.75))
	var bin := Furniture.make("trashcan", 0.7, Color(0.4, 0.45, 0.4))
	bin.position = Vector3(-6.65, 0.3, -4.55)
	garage.add_child(bin)
	cylinder(garage, 0.29, 0.88, Vector3(-3.3, 0.74, -4.75), paint(Color(0.35, 0.12, 0.08), 0.0, 0.5))
	torus(garage, 0.27, 0.3, Vector3(-3.3, 1.17, -4.75), paint(Color(0.25, 0.1, 0.06)))
	add_solid(Vector3(0.6, 0.9, 0.6), Vector3(-3.3, 0.75, -4.75))
	# More tyres stacked against the walls.
	for spot in [Vector3(5.2, 0.3, -17.3), Vector3(-7.35, 0.3, -5.75)]:
		for k in 3:
			torus(garage, 0.2, 0.38, spot + Vector3(sin(k * 1.7) * 0.04, 0.12 + k * 0.26, 0), paint(RUBBER))
		add_solid(Vector3(0.76, 0.8, 0.76), spot + Vector3(0, 0.4, 0))


## A wooden crate with planks across it.
func crate(at: Vector3) -> void:
	var wood := paint(WOOD)
	box(garage, Vector3(0.6, 0.6, 0.6), at + Vector3(0, 0.3, 0), wood)
	for y in [0.1, 0.5]:
		box(garage, Vector3(0.62, 0.08, 0.62), at + Vector3(0, y, 0), paint(WOOD.darkened(0.3)))
	box(garage, Vector3(0.62, 0.62, 0.06), at + Vector3(0, 0.3, 0), paint(WOOD.darkened(0.2)))


## Posters of old races on the walls, faded and peeling.
func add_posters() -> void:
	var posters := [
		[Vector3(5.9, 2.0, -17.78), 0.0, "KETTLE 500\n'09", Color(0.7, 0.2, 0.15)],
		[Vector3(-7.78, 3.35, -11.0), PI / 2.0, "HARBOR\nGRAND PRIX", Color(0.15, 0.3, 0.55)],
		[Vector3(7.78, 2.4, -4.9), -PI / 2.0, "NIGHT\nCIRCUIT", Color(0.55, 0.15, 0.45)],
		[Vector3(-1.6, 3.4, -17.78), 0.0, "DOCKS\nDASH '14", Color(0.6, 0.45, 0.1)],
	]
	for poster: Array in posters:
		var sheet := Node3D.new()
		sheet.position = poster[0]
		sheet.rotation = Vector3(0, poster[1], 0.04)
		garage.add_child(sheet)
		box(sheet, Vector3(0.6, 0.85, 0.01), Vector3.ZERO, paint(poster[3].darkened(0.3)))
		box(sheet, Vector3(0.6, 0.06, 0.012), Vector3(0, -0.25, 0), paint(Color(0.9, 0.85, 0.7)))
		for k in 4:
			box(sheet, Vector3(0.06, 0.06, 0.012), Vector3(-0.24 + k * 0.16, -0.33, 0), paint(Color(0.85, 0.8, 0.7)))
		var words := sign_text(poster[2], Color(0.95, 0.9, 0.75), 0.0028)
		words.position = Vector3(0, 0.12, 0.01)
		sheet.add_child(words)
		# The bottom corner has come away from the wall.
		var curl := box(sheet, Vector3(0.12, 0.12, 0.01), Vector3(0.26, -0.39, 0.03), paint(poster[3].darkened(0.5)))
		curl.rotation.x = -0.6


## Oil stains on the garage floor and grime up the bottom of the walls.
func add_grime() -> void:
	var stain := GradientTexture2D.new()
	stain.fill = GradientTexture2D.FILL_RADIAL
	stain.fill_from = Vector2(0.5, 0.5)
	stain.fill_to = Vector2(1.0, 0.5)
	stain.gradient = Gradient.new()
	stain.gradient.set_color(0, Color(0.02, 0.02, 0.015, 0.85))
	stain.gradient.set_color(1, Color(0.02, 0.02, 0.015, 0.0))
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	var spots := [Vector3(-3, 0.3, -11), Vector3(-3.4, 0.3, -10.2), Vector3(-2.5, 0.3, -12.1)]
	for i in 16:
		spots.append(Vector3(dice.randf_range(-7, 7), 0.3, dice.randf_range(-17, -5)))
	for i in spots.size():
		var decal := Decal.new()
		decal.texture_albedo = stain
		var size := 1.8 if i < 3 else dice.randf_range(0.4, 1.4)
		decal.size = Vector3(size, 0.4, size * dice.randf_range(0.5, 1.0))
		decal.position = spots[i]
		decal.rotation.y = dice.randf_range(0, PI)
		garage.add_child(decal)

	var streaks := GradientTexture2D.new()
	streaks.fill_from = Vector2(0.5, 1.0)
	streaks.fill_to = Vector2(0.5, 0.0)
	streaks.gradient = Gradient.new()
	streaks.gradient.set_color(0, Color(0.05, 0.04, 0.03, 0.7))
	streaks.gradient.set_color(1, Color(0.05, 0.04, 0.03, 0.0))
	# [where, which way the wall faces into the room, how long].
	var walls := [[Vector3(0, 1.0, -17.8), Vector3(0, 0, 1), 16.0], [Vector3(-7.8, 1.0, -11), Vector3(1, 0, 0), 14.0],
			[Vector3(7.8, 1.0, -11), Vector3(-1, 0, 0), 14.0], [Vector3(0, 1.0, -4.2), Vector3(0, 0, -1), 16.0]]
	for wall: Array in walls:
		var decal := Decal.new()
		decal.texture_albedo = streaks
		decal.size = Vector3(wall[2], 0.6, 1.4)
		decal.position = wall[0]
		# A decal paints along its own -Y, so turn its Y to face out of the wall,
		# with its X along the wall and its Z pointing down.
		var facing: Vector3 = wall[1]
		var along := Vector3.UP.cross(facing)
		decal.basis = Basis(along, facing, along.cross(facing))
		garage.add_child(decal)


# ---------- Tools ----------
# Each tool is built hanging on a wall: its length runs up Y and its face looks along +Z.

func spanner(length: float) -> Node3D:
	var tool := Node3D.new()
	var steel := paint(STEEL, 0.0, 0.9)
	box(tool, Vector3(0.025, length, 0.008), Vector3.ZERO, steel)
	torus(tool, 0.012, 0.025, Vector3(0, length / 2.0, 0), steel).rotation.x = PI / 2.0
	box(tool, Vector3(0.05, 0.035, 0.008), Vector3(0, -length / 2.0, 0), steel)
	return tool


func hammer() -> Node3D:
	var tool := Node3D.new()
	cylinder(tool, 0.014, 0.3, Vector3.ZERO, paint(WOOD))
	box(tool, Vector3(0.12, 0.04, 0.035), Vector3(0, 0.16, 0), paint(DARK_STEEL, 0.0, 0.8))
	return tool


func screwdriver(color: Color) -> Node3D:
	var tool := Node3D.new()
	cylinder(tool, 0.015, 0.1, Vector3(0, 0.05, 0), paint(color))
	cylinder(tool, 0.004, 0.12, Vector3(0, -0.06, 0), paint(STEEL, 0.0, 0.9))
	return tool


func pliers() -> Node3D:
	var tool := Node3D.new()
	for side: float in [-1.0, 1.0]:
		var grip := box(tool, Vector3(0.02, 0.14, 0.012), Vector3(side * 0.018, -0.05, 0), paint(Color(0.85, 0.15, 0.1)))
		grip.rotation.z = side * 0.15
		var jaw := box(tool, Vector3(0.015, 0.07, 0.01), Vector3(side * 0.006, 0.05, 0), paint(STEEL, 0.0, 0.9))
		jaw.rotation.z = -side * 0.08
	return tool


func saw() -> Node3D:
	var tool := Node3D.new()
	box(tool, Vector3(0.12, 0.45, 0.003), Vector3(0, -0.08, 0), paint(Color(0.75, 0.76, 0.78), 0.0, 0.9))
	box(tool, Vector3(0.12, 0.12, 0.03), Vector3(0, 0.2, 0), paint(WOOD))
	return tool


func cable_reel(color: Color) -> Node3D:
	var tool := Node3D.new()
	torus(tool, 0.05, 0.11, Vector3.ZERO, paint(color)).rotation.x = PI / 2.0
	return tool


## A note on scrap paper, in Jax's handwriting.
func note(words: String) -> Node3D:
	var paper := Node3D.new()
	box(paper, Vector3(0.15, 0.11, 0.002), Vector3.ZERO, paint(Color(0.9, 0.88, 0.75)))
	var writing := sign_text(words, Color(0.15, 0.15, 0.3), 0.0006)
	writing.position.z = 0.003
	writing.font = GRAFFITI_FONT
	paper.add_child(writing)
	paper.rotation.z = 0.1
	return paper


func place(thing: Node3D, at: Vector3, turn: Vector3) -> void:
	thing.position = at
	thing.rotation = turn
	garage.add_child(thing)


# ---------- Building blocks ----------

## A material, shared by everything of the same colour.
func paint(color: Color, glow := 0.0, metallic := 0.0) -> StandardMaterial3D:
	var key := "%s %s %s" % [color, glow, metallic]
	if materials.has(key):
		return materials[key]
	# Solid paint gets scuffs and dents; glowing and see-through things stay smooth.
	var is_solid := glow == 0.0 and color.a >= 1.0
	var material: StandardMaterial3D = Surfaces.PAINT.duplicate() if is_solid else StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.45 if metallic > 0.0 else 0.85
	if glow > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = glow
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materials[key] = material
	return material


## Yellow and black warning stripes, for Helix's barriers and the shutter's bottom edge.
func hazard_stripes() -> StandardMaterial3D:
	if materials.has("hazard"):
		return materials.hazard
	var image := Image.create(32, 32, false, Image.FORMAT_RGB8)
	for x in 32:
		for y in 32:
			image.set_pixel(x, y, Color(0.95, 0.75, 0.05) if (x + y) % 32 < 16 else Color(0.05, 0.05, 0.05))
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.uv1_triplanar = true
	material.uv1_scale = Vector3.ONE * 2.0
	materials.hazard = material
	return material


## Brown hardboard with a hole every five centimetres.
func pegboard_material() -> StandardMaterial3D:
	var image := Image.create(16, 16, false, Image.FORMAT_RGB8)
	image.fill(Color(0.5, 0.4, 0.28))
	for x in 16:
		for y in 16:
			if Vector2(x - 7.5, y - 7.5).length() < 2.5:
				image.set_pixel(x, y, Color(0.08, 0.06, 0.04))
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.uv1_triplanar = true
	material.uv1_scale = Vector3.ONE * 20.0
	material.roughness = 0.9
	return material


func sign_text(words: String, color: Color, letter_size: float) -> Label3D:
	var label := Label3D.new()
	label.text = words
	label.modulate = color
	label.pixel_size = letter_size
	label.font_size = 64
	label.outline_size = 0
	return label


## An invisible box Jax can't walk through, for furniture built from many small pieces.
func add_solid(size: Vector3, at: Vector3) -> void:
	var solid := StaticBody3D.new()
	solid.position = at
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	solid.add_child(shape)
	garage.add_child(solid)


## The same, inside another node, with `at` measured from that node.
func add_solid_in(parent: Node3D, size: Vector3, at: Vector3) -> void:
	var solid := StaticBody3D.new()
	solid.position = at
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	solid.add_child(shape)
	parent.add_child(solid)

## Many copies of one mesh, drawn together.
func add_repeats(mesh: PrimitiveMesh, material: Material, transforms: Array[Transform3D]) -> void:
	mesh.material = material
	var copies := MultiMesh.new()
	copies.transform_format = MultiMesh.TRANSFORM_3D
	copies.mesh = mesh
	copies.instance_count = transforms.size()
	for i in transforms.size():
		copies.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = copies
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


func shadowless(mesh: MeshInstance3D) -> void:
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func box(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return add_mesh(parent, mesh, at, material)


func cylinder(parent: Node3D, radius: float, height: float, at: Vector3, material: Material) -> MeshInstance3D:
	return cone(parent, radius, radius, height, at, material)


func cone(parent: Node3D, top_radius: float, bottom_radius: float, height: float, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 16
	return add_mesh(parent, mesh, at, material)


func sphere(parent: Node3D, radius: float, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	return add_mesh(parent, mesh, at, material)


func torus(parent: Node3D, inner: float, outer: float, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 16
	mesh.ring_segments = 8
	return add_mesh(parent, mesh, at, material)


func add_mesh(parent: Node3D, mesh: Mesh, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance
