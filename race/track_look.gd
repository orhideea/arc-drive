class_name TrackLook
const Surfaces := preload("res://materials/surfaces.gd")
## Re-dresses the Kettle Circuit for races held somewhere else, chosen by the story step's
## "look": "sky" lifts the track 300 metres up between towers, "tunnels" puts it underground.

const TOWER_COLORS := [Color(0.08, 0.09, 0.13), Color(0.11, 0.08, 0.14), Color(0.06, 0.08, 0.1)]
const WINDOW_COLORS := [Color(0, 0.9, 1), Color(1, 0.1, 0.55), Color(1, 0.75, 0.3)]


static func apply(circuit: Node3D, look: String) -> void:
	if look == "":
		return
	# Everything new goes in one node, added once the circuit has finished setting up.
	var dressing := Node3D.new()
	dressing.name = "TrackLook"
	match look:
		"sky":
			make_sky(circuit, dressing)
		"tunnels":
			make_tunnels(circuit, dressing)
		"sim":
			make_sim(circuit, dressing)
	circuit.add_child.call_deferred(dressing)
	# The start gantry names the track being raced.
	for sign_name in ["Sign", "SignBack"]:
		circuit.get_node("StartGantry/" + sign_name).text = Game.TRACKS[look]


## Nothing below the road but cloud, with towers rising out of it.
static func make_sky(circuit: Node3D, dressing: Node3D) -> void:
	hide_city(circuit)
	var environment: Environment = circuit.get_node("WorldEnvironment").environment.duplicate(true)
	var sky_material: ProceduralSkyMaterial = environment.sky.sky_material
	sky_material.sky_top_color = Color(0.05, 0.04, 0.16)
	sky_material.sky_horizon_color = Color(0.55, 0.25, 0.45)
	sky_material.ground_horizon_color = Color(0.55, 0.25, 0.45)
	sky_material.ground_bottom_color = Color(0.25, 0.12, 0.3)
	environment.fog_light_color = Color(0.45, 0.22, 0.4)
	environment.fog_density = 0.006
	circuit.get_node("WorldEnvironment").environment = environment

	var path: Path3D = circuit.get_node("RaceLine")
	var length := path.curve.get_baked_length()
	# Pylons hold the road up, and towers stand off to the sides.
	var distance := 0.0
	var number := 0
	while distance < length:
		var spot := path.curve.sample_baked_with_rotation(distance)
		var side := spot.basis.x
		add_box(dressing, Vector3(1.2, 300, 1.2), spot.origin + Vector3(0, -151, 0), Color(0.1, 0.1, 0.13))
		var away := side * (40.0 + (number % 5) * 12.0) * (1 if number % 4 == 0 else -1)
		# Keep towers clear of every part of the road, where the track bends back on itself.
		var clear := path.curve.get_closest_point(spot.origin + away).distance_to(spot.origin + away) > 25.0
		if number % 2 == 0 and clear:
			var height := 60.0 + (number % 3) * 35.0
			var tower := add_box(dressing, Vector3(14, height + 300, 14), spot.origin + away + Vector3(0, (height - 300) / 2.0, 0), TOWER_COLORS[number % 3])
			add_box(tower, Vector3(14.2, 0.6, 14.2), Vector3(0, (height + 300) / 2.0 - 4.0, 0), WINDOW_COLORS[number % 3], 4.0)
			# A cornice around the roof.
			add_box(tower, Vector3(15, 1.2, 15), Vector3(0, (height + 300) / 2.0, 0), TOWER_COLORS[number % 3].lightened(0.15))
			add_box(tower, Vector3(0.4, height + 300, 14.2), Vector3(-7, 0, 0), WINDOW_COLORS[(number + 1) % 3], 2.0)
		distance += 24.0
		number += 1


## A low ceiling over the whole track, lit by orange lanterns.
static func make_tunnels(circuit: Node3D, dressing: Node3D) -> void:
	hide_city(circuit)
	circuit.get_node("Moonlight").hide()
	var environment: Environment = circuit.get_node("WorldEnvironment").environment.duplicate(true)
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.01, 0.01, 0.015)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.35, 0.22, 0.15)
	environment.ambient_light_energy = 0.8
	environment.fog_light_color = Color(0.1, 0.05, 0.02)
	environment.fog_density = 0.012
	circuit.get_node("WorldEnvironment").environment = environment

	var path: Path3D = circuit.get_node("RaceLine")
	var length := path.curve.get_baked_length()
	var distance := 0.0
	var number := 0
	while distance < length:
		var spot := path.curve.sample_baked_with_rotation(distance)
		var arch := Node3D.new()
		arch.transform = spot
		dressing.add_child(arch)
		add_box(arch, Vector3(24, 1.2, 3), Vector3(0, 7.5, 0), Color(0.12, 0.1, 0.09))
		add_box(arch, Vector3(1.2, 7.5, 3), Vector3(-11.6, 3.75, 0), Color(0.12, 0.1, 0.09))
		add_box(arch, Vector3(1.2, 7.5, 3), Vector3(11.6, 3.75, 0), Color(0.12, 0.1, 0.09))
		if number % 2 == 0:
			add_box(arch, Vector3(0.5, 0.7, 0.5), Vector3(0, 6.6, 0), Color(1, 0.55, 0.15), 5.0)
			var light := OmniLight3D.new()
			light.light_color = Color(1, 0.55, 0.2)
			light.light_energy = 2.5
			light.omni_range = 18.0
			light.position = Vector3(0, 6, 0)
			arch.add_child(light)
		distance += 12.0
		number += 1


## "sim", Act 5's Globe: a perfect, sunny day that never moves, with the track's edges glowing
## white, and now and then a building that is only drawn as lines.
static func make_sim(circuit: Node3D, dressing: Node3D) -> void:
	circuit.get_node("Moonlight").hide()
	var environment: Environment = circuit.get_node("WorldEnvironment").environment.duplicate(true)
	var sky_material: ProceduralSkyMaterial = environment.sky.sky_material
	sky_material.sky_top_color = Color(0.3, 0.6, 1)
	sky_material.sky_horizon_color = Color(0.85, 0.92, 1)
	sky_material.ground_horizon_color = Color(0.85, 0.92, 1)
	sky_material.ground_bottom_color = Color(0.6, 0.65, 0.7)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(1, 0.95, 0.85)
	environment.ambient_light_energy = 0.55
	# Bright, but not so bright the road and sky wash into one white.
	environment.tonemap_exposure = 0.7
	environment.glow_intensity = 0.4
	environment.fog_light_color = Color(0.7, 0.8, 1)
	environment.fog_density = 0.002
	# The sky stays a clean blue: nothing hangs in the air of the Globe.
	environment.fog_sky_affect = 0.0
	environment.volumetric_fog_enabled = false
	circuit.get_node("WorldEnvironment").environment = environment
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1, 0.95, 0.85)
	sun.light_energy = 0.9
	sun.rotation_degrees = Vector3(-50, 30, 0)
	dressing.add_child(sun)

	var path: Path3D = circuit.get_node("RaceLine")
	var length := path.curve.get_baked_length()
	var distance := 0.0
	var number := 0
	while distance < length:
		var spot := path.curve.sample_baked_with_rotation(distance)
		var edge := Node3D.new()
		edge.transform = spot
		dressing.add_child(edge)
		add_box(edge, Vector3(0.3, 0.15, 7), Vector3(-10.5, 0.1, 0), Color.WHITE, 1.4)
		add_box(edge, Vector3(0.3, 0.15, 7), Vector3(10.5, 0.1, 0), Color.WHITE, 1.4)
		# A building that hasn't been filled in: just its corner lines, in cyan.
		var away := spot.origin + spot.basis.x * 45.0 * (1 if number % 2 == 0 else -1)
		var clear := path.curve.get_closest_point(away).distance_to(away) > 30.0
		if number % 6 == 0 and clear:
			for corner in [Vector3(-6, 0, -6), Vector3(6, 0, -6), Vector3(-6, 0, 6), Vector3(6, 0, 6)]:
				add_box(dressing, Vector3(0.3, 40, 0.3), away + corner + Vector3(0, 20, 0), Color(0, 0.9, 1), 4.0)
		distance += 8.0
		number += 1


static func hide_city(circuit: Node3D) -> void:
	for node_name in ["City", "StreetLights", "Pillars", "Spectators", "Ground/Mesh"]:
		if circuit.has_node(node_name):
			circuit.get_node(node_name).hide()
	for child in circuit.get_children():
		if child.name.begins_with("Stand"):
			child.hide()


static func add_box(parent: Node3D, size: Vector3, at: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	var box := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	if glow > 0.0:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = glow
		mesh.material = material
	else:
		mesh.material = Surfaces.worn(color, size)
	box.mesh = mesh
	box.position = at
	parent.add_child(box)
	return box
