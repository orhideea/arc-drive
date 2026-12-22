extends Node3D
## Dresses Kettle Street and Jax's garage on top of hub.tscn.
##
## The Kettle is the old city under the Crown's deck, built in a huge tunnel: its roof is
## the Kettle's sky. Drones fly under it, cameras watch from the light poles, and ladders
## climb the tunnel walls to potholes that would lead up to the Crown, if Helix hadn't
## fenced them off. Graffiti covers the walls and the windows are lit.
##
## In the garage: tools on the walls, a cluttered bench, Jax's chemistry corner, furniture,
## a proper roll-up garage door, the steel side door, and oil and grime everywhere.
##
## This runs in the game and in cutscenes that use the street as their set.

const GRAFFITI_FONT := preload("res://assets/fonts/SedgwickAveDisplay-Regular.ttf")
const STREET_LIGHT := preload("res://props/street_light.tscn")

const MAGENTA := Color(1, 0.1, 0.55)
const CYAN := Color(0, 0.9, 1)
const AMBER := Color(1, 0.65, 0.2)
const STEEL := Color(0.42, 0.43, 0.45)
const DARK_STEEL := Color(0.12, 0.12, 0.13)
const RUBBER := Color(0.05, 0.05, 0.05)
const WOOD := Color(0.35, 0.24, 0.14)

## The tunnel the Kettle is built in: its walls to the north and south, its two far ends,
## and the height of its roof.
const TUNNEL_NORTH := -40.0
const TUNNEL_SOUTH := 56.0
const TUNNEL_END := 120.0
const TUNNEL_ROOF := 50.0
## Ladders up the tunnel walls, each to a pothole in the roof: [x, which wall].
const LADDERS := [[-70.0, "north"], [-12.0, "north"], [48.0, "north"], [95.0, "north"],
		[-50.0, "south"], [22.0, "south"], [80.0, "south"]]
## Each drone flies a loop: [middle of the loop, size of the loop, speed, has a searchlight].
const DRONE_PATHS := [
	[Vector3(-40, 22, 8), Vector2(18, 10), 0.35, false],
	[Vector3(10, 28, 8), Vector2(30, 14), 0.22, false],
	[Vector3(45, 18, 8), Vector2(12, 8), 0.5, false],
	[Vector3(-10, 34, 0), Vector2(50, 25), 0.12, false],
	[Vector3(30, 40, 20), Vector2(40, 20), 0.15, false],
	[Vector3(-60, 26, 20), Vector2(20, 12), 0.3, false],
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
	[Vector3(-30, 30, -39.9), 0, "THE KETTLE REMEMBERS", Color(0.2, 0.9, 1), 0.09],
	[Vector3(30, 26, 55.9), 180, "HELIX OUT", Color(1, 0.2, 0.7), 0.12],
	[Vector3(70, 14, -39.9), 0, "UP THERE IS THE CROWN", Color(1, 0.9, 0.2), 0.05],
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
		add_ladder_and_pothole(ladder[0], ladder[1] == "north")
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
	shadowless(box(self, Vector3(length + 4, 3, width + 4), Vector3(0, TUNNEL_ROOF + 1.5, middle_z), rock))
	shadowless(box(self, Vector3(length, TUNNEL_ROOF, 2), Vector3(0, TUNNEL_ROOF / 2.0, TUNNEL_NORTH - 1), rock))
	shadowless(box(self, Vector3(length, TUNNEL_ROOF, 2), Vector3(0, TUNNEL_ROOF / 2.0, TUNNEL_SOUTH + 1), rock))
	for side: float in [-1.0, 1.0]:
		shadowless(box(self, Vector3(2, TUNNEL_ROOF, width + 4), Vector3(side * (TUNNEL_END + 1), TUNNEL_ROOF / 2.0, middle_z), rock))

	# Concrete ribs across the roof, with dim work lights strung under them.
	var strip := paint(Color(0.75, 0.85, 1.0), 1.5)
	var x := -TUNNEL_END + 12.0
	while x < TUNNEL_END:
		shadowless(box(self, Vector3(1.6, 3, width), Vector3(x, TUNNEL_ROOF - 1.5, middle_z), rock))
		for wall_z in [TUNNEL_NORTH + 0.6, TUNNEL_SOUTH - 0.6]:
			shadowless(box(self, Vector3(1.6, TUNNEL_ROOF, 1.2), Vector3(x, TUNNEL_ROOF / 2.0, wall_z), rock))
		var z := TUNNEL_NORTH + 8.0
		while z < TUNNEL_SOUTH:
			box(self, Vector3(0.3, 0.1, 5), Vector3(x, TUNNEL_ROOF - 3.1, z), strip)
			z += 12.0
		x += 24.0

	# Big pipes and cable runs along the roof.
	var pipe := paint(Color(0.18, 0.16, 0.15), 0.0, 0.6)
	for z in [-24.0, -2.0, 30.0, 44.0]:
		var run := cylinder(self, 0.7, length, Vector3(0, TUNNEL_ROOF - 4.5, z), pipe)
		run.rotation.z = PI / 2.0
		shadowless(run)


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
		if (ladder[1] == "north") == north and absf(ladder[0] - x) < 2.5:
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


## A ladder up the tunnel wall into a pothole in the roof. Helix has fenced the pothole off.
func add_ladder_and_pothole(x: float, north: bool) -> void:
	var out := 1.0 if north else -1.0
	var wall_z := TUNNEL_NORTH if north else TUNNEL_SOUTH
	var ladder := Node3D.new()
	ladder.position = Vector3(x, 0, wall_z + out * 0.5)
	add_child(ladder)
	var iron := paint(Color(0.3, 0.27, 0.24), 0.0, 0.6)
	for side in [-0.3, 0.3]:
		box(ladder, Vector3(0.06, TUNNEL_ROOF, 0.06), Vector3(side, TUNNEL_ROOF / 2.0, 0), iron)
	# Hundreds of rungs, drawn as one mesh.
	var rungs := MultiMesh.new()
	rungs.transform_format = MultiMesh.TRANSFORM_3D
	var rung := BoxMesh.new()
	rung.size = Vector3(0.6, 0.04, 0.04)
	rung.material = iron
	rungs.mesh = rung
	rungs.instance_count = int(TUNNEL_ROOF / 0.35)
	for i in rungs.instance_count:
		rungs.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(0, 0.3 + i * 0.35, 0)))
	var rungs_instance := MultiMeshInstance3D.new()
	rungs_instance.multimesh = rungs
	ladder.add_child(rungs_instance)
	# Brackets holding it off the wall, and a safety cage near the top.
	var y := 2.0
	while y < TUNNEL_ROOF:
		box(ladder, Vector3(0.7, 0.05, 0.5), Vector3(0, y, -out * 0.25), iron)
		y += 4.0
	var hoop_y := TUNNEL_ROOF - 10.0
	while hoop_y < TUNNEL_ROOF:
		var hoop := torus(ladder, 0.45, 0.5, Vector3(0, hoop_y, out * 0.3), iron)
		hoop.scale = Vector3(1, 1, 0.8)
		hoop_y += 1.5

	# The pothole: a dark shaft in the roof, with a little of the Crown's light at the top.
	var hole_at := Vector3(x, TUNNEL_ROOF, wall_z + out * 1.5)
	shadowless(cylinder(self, 1.3, 0.04, hole_at - Vector3(0, 0.03, 0), paint(Color.BLACK)))
	shadowless(cylinder(self, 0.7, 0.02, hole_at - Vector3(0, 0.06, 0), paint(Color(0.9, 0.95, 1), 0.3)))
	torus(self, 1.3, 1.6, hole_at - Vector3(0, 0.05, 0), paint(Color(0.15, 0.14, 0.13)))
	# Helix's barrier across it: striped planks, a sign and a flashing beacon.
	var barrier := Node3D.new()
	barrier.position = hole_at - Vector3(0, 0.5, 0)
	add_child(barrier)
	var stripes := hazard_stripes()
	for angle in [0.5, -0.5, PI / 2.0]:
		var plank := box(barrier, Vector3(3.4, 0.14, 0.4), Vector3.ZERO, stripes)
		plank.rotation.y = angle
	var plate := box(barrier, Vector3(2.4, 0.9, 0.05), Vector3(0, -0.8, out * 1.2), paint(Color(0.9, 0.9, 0.85)))
	plate.rotation.y = 0.0 if north else PI
	var words := sign_text("HELIX CONSTRUCTION\nNO ACCESS", Color(0.8, 0.05, 0.35), 0.006)
	words.position = Vector3(0, -0.8, out * 1.23)
	words.rotation.y = 0.0 if north else PI
	barrier.add_child(words)
	sphere(barrier, 0.15, Vector3(1.4, -0.15, 0), paint(AMBER, 4.0))
	var glow := OmniLight3D.new()
	glow.light_color = AMBER
	glow.light_energy = 2.0
	glow.omni_range = 8.0
	glow.position = Vector3(0, -1.2, out * 1.0)
	barrier.add_child(glow)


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
	stool.position = Vector3(5.4, 0.3, -12.85)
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
		[Vector3(3.0, 2.5, -17.78), 0.0, "KETTLE 500\n'09", Color(0.7, 0.2, 0.15)],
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
