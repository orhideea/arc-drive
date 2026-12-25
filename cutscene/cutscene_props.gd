extends RefCounted
const Surfaces := preload("res://materials/surfaces.gd")
## Small sets and props that only appear in cutscenes: cars on a grid, a pit desk,
## fire, the Retrieval van, the Helix ad kitchen and so on.
## Each one is built from simple shapes. See `make` for the list.

const CAR := preload("res://vehicles/car/car.tscn")
const MAGENTA := Color(1, 0.1, 0.55)
const CYAN := Color(0, 0.9, 1)


## Builds the prop described by `info`. Every prop has a "kind", a position "at"
## and an optional "yaw" in degrees. Other keys depend on the kind.
static func make(info: Dictionary) -> Node3D:
	var prop: Node3D
	# Colours come from the cutscene data as HTML codes, such as "#ff1a8c".
	var color := Color.html(info.get("color", "#ffffff"))
	match info.kind:
		"car":
			prop = car(info)
		"cockpit":
			prop = cockpit(color, info.get("number", "9"))
		"pit_desk":
			prop = pit_desk()
		"fence":
			prop = fence(info.get("length", 20.0))
		"fire":
			prop = fire(info.get("size", 1.0))
		"van":
			prop = van()
		"shutter":
			prop = shutter(info.get("open", 0.0), info.get("hole", false), info.get("cutting", false))
		"debris":
			prop = debris()
		"big_screen":
			prop = big_screen(info.text)
		"sign":
			var label := floating_text(info.text, color, info.get("size", 0.01))
			# A sign with a "yaw" is flat on a wall; the others turn to face the camera.
			if not info.has("yaw"):
				label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			prop = label
		"logo":
			prop = overclock_logo()
		"light":
			prop = point_light(color, info.get("energy", 2.0), info.get("range", 4.0))
		"sun":
			prop = sun()
		"kitchen":
			prop = kitchen(Color.html(info.get("cell", "#ffd980")))
		"signals":
			prop = signals(info.get("count", 10), info.get("spacing", 6.0))
		"flux_veins":
			prop = flux_veins()
		"forge":
			prop = forge()
		"crucible":
			prop = crucible(Color.html(info.get("glow", "#d8a040")))
		"snowglobe":
			prop = snowglobe(info.get("size", 0.3), info.get("cracked", false))
		"mine":
			prop = mine()
		"forge_hall":
			prop = forge_hall()
		"sigil":
			prop = sigil(info.get("radius", 0.3), Color.html(info.get("color", "#ffc040")))
		"workshop":
			prop = workshop()
		"burning_city":
			prop = burning_city()
		"factory":
			prop = factory()
		"ruins":
			prop = ruins()
		"torch":
			prop = torch()
		"sealed_forge":
			prop = sealed_forge()
		"lab":
			prop = lab()
		"vault_yard":
			prop = vault_yard()
		"pillars":
			prop = pillars()
		"sealing":
			prop = sealing()
		"crown":
			prop = crown()
		"kettle":
			prop = kettle()
		"home":
			prop = home()
		"traffic_camera":
			prop = traffic_camera()
		"drone":
			prop = drone(color, Color.html(info.get("body", "#e6e6eb")))
		"forge_fittings":
			prop = forge_fittings()
		"ruin_fittings":
			prop = ruin_fittings()
		"lab_fittings":
			prop = lab_fittings()
		"globe_fittings":
			prop = globe_fittings()
		"market_stall":
			prop = market_stall()
		"noodle_counter":
			prop = noodle_counter()
		"stool":
			prop = Node3D.new()
			add_stool(prop, Vector3.ZERO, info.get("height", 0.7))
		"floodlight":
			prop = floodlight()
		"rain":
			var size: Array = info.get("size", [30, 1, 30])
			prop = Node3D.new()
			add_rain(prop, Vector3(size[0], size[1], size[2]))
		"crash_pile":
			prop = crash_pile()
		"sparks":
			prop = Node3D.new()
			add_sparks(prop, Vector3.ZERO, color)
		"backstreet":
			prop = backstreet()
		"box":
			prop = Node3D.new()
			var size: Array = info.size
			add_box(prop, Vector3(size[0], size[1], size[2]), Vector3.ZERO, color, info.get("energy", 0.0))
		"pit_row":
			prop = pit_row()
		"loader_suit":
			prop = loader_suit(info.get("tarp", "off"), info.get("live", false))
		"dummy":
			prop = dummy()
		"tyres":
			prop = tyres(info.get("count", 3))
		"helmet":
			prop = helmet()
		"smoke":
			prop = Node3D.new()
			add_smoke(prop, Vector3.ZERO, Vector3(1, 0.5, 1), info.get("size", 1.0), color)
		_:
			push_warning("Unknown cutscene prop: %s" % info.kind)
			prop = Node3D.new()
	prop.position = Vector3(info.at[0], info.at[1], info.at[2])
	prop.rotation_degrees = Vector3(info.get("pitch", 0.0), info.get("yaw", 0.0), info.get("roll", 0.0))
	prop.scale = Vector3.ONE * info.get("scale", 1.0)
	# "move" makes the prop travel, in metres per second, such as a car driving down a road.
	if info.has("move"):
		var move: Array = info.move
		prop.set_meta("velocity", Vector3(move[0], move[1], move[2]))
		prop.add_to_group("drive")
	return prop


static func material(color: Color, glow := 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	if glow > 0.0:
		result.emission_enabled = true
		result.emission = color
		result.emission_energy_multiplier = glow
	if color.a < 1.0:
		result.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return result


## A box in `color`. Solid colours get a worn surface from Surfaces; glowing or see-through
## ones stay plain.
static func add_box(parent: Node3D, size: Vector3, position: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	var look: Material = material(color, glow) if glow > 0.0 or color.a < 1.0 else Surfaces.worn(color, size)
	return add_shape(parent, size, position, look)


## A box with a material made elsewhere, such as a building front shared by a whole street.
static func add_shape(parent: Node3D, size: Vector3, position: Vector3, look: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = look
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	parent.add_child(instance)
	return instance


static func add_light(parent: Node3D, position: Vector3, color: Color, energy: float, light_range: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = position
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	parent.add_child(light)
	return light


## A race car, frozen in place. "paint" and "neon" colour it.
static func car(info: Dictionary) -> Node3D:
	var body := CAR.instantiate()
	body.player_controlled = false
	body.freeze = true
	var design: Dictionary = Game.DEFAULT_DESIGN.duplicate()
	design.paint = Color.html(info.get("paint", "#4d525e"))
	design.neon = Color.html(info.get("neon", "#00e5ff"))
	body.ready.connect(body.apply_design.bind(design))
	return body


## A race car's open cockpit around a seated driver facing +Z: painted sides, a windscreen
## frame, the steering wheel and the car's number. The floor is at (0, 0, 0).
static func cockpit(paint: Color, number: String) -> Node3D:
	var result := Node3D.new()
	var dark := Color(0.07, 0.07, 0.08)
	add_box(result, Vector3(1.1, 0.12, 1.9), Vector3(0, 0.06, 0), dark)
	for side: float in [-1.0, 1.0]:
		add_box(result, Vector3(0.22, 0.62, 1.9), Vector3(side * 0.62, 0.36, 0), paint)
		add_box(result, Vector3(0.24, 0.05, 1.9), Vector3(side * 0.62, 0.69, 0), dark)
		# The roll hoop over the driver's head, and the windscreen's pillars.
		add_box(result, Vector3(0.09, 1.0, 0.09), Vector3(side * 0.56, 1.15, -0.62), paint)
		add_box(result, Vector3(0.07, 0.07, 0.8), Vector3(side * 0.56, 0.95, 0.62), paint).rotation.x = -0.5
	add_box(result, Vector3(1.2, 0.09, 0.09), Vector3(0, 1.65, -0.62), paint)
	add_box(result, Vector3(0.6, 1.1, 0.14), Vector3(0, 0.65, -0.55), dark)
	# The dash and the bonnet ahead of it.
	add_box(result, Vector3(1.05, 0.2, 0.25), Vector3(0, 0.62, 0.82), dark)
	add_box(result, Vector3(1.45, 0.35, 1.1), Vector3(0, 0.45, 1.45), paint)
	for i in 3:
		add_box(result, Vector3(0.07, 0.035, 0.02), Vector3(-0.3 + i * 0.09, 0.7, 0.69), Color(0.1, 0.9, 1), 3.0)
	var wheel := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.13
	ring.outer_radius = 0.17
	ring.material = material(Color(0.14, 0.14, 0.16))
	wheel.mesh = ring
	wheel.position = Vector3(0, 0.82, 0.48)
	wheel.rotation.x = PI / 2 - 0.3
	result.add_child(wheel)
	var label := add_text(result, number, Vector3(0, 0.45, 2.02), Color.WHITE, 0.006)
	label.outline_size = 8
	return result


## The pit wall desk: a table under an awning with three monitors.
static func pit_desk() -> Node3D:
	var desk := Node3D.new()
	add_box(desk, Vector3(3, 0.08, 1), Vector3(0, 1.0, 0), Color(0.15, 0.15, 0.17))
	add_box(desk, Vector3(3.4, 0.05, 2), Vector3(0, 2.6, -0.3), Color(0.2, 0.22, 0.2))
	for x in [-1.0, 0.0, 1.0]:
		add_box(desk, Vector3(0.8, 0.5, 0.05), Vector3(x, 1.35, 0.3), Color(0.3, 0.5, 0.9), 2.0)
	add_light(desk, Vector3(0, 1.4, -0.4), Color(0.4, 0.6, 1), 1.5, 3.0)
	return desk


## A chain fence along +X: posts, rails and a see-through mesh.
static func fence(length: float) -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(length, 2.4, 0.02), Vector3(0, 1.2, 0), Color(0.6, 0.6, 0.65, 0.3))
	add_box(result, Vector3(length, 0.06, 0.06), Vector3(0, 2.4, 0), Color(0.5, 0.5, 0.55))
	for i in int(length / 3.0) + 1:
		add_box(result, Vector3(0.08, 2.4, 0.08), Vector3(-length / 2 + i * 3.0, 1.2, 0), Color(0.5, 0.5, 0.55))
	return result


## Flames, smoke, embers and their light. The cutscene makes lights in the "flicker" group flicker.
## "size" scales the whole fire: 1 is a car fire, 4 a burning building.
static func fire(size := 1.0) -> Node3D:
	var result := Node3D.new()
	# Glowing coals at the base.
	for i in 4:
		var coal := add_box(result, Vector3(0.7, 0.25, 0.6) * size, Vector3(randf_range(-0.8, 0.8), 0.1, randf_range(-0.6, 0.6)) * size, Color(1, 0.3, 0.05), 4.0)
		coal.rotation.y = randf() * PI
	add_flames(result, Vector3(0, 0.4 * size, 0), Vector3(1.6, 0.4, 1.2) * size, size)
	add_smoke(result, Vector3(0, 2.0 * size, 0), Vector3(1.2, 0.5, 1.2) * size, size, Color(0.1, 0.08, 0.07))
	add_embers(result, Vector3(0, 1.5 * size, 0), Vector3(2, 1, 2) * size)
	var light := add_light(result, Vector3(0, 1.5 * size, 0), Color(1, 0.5, 0.15), 6.0, 10.0 + 8.0 * size)
	light.add_to_group("flicker")
	return result


## Helix Retrieval's van: matte black, no plates. Long side along X.
static func van() -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(5.2, 2.1, 2.2), Vector3(0, 1.4, 0), Color(0.03, 0.03, 0.035))
	add_box(result, Vector3(1.2, 0.8, 2.1), Vector3(2.4, 2.0, 0), Color(0.05, 0.06, 0.08))
	for x in [-1.8, 1.8]:
		for z in [-1.1, 1.1]:
			add_box(result, Vector3(0.7, 0.7, 0.25), Vector3(x, 0.35, z), Color(0.02, 0.02, 0.02))
	add_box(result, Vector3(0.05, 0.08, 1.6), Vector3(2.62, 1.2, 0), MAGENTA, 3.0)
	return result


## The garage's roll-up shutter, filling the doorway. "open" lifts it (0 closed, 1 fully open).
## "hole" cuts a door-sized hole in the middle, the way Retrieval came in.
## "cutting" shows that hole being cut: a white-hot line half way round it, throwing sparks.
static func shutter(open: float, hole: bool, cutting := false) -> Node3D:
	var result := Node3D.new()
	var height := 4.2 * (1.0 - open)
	var steel := Color(0.25, 0.26, 0.28)
	if not hole:
		add_box(result, Vector3(6.2, height, 0.06), Vector3(0, 4.2 - height / 2, 0), steel)
	else:
		add_box(result, Vector3(2.2, 4.2, 0.06), Vector3(-2.0, 2.1, 0), steel)
		add_box(result, Vector3(2.2, 4.2, 0.06), Vector3(2.0, 2.1, 0), steel)
		add_box(result, Vector3(1.8, 1.8, 0.06), Vector3(0, 3.3, 0), steel)
		# The cut edge still glows white-hot.
		add_box(result, Vector3(1.9, 0.05, 0.08), Vector3(0, 2.4, 0), Color(1, 0.7, 0.3), 6.0)
		add_box(result, Vector3(0.05, 2.4, 0.08), Vector3(-0.92, 1.2, 0), Color(1, 0.7, 0.3), 6.0)
		add_box(result, Vector3(0.05, 2.4, 0.08), Vector3(0.92, 1.2, 0), Color(1, 0.7, 0.3), 6.0)
	for i in int(height / 0.3):
		add_box(result, Vector3(6.2 if not hole else 0.0, 0.02, 0.08), Vector3(0, 4.2 - i * 0.3, 0), steel.darkened(0.3))
	if cutting:
		add_box(result, Vector3(0.05, 1.6, 0.1), Vector3(-0.92, 1.6, 0), Color(1, 0.85, 0.6), 8.0)
		add_box(result, Vector3(1.0, 0.05, 0.1), Vector3(-0.42, 2.4, 0), Color(1, 0.85, 0.6), 8.0)
		add_sparks(result, Vector3(0.08, 2.4, 0.1), Color(1, 0.8, 0.5))
		var torch := add_light(result, Vector3(0.08, 2.4, 0.6), Color(1, 0.8, 0.6), 6.0, 8.0)
		torch.add_to_group("flicker")
	return result


## Wreckage on the garage floor after the fight.
static func debris() -> Node3D:
	var result := Node3D.new()
	for i in 14:
		var piece := add_box(result, Vector3(randf_range(0.2, 0.9), 0.06, randf_range(0.2, 0.7)),
				Vector3(randf_range(-4, 4), 0.05, randf_range(-3, 3)), Color(0.2, 0.2, 0.22))
		piece.rotation = Vector3(randf() * 0.3, randf() * PI, randf() * 0.3)
	add_box(result, Vector3(1.6, 0.01, 1.2), Vector3(-1.2, 0.01, 0.6), Color(0.05, 0.03, 0.03))
	return result


## The circuit's big screen, showing one message in calm white.
static func big_screen(text: String) -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(16, 6, 0.3), Vector3.ZERO, Color(0.9, 0.92, 1), 1.5)
	var words := floating_text(text, Color(0.05, 0.05, 0.1), 0.02)
	words.position.z = 0.2
	result.add_child(words)
	return result


static func floating_text(text: String, color: Color, size: float) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.modulate = color
	label.pixel_size = size
	label.font_size = 64
	label.outline_size = 0
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.width = 900
	return label


## Overclock's friendly logo from the Helix ad: a circle of traffic-light colours.
static func overclock_logo() -> Node3D:
	var result := Node3D.new()
	var colors := [Color(1, 0.2, 0.2), Color(1, 0.75, 0.1), Color(0.2, 1, 0.4)]
	for i in 12:
		var angle := i * TAU / 12
		add_box(result, Vector3(0.9, 0.9, 0.2), Vector3(cos(angle) * 4, sin(angle) * 4, 0), colors[i % 3], 4.0)
	return result


static func point_light(color: Color, energy: float, light_range: float) -> Node3D:
	var result := Node3D.new()
	add_light(result, Vector3.ZERO, color, energy, light_range)
	return result


static func sun() -> Node3D:
	var light := DirectionalLight3D.new()
	light.light_color = Color(1, 0.95, 0.85)
	light.light_energy = 0.9
	light.shadow_enabled = true
	light.rotation_degrees = Vector3(-40, 30, 0)
	var result := Node3D.new()
	result.add_child(light)
	return result


## The kitchen in the Helix ad: white, spotless, a window full of towers
## and a Helix Flux cell set into the wall like a fireplace. "cell" is the cell's colour.
static func kitchen(cell: Color) -> Node3D:
	var room := Node3D.new()
	var white := Color(0.78, 0.78, 0.8)
	add_box(room, Vector3(12, 0.2, 10), Vector3(0, -0.1, 0), Color(0.85, 0.85, 0.88))
	add_box(room, Vector3(12, 5, 0.2), Vector3(0, 2.5, -4), white)
	add_box(room, Vector3(0.2, 5, 10), Vector3(-6, 2.5, 1), white)
	# The window and the Crown's towers outside it.
	add_box(room, Vector3(5, 3, 0.05), Vector3(-2.5, 2.4, -3.88), Color(0.7, 0.85, 1), 1.2)
	for i in 6:
		add_box(room, Vector3(0.5, randf_range(1.2, 2.6), 0.04), Vector3(-4.5 + i * 0.8, 1.3 + randf() * 0.5, -3.85), Color(0.9, 0.95, 1), 2.0)
	# Counter, stools and a bowl of fruit no one eats.
	add_box(room, Vector3(3, 1, 1), Vector3(2.5, 0.5, -2.5), white)
	add_box(room, Vector3(3.1, 0.06, 1.1), Vector3(2.5, 1.03, -2.5), Color(0.75, 0.75, 0.78))
	add_box(room, Vector3(0.4, 0.15, 0.4), Vector3(2.2, 1.12, -2.5), Color(1, 0.55, 0.2))
	# The Flux cell in the wall.
	add_box(room, Vector3(1.6, 1.2, 0.3), Vector3(2.5, 2.6, -3.85), Color(0.85, 0.85, 0.88))
	add_box(room, Vector3(1.3, 0.9, 0.32), Vector3(2.5, 2.6, -3.85), cell, 5.0)
	add_light(room, Vector3(2.5, 2.6, -3.2), cell, 2.0, 5.0)
	var logo := floating_text("HELIX", Color(0.75, 0.1, 0.4), 0.012)
	logo.position = Vector3(2.5, 3.6, -3.88)
	room.add_child(logo)
	add_light(room, Vector3(0, 4.5, 2), Color(1, 0.95, 0.88), 1.2, 14.0)
	return room


## A row of traffic signals along +X. The cutscene pulses their lights one after another.
static func signals(count: int, spacing: float) -> Node3D:
	var result := Node3D.new()
	for i in count:
		var x := i * spacing
		add_box(result, Vector3(0.15, 4, 0.15), Vector3(x, 2, 0), Color(0.1, 0.1, 0.12))
		add_box(result, Vector3(0.4, 1, 0.3), Vector3(x, 4.2, 0), Color(0.05, 0.05, 0.06))
		add_box(result, Vector3(0.25, 0.25, 0.05), Vector3(x, 4.4, 0.16), MAGENTA, 4.0)
		var light := add_light(result, Vector3(x, 4.4, 0.6), MAGENTA, 0.0, 6.0)
		light.add_to_group("wave")
		light.set_meta("delay", i * 0.15)
	return result


## Flux under the harbour: veins of liquid light, cyan and gold, running through dark rock.
static func flux_veins() -> Node3D:
	var rock := Node3D.new()
	add_box(rock, Vector3(44, 18, 1), Vector3(0, 2.0, -3.4), Color(0.2, 0.17, 0.18))
	for row in 9:
		add_rock(rock, Vector3(-16, -1.4 + row * 1.05, -2.9), Vector3(16, -1.4 + row * 1.05, -2.9), 1.0, Color(0.36, 0.31, 0.3))
	# The floor of the working, and the miners' timber props.
	add_box(rock, Vector3(36, 0.3, 8), Vector3(0, -1.65, 0), Color(0.22, 0.17, 0.14))
	for x in [-7.5, 7.5]:
		add_box(rock, Vector3(0.45, 6, 0.45), Vector3(x, 1.5, -1.6), Color(0.45, 0.3, 0.17))
	add_box(rock, Vector3(16, 0.45, 0.45), Vector3(0, 4.7, -1.6), Color(0.45, 0.3, 0.17))
	# Oil lamps on the props.
	for x in [-7.1, 7.1]:
		add_box(rock, Vector3(0.2, 0.3, 0.2), Vector3(x, 1.6, -1.3), Color(1, 0.7, 0.3), 5.0)
		add_light(rock, Vector3(x, 1.6, -0.6), Color(1, 0.65, 0.3), 3.0, 8.0)
	for x in [-11.0, 0.0, 11.0]:
		add_light(rock, Vector3(x, 1.5, 0.5), Color(0.45, 0.65, 1), 1.5, 10.0)
	var veins := [
		[Vector3(-4, 0.2, -1.9), Vector3(3.5, 0.08, 0.1), 25.0, Color(0, 0.9, 1)],
		[Vector3(-1, 1.4, -1.9), Vector3(4.5, 0.06, 0.1), -15.0, Color(1, 0.75, 0.2)],
		[Vector3(2.5, 0.6, -1.9), Vector3(3.0, 0.07, 0.1), 40.0, Color(0, 0.9, 1)],
		[Vector3(0.5, 2.6, -1.9), Vector3(5.0, 0.05, 0.1), 8.0, Color(0, 0.9, 1)],
		[Vector3(-3, 2.2, -1.9), Vector3(2.5, 0.06, 0.1), -35.0, Color(1, 0.75, 0.2)],
		[Vector3(4, 2.0, -1.9), Vector3(2.0, 0.05, 0.1), -20.0, Color(1, 0.75, 0.2)],
	]
	for vein in veins:
		var piece := add_box(rock, vein[1], vein[0], vein[3], 6.0)
		piece.rotation_degrees.z = vein[2]
	add_light(rock, Vector3(-1, 1.2, -1.2), Color(0, 0.9, 1), 3.0, 6.0)
	add_light(rock, Vector3(1.5, 1.8, -1.2), Color(1, 0.7, 0.2), 2.0, 5.0)
	# Finer veins branching through the stone, and layers of rock.
	for i in 18:
		add_vein(rock, Vector3(randf_range(-6, 6), randf_range(-1, 3.8), -1.95), Vector3(randf_range(-1, 1), randf_range(-0.6, 0.6), 0),
				CYAN if i % 3 else Color(1, 0.75, 0.2), 5)
	for i in 5:
		add_box(rock, Vector3(32, 0.08, 0.2), Vector3(0, -1 + i * 1.1, -1.98), Color(0.24, 0.2, 0.2))
	# Black harbour water above the rock, with the seabed between them.
	add_box(rock, Vector3(44, 0.6, 1.4), Vector3(0, 7.9, -2.3), Color(0.2, 0.15, 0.12))
	add_box(rock, Vector3(44, 6, 1), Vector3(0, 11.2, -2.5), Color(0.02, 0.09, 0.16), 0.6)
	add_particles(rock, Vector3(0, 9, -1.8), Vector3(30, 2.5, 0.3), 120, material(Color(0.5, 0.8, 1), 1.0), Vector3.ONE * 0.05, Vector3(0, 0.3, 0), 6.0)
	return rock


## The Foundry Guild's forge hall: brass furnaces, crucibles of glowing Flux, gold sigils.
static func forge() -> Node3D:
	var hall := Node3D.new()
	add_box(hall, Vector3(16, 0.1, 12), Vector3(0, -0.05, 0), Color(0.18, 0.12, 0.08))
	add_box(hall, Vector3(16, 8, 0.4), Vector3(0, 4, -5), Color(0.35, 0.24, 0.12))
	for x in [-5.0, 0.0, 5.0]:
		add_box(hall, Vector3(2.2, 3.5, 1.6), Vector3(x, 1.75, -3.8), Color(0.55, 0.38, 0.15))
		add_box(hall, Vector3(1.2, 0.9, 0.1), Vector3(x, 1.2, -2.95), Color(1, 0.55, 0.1), 5.0)
		add_box(hall, Vector3(0.6, 0.6, 0.02), Vector3(x, 2.8, -2.98), Color(1, 0.8, 0.3), 3.0)
		add_light(hall, Vector3(x, 1.4, -2.4), Color(1, 0.55, 0.15), 4.0, 6.0)
	for spot in [Vector3(-1.8, 0, 0.2), Vector3(0.9, 0, 0.8), Vector3(2.4, 0, -0.6)]:
		var crucible := MeshInstance3D.new()
		var pot := CylinderMesh.new()
		pot.top_radius = 0.35
		pot.bottom_radius = 0.25
		pot.height = 0.5
		pot.material = material(Color(0.5, 0.35, 0.12))
		crucible.mesh = pot
		crucible.position = spot + Vector3(0, 0.25, 0)
		hall.add_child(crucible)
		add_box(hall, Vector3(0.5, 0.02, 0.5), spot + Vector3(0, 0.5, 0), Color(0, 0.9, 1), 6.0)
	return hall


## Marr's Guild crucible: a brass drum ringed with gold sigils, with four element vials.
## "glow" colours the rings, such as orange while an Ember infusion heats up.
static func crucible(glow: Color) -> Node3D:
	var result := Node3D.new()
	var drum := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = 0.55
	shape.bottom_radius = 0.48
	shape.height = 0.9
	shape.material = material(Color(0.6, 0.42, 0.16))
	drum.mesh = shape
	drum.position.y = 0.45
	result.add_child(drum)
	for i in 4:
		var ring := MeshInstance3D.new()
		var band := TorusMesh.new()
		band.inner_radius = 0.5 + i * 0.012
		band.outer_radius = 0.53 + i * 0.012
		band.material = material(glow, 3.0)
		ring.mesh = band
		ring.position.y = 0.2 + i * 0.18
		result.add_child(ring)
	var vial_colors := [Color(1, 0.5, 0.15), Color(0.6, 0.85, 1), Color(0.7, 0.4, 1), Color(0.5, 0.5, 0.52)]
	for i in 4:
		var angle := i * TAU / 5.0
		add_box(result, Vector3(0.07, 0.16, 0.07), Vector3(cos(angle) * 0.45, 0.98, sin(angle) * 0.45), vial_colors[i], 3.0)
	add_light(result, Vector3(0, 1.3, 0), glow, 1.5, 3.0)
	return result


## Act 5's snowglobe: a glass ball with a tiny glowing city inside, on a dark base.
## "size" is the ball's radius. A cracked one shows lines of cyan light on the glass.
static func snowglobe(size: float, cracked: bool) -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(size * 1.6, size * 0.4, size * 1.6), Vector3(0, size * 0.2, 0), Color(0.08, 0.08, 0.1))
	var ball := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = size
	sphere.height = size * 2.0
	sphere.material = material(Color(0.85, 0.95, 1, 0.25), 0.1)
	ball.mesh = sphere
	ball.position.y = size * 1.3
	result.add_child(ball)
	# The city inside: a few towers, the tallest one red-magenta like Helix Tower.
	for i in 7:
		var angle := i * TAU / 7.0
		var height := size * (0.25 + (i % 3) * 0.15)
		var spot := Vector3(cos(angle) * size * 0.45, size * 0.55 + height / 2.0, sin(angle) * size * 0.45)
		add_box(result, Vector3(size * 0.14, height, size * 0.14), spot, Color(1, 0.85, 0.6), 1.0)
	add_box(result, Vector3(size * 0.16, size * 0.7, size * 0.16), Vector3(0, size * 0.9, 0), MAGENTA, 1.5)
	if cracked:
		for i in 3:
			var crack := add_box(result, Vector3(size * 0.03, size * 1.2, size * 0.03), Vector3(0, size * 1.3, 0), CYAN, 6.0)
			crack.rotation = Vector3(0.4 * i, i * 1.1, 0.7)
			crack.position += Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * size * 0.95
	add_light(result, Vector3(0, size * 1.3, 0), Color(1, 1, 1), 0.3, size * 8.0)
	return result


# Shared pieces for the bigger sets below.

## Neon colours for the Kettle's signs and windows, so no two streets glow the same.
const NEON := [Color(1, 0.1, 0.55), Color(0, 0.9, 1), Color(1, 0.65, 0.15), Color(0.3, 1, 0.45), Color(0.65, 0.3, 1), Color(1, 0.25, 0.2)]
const BRASS := Color(0.62, 0.43, 0.17)
const IRON := Color(0.16, 0.15, 0.15)

## Window pictures already made, by their colours, so a street of buildings shares one.
static var window_pictures := {}


static func add_cylinder(parent: Node3D, radius: float, height: float, position: Vector3, color: Color, glow := 0.0, sides := 16) -> MeshInstance3D:
	return add_cone(parent, radius, radius, height, position, color, glow, sides)


## A cylinder that narrows to `top` at the top: roofs, spires, lamp shades.
static func add_cone(parent: Node3D, bottom: float, top: float, height: float, position: Vector3, color: Color, glow := 0.0, sides := 16) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = sides
	mesh.material = material(color, glow)
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	parent.add_child(instance)
	return instance


static func add_text(parent: Node3D, text: String, position: Vector3, color: Color, size: float) -> Label3D:
	var label := floating_text(text, color, size)
	label.position = position
	parent.add_child(label)
	return label


## A building front: a dark wall covered in a grid of windows, some lit in `colors`.
## The windows tile across any box, so one material dresses a whole street.
static func facade(wall: Color, colors: Array, lit_share := 0.45) -> StandardMaterial3D:
	var key := "%s %s %s" % [wall, colors, lit_share]
	if window_pictures.has(key):
		return window_pictures[key]
	var image := Image.create(64, 64, false, Image.FORMAT_RGB8)
	image.fill(Color.BLACK)
	var frames := Image.create(64, 64, false, Image.FORMAT_RGB8)
	frames.fill(wall)
	for row in 4:
		for column in 4:
			var window := Rect2i(column * 16 + 3, row * 16 + 4, 10, 8)
			frames.fill_rect(window, wall.darkened(0.6))
			if randf() < lit_share:
				var lit: Color = colors[randi() % colors.size()]
				image.fill_rect(window, lit * randf_range(0.45, 1.0))
	var result := StandardMaterial3D.new()
	result.albedo_texture = ImageTexture.create_from_image(frames)
	result.emission_enabled = true
	result.emission_texture = ImageTexture.create_from_image(image)
	result.emission_energy_multiplier = 2.5
	result.roughness = 0.85
	# One window every 3 metres, wherever the box is.
	result.uv1_triplanar = true
	result.uv1_world_triplanar = true
	result.uv1_scale = Vector3.ONE / 12.0
	window_pictures[key] = result
	return result


## Clean glass for the Crown's towers: pale, shiny, with thin white frames.
static func glass(tint: Color) -> StandardMaterial3D:
	var key := "glass %s" % tint
	if window_pictures.has(key):
		return window_pictures[key]
	var image := Image.create(32, 32, false, Image.FORMAT_RGB8)
	image.fill(tint)
	image.fill_rect(Rect2i(0, 0, 32, 2), Color(0.97, 0.98, 1))
	image.fill_rect(Rect2i(0, 0, 2, 32), Color(0.97, 0.98, 1))
	var result := StandardMaterial3D.new()
	result.albedo_texture = ImageTexture.create_from_image(image)
	result.metallic = 0.7
	result.roughness = 0.06
	result.uv1_triplanar = true
	result.uv1_world_triplanar = true
	result.uv1_scale = Vector3.ONE / 4.0
	window_pictures[key] = result
	return result


## A cloud of small moving bits: rain, sparks, embers, dust. They start inside `area`
## around `position` and fly at `velocity`.
static func add_particles(parent: Node3D, position: Vector3, area: Vector3, amount: int, look: Material,
		size: Vector3, velocity: Vector3, lifetime: float) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.position = position
	particles.amount = amount
	particles.lifetime = lifetime
	particles.preprocess = lifetime
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.emission_box_extents = area / 2.0
	particles.direction = velocity.normalized()
	particles.spread = 10.0
	particles.initial_velocity_min = velocity.length() * 0.7
	particles.initial_velocity_max = velocity.length() * 1.2
	particles.gravity = Vector3.ZERO
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = look
	particles.mesh = mesh
	parent.add_child(particles)
	return particles


## A soft, camera-facing puff for smoke, steam and flames. It fades out as it rises.
static func puff(color: Color, glow: float) -> StandardMaterial3D:
	var result := material(Color(color, 1.0), glow)
	result.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	result.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	result.vertex_color_use_as_albedo = true
	result.albedo_texture = soft_dot()
	return result


## A round dot that fades out at its edge, so puffs don't show as squares.
static func soft_dot() -> GradientTexture2D:
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	var picture := GradientTexture2D.new()
	picture.gradient = fade
	picture.fill = GradientTexture2D.FILL_RADIAL
	picture.fill_from = Vector2(0.5, 0.5)
	picture.fill_to = Vector2(0.5, 0.0)
	return picture


static func add_puffs(parent: Node3D, position: Vector3, area: Vector3, amount: int, look: Material, size: float,
		rise: float, lifetime: float, start: Color) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.position = position
	particles.amount = amount
	particles.lifetime = lifetime
	particles.preprocess = lifetime
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.emission_box_extents = area / 2.0
	particles.direction = Vector3.UP
	particles.spread = 15.0
	particles.initial_velocity_min = rise * 0.7
	particles.initial_velocity_max = rise * 1.3
	particles.gravity = Vector3.ZERO
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.4
	var fade := Gradient.new()
	fade.set_color(0, start)
	fade.set_color(1, Color(start, 0.0))
	particles.color_ramp = fade
	var mesh := QuadMesh.new()
	mesh.size = Vector2(size, size)
	mesh.material = look
	particles.mesh = mesh
	parent.add_child(particles)
	return particles


static func add_flames(parent: Node3D, position: Vector3, area: Vector3, size: float) -> void:
	add_puffs(parent, position, area, int(30 * size) + 10, puff(Color(1, 0.36, 0.06), 1.6), 0.7 * size, 2.2 * sqrt(size), 0.9, Color(1, 0.75, 0.35, 0.7))


static func add_smoke(parent: Node3D, position: Vector3, area: Vector3, size: float, color: Color) -> void:
	add_puffs(parent, position, area, int(14 * size) + 6, puff(color, 0.0), 2.2 * size, 1.6 * sqrt(size), 6.0, Color(1, 1, 1, 0.55))


static func add_embers(parent: Node3D, position: Vector3, area: Vector3) -> void:
	add_particles(parent, position, area, int(area.x * area.z * 3.0) + 10, material(Color(1, 0.55, 0.15), 8.0),
			Vector3.ONE * 0.05, Vector3(0.3, 2.0, 0.2), 3.0)


static func add_sparks(parent: Node3D, position: Vector3, color: Color) -> void:
	var sparks := add_particles(parent, position, Vector3.ONE * 0.2, 40, material(color, 3.0), Vector3(0.01, 0.01, 0.1), Vector3(0, 3, 0), 0.6)
	sparks.spread = 70.0
	sparks.gravity = Vector3(0, -9.8, 0)


## Rain falling through a box of `area`, from its top.
static func add_rain(parent: Node3D, area: Vector3) -> void:
	var drops := int(clampf(area.x * area.z * 0.6, 200, 2500))
	var rain_look := material(Color(0.7, 0.8, 1, 0.45), 0.6)
	# Drops right in front of the lens would show as fat blue bars, so they fade out.
	rain_look.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	rain_look.distance_fade_min_distance = 2.0
	rain_look.distance_fade_max_distance = 4.0
	add_particles(parent, Vector3(0, area.y, 0), Vector3(area.x, 2, area.z), drops, rain_look, Vector3(0.015, 0.5, 0.015),
			Vector3(0.6, -16, 0), (area.y + 2.0) / 16.0)


## A Guild sigil: rings, spokes and a triangle of glowing gold, facing +Z.
static func sigil(radius: float, color: Color) -> Node3D:
	var result := Node3D.new()
	for ring_size in [1.0, 0.62]:
		var ring := MeshInstance3D.new()
		var band := TorusMesh.new()
		band.inner_radius = radius * ring_size - radius * 0.05
		band.outer_radius = radius * ring_size
		band.material = material(color, 5.0)
		ring.mesh = band
		ring.rotation.x = PI / 2
		result.add_child(ring)
	for i in 6:
		var spoke := add_box(result, Vector3(radius * 0.04, radius * 0.4, radius * 0.04), Vector3.ZERO, color, 5.0)
		spoke.rotation.z = i * TAU / 6.0
		spoke.position = Vector3(sin(-spoke.rotation.z), cos(spoke.rotation.z), 0) * radius * 0.81
	for i in 3:
		var side := add_box(result, Vector3(radius * 0.94, radius * 0.04, radius * 0.04), Vector3.ZERO, color, 5.0)
		var angle := i * TAU / 3.0
		side.rotation.z = angle
		side.position = Vector3(-sin(angle), -cos(angle), 0) * radius * -0.27
	return result


## An iron bowl of burning coals on a stand, with its warm light.
static func brazier(parent: Node3D, position: Vector3) -> void:
	add_cylinder(parent, 0.08, 0.9, position + Vector3(0, 0.45, 0), IRON)
	add_cone(parent, 0.18, 0.45, 0.3, position + Vector3(0, 1.0, 0), IRON)
	add_cylinder(parent, 0.36, 0.06, position + Vector3(0, 1.15, 0), Color(1, 0.4, 0.05), 4.0)
	add_flames(parent, position + Vector3(0, 1.25, 0), Vector3(0.4, 0.1, 0.4), 0.4)
	add_light(parent, position + Vector3(0, 1.9, 0), Color(1, 0.55, 0.2), 2.5, 8.0)


## A forge mouth built into a wall, facing +Z: brick hood, glowing opening and light.
static func furnace(parent: Node3D, position: Vector3) -> void:
	var brick := Color(0.42, 0.2, 0.12)
	for x in [-1.05, 1.05]:
		add_box(parent, Vector3(0.5, 2.0, 0.8), position + Vector3(x, 1.0, 0), brick)
	add_box(parent, Vector3(2.6, 0.5, 0.9), position + Vector3(0, 2.25, 0), brick.darkened(0.2))
	add_cone(parent, 1.1, 0.4, 1.6, position + Vector3(0, 3.3, 0), BRASS.darkened(0.3))
	add_box(parent, Vector3(1.6, 1.2, 0.1), position + Vector3(0, 0.8, -0.3), Color(1, 0.45, 0.08), 3.0)
	add_flames(parent, position + Vector3(0, 0.4, 0), Vector3(1.2, 0.1, 0.2), 0.45)
	add_light(parent, position + Vector3(0, 1.2, 1.0), Color(1, 0.5, 0.15), 3.0, 8.0)


## A Guild sigil burning on a wall, turned "yaw" degrees to face into the room.
static func wall_sigil(parent: Node3D, position: Vector3, yaw: float, radius: float, color: Color) -> void:
	var mark := sigil(radius, color)
	mark.position = position
	mark.rotation_degrees.y = yaw
	parent.add_child(mark)
	add_light(mark, Vector3(0, 0, 0.5), color, 0.8, radius * 4.0)


# What a place gains when it is used as a film set: more light and more to look at.

## The sealed forge (18 x 18 m): furnaces, braziers and burning sigils.
static func forge_fittings() -> Node3D:
	var result := Node3D.new()
	for x in [-4.8, 4.8]:
		furnace(result, Vector3(x, 0, -8.4))
	for x in [-6.6, 6.6]:
		for z in [-5.5, 3.5]:
			brazier(result, Vector3(x, 0, z))
	for x in [-7.2, -2.2, 2.2, 7.2]:
		wall_sigil(result, Vector3(x, 4.0, -8.85), 0.0, 0.8, Color(1, 0.72, 0.25))
	for z in [-4.0, 2.0]:
		wall_sigil(result, Vector3(-8.85, 3.8, z), 90.0, 0.7, Color(1, 0.72, 0.25))
		wall_sigil(result, Vector3(8.85, 3.8, z), -90.0, 0.7, Color(1, 0.72, 0.25))
	add_light(result, Vector3(0, 7.5, 2), Color(1, 0.78, 0.55), 1.6, 18.0)
	add_embers(result, Vector3(0, 2, -5), Vector3(12, 2, 5))
	return result


## The foundry ruins (24 x 56 m): braziers down the hall and sigils on the pillars.
static func ruin_fittings() -> Node3D:
	var result := Node3D.new()
	for z in [20.0, 6.0, -8.0, -22.0]:
		for x in [-6.5, 6.5]:
			brazier(result, Vector3(x, 0, z))
		wall_sigil(result, Vector3(-8.3, 3.2, z - 4.0), 90.0, 0.8, Color(1, 0.72, 0.25))
		wall_sigil(result, Vector3(8.3, 3.2, z - 4.0), -90.0, 0.8, Color(1, 0.72, 0.25))
		add_light(result, Vector3(0, 8, z), Color(1, 0.75, 0.5), 1.2, 16.0)
	return result


## A lit vault in the old lab, facing +Z: a steel frame round a pale window with a sample inside.
static func vault(parent: Node3D, position: Vector3) -> void:
	var steel := Color(0.36, 0.4, 0.45)
	add_box(parent, Vector3(2.0, 2.8, 0.25), position + Vector3(0, 1.4, 0), steel)
	add_box(parent, Vector3(1.5, 1.9, 0.05), position + Vector3(0, 1.55, 0.14), Color(0.35, 0.65, 0.8), 0.5)
	for y in [1.0, 1.7, 2.4]:
		add_box(parent, Vector3(1.6, 0.06, 0.1), position + Vector3(0, y, 0.18), steel.darkened(0.3))
		add_box(parent, Vector3(0.35, 0.25, 0.1), position + Vector3(0.3 - y * 0.25, y + 0.16, 0.18), BRASS)
	add_box(parent, Vector3(0.5, 0.1, 0.06), position + Vector3(0, 0.35, 0.15), Color(1, 0.6, 0.2), 3.0)
	add_light(parent, position + Vector3(0, 1.6, 0.9), Color(0.55, 0.8, 1), 0.8, 4.0)


## A work lamp on a tripod, its lit face towards +Z.
static func work_lamp(parent: Node3D, position: Vector3, yaw: float) -> void:
	var lamp := Node3D.new()
	lamp.position = position
	lamp.rotation_degrees.y = yaw
	parent.add_child(lamp)
	add_cylinder(lamp, 0.04, 1.9, Vector3(0, 0.95, 0), IRON)
	for angle in [0.0, 120.0, 240.0]:
		var leg := add_box(lamp, Vector3(0.05, 0.05, 0.7), Vector3.ZERO, IRON)
		leg.rotation_degrees.y = angle
		leg.position = leg.basis.z * 0.3 + Vector3(0, 0.05, 0)
	add_box(lamp, Vector3(0.6, 0.4, 0.2), Vector3(0, 2.05, 0), Color(0.75, 0.55, 0.12))
	add_box(lamp, Vector3(0.5, 0.3, 0.02), Vector3(0, 2.05, 0.11), Color(1, 0.88, 0.65), 4.0)
	add_light(lamp, Vector3(0, 2.0, 0.6), Color(1, 0.86, 0.65), 2.2, 8.0)


## Marr's old lab (16 x 16 m): lit vaults, work lamps, shelves of jars and ceiling strips.
static func lab_fittings() -> Node3D:
	var result := Node3D.new()
	for x in [-5.8, -3.2, 3.2, 5.8]:
		vault(result, Vector3(x, 0, -7.75))
	wall_sigil(result, Vector3(0, 3.3, -7.85), 0.0, 0.9, Color(1, 0.72, 0.25))
	work_lamp(result, Vector3(-5.2, 0, -5.2), 45.0)
	work_lamp(result, Vector3(5.6, 0, -2.0), -70.0)
	work_lamp(result, Vector3(-5.6, 0, 3.5), 120.0)
	for y in [1.3, 2.2, 3.1]:
		add_box(result, Vector3(0.4, 0.08, 5.0), Vector3(7.7, y, 1.0), IRON.lightened(0.2))
		for i in 9:
			var glow: Color = [CYAN, Color(1, 0.7, 0.2), Color(0.5, 1, 0.6)][(i + int(y)) % 3]
			add_cylinder(result, 0.11, 0.34, Vector3(7.65, y + 0.22, -1.2 + i * 0.55), glow, 1.2, 10)
	for x in [-4.0, 4.0]:
		add_box(result, Vector3(0.25, 0.05, 9.0), Vector3(x, 4.93, -1.0), Color(0.8, 0.88, 1), 3.0)
	add_light(result, Vector3(-4, 3.8, 1), Color(0.65, 0.75, 1), 1.0, 10.0)
	add_light(result, Vector3(4, 3.8, -3), Color(0.65, 0.75, 1), 1.0, 10.0)
	return result


## The Heart of the Globe (16 x 14 m): burning sigils and lines of light up the walls.
static func globe_fittings() -> Node3D:
	var result := Node3D.new()
	wall_sigil(result, Vector3(-4.6, 2.4, -6.85), 0.0, 1.3, CYAN)
	wall_sigil(result, Vector3(4.6, 2.4, -6.85), 0.0, 1.3, MAGENTA)
	for z in [-3.5, 1.5]:
		wall_sigil(result, Vector3(-7.85, 2.6, z), 90.0, 0.9, CYAN)
		wall_sigil(result, Vector3(7.85, 2.6, z), -90.0, 0.9, MAGENTA)
	for i in 9:
		var color := CYAN if i < 4 else MAGENTA
		add_box(result, Vector3(0.05, 6, 0.05), Vector3(-7.6 + i * 1.9, 3, -6.9), color, 2.0)
	add_light(result, Vector3(0, 5, 1), Color(0.6, 0.7, 1), 1.2, 14.0)
	return result


## A rough wall of rock chunks along a line, for mine tunnels and cave walls.
static func add_rock(parent: Node3D, from: Vector3, to: Vector3, chunk: float, color: Color) -> void:
	var count := int(from.distance_to(to) / (chunk * 0.6)) + 1
	for i in count:
		var spot := from.lerp(to, float(i) / count)
		var piece := add_box(parent, Vector3(randf_range(0.8, 1.4), randf_range(0.8, 1.4), randf_range(0.8, 1.4)) * chunk,
				spot + Vector3(randf_range(-0.2, 0.2), randf_range(-0.2, 0.2), randf_range(-0.2, 0.2)) * chunk, color * randf_range(0.8, 1.2))
		piece.rotation = Vector3(randf(), randf(), randf()) * 0.8


## A crooked vein of Flux: a chain of glowing segments wandering from `start`.
static func add_vein(parent: Node3D, start: Vector3, direction: Vector3, color: Color, pieces: int) -> void:
	var spot := start
	for i in pieces:
		var step := (direction + Vector3(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5), randf_range(-0.3, 0.3))).normalized() * randf_range(0.4, 0.8)
		var piece := add_box(parent, Vector3(0.07, 0.07, step.length()), spot + step / 2.0, color, 7.0)
		piece.basis = Basis.looking_at(step, Vector3.UP if absf(step.normalized().y) < 0.95 else Vector3.RIGHT)
		spot += step


## Mostly a box with a glowing slot, for signs, screens and lamps.
static func add_neon_sign(parent: Node3D, size: Vector3, position: Vector3, color: Color) -> void:
	add_box(parent, size + Vector3(0.1, 0.1, 0.0), position, Color(0.05, 0.05, 0.06))
	add_box(parent, size, position + Vector3(0, 0, 0.03), color, 6.0)


# The sets of the "Neon Harbor" video, in story order.

## Two hundred years ago: a timber-propped mine tunnel running along -Z from the camera,
## with Flux veins in the walls, oil lamps, a mine cart, a bucket of poured Flux at
## (0.3, 0, -2.6) and a steam piston at (-2, 0, -8) that has just started to pump.
static func mine() -> Node3D:
	var tunnel := Node3D.new()
	var rock := Color(0.2, 0.16, 0.13)
	add_box(tunnel, Vector3(9, 0.3, 32), Vector3(0, -0.15, -10), Color(0.13, 0.1, 0.08))
	add_rock(tunnel, Vector3(-3.4, 1.0, 5), Vector3(-3.4, 1.0, -24), 1.8, rock)
	add_rock(tunnel, Vector3(-3.2, 3.0, 5), Vector3(-3.2, 3.0, -24), 1.8, rock)
	add_rock(tunnel, Vector3(3.4, 1.0, 5), Vector3(3.4, 1.0, -24), 1.8, rock)
	add_rock(tunnel, Vector3(3.2, 3.0, 5), Vector3(3.2, 3.0, -24), 1.8, rock)
	add_rock(tunnel, Vector3(-1.5, 4.4, 5), Vector3(-1.5, 4.4, -24), 1.8, rock)
	add_rock(tunnel, Vector3(1.5, 4.4, 5), Vector3(1.5, 4.4, -24), 1.8, rock)
	add_rock(tunnel, Vector3(-3, 2, -22), Vector3(3, 2, -22), 2.2, rock)
	var wood := Color(0.35, 0.22, 0.12)
	for i in 9:
		var z := 3.0 - i * 3.0
		add_box(tunnel, Vector3(0.25, 3.3, 0.25), Vector3(-2.4, 1.65, z), wood)
		add_box(tunnel, Vector3(0.25, 3.3, 0.25), Vector3(2.4, 1.65, z), wood)
		add_box(tunnel, Vector3(5.2, 0.3, 0.3), Vector3(0, 3.35, z), wood)
		if i % 2 == 0:
			# An oil lamp hanging from the beam.
			add_box(tunnel, Vector3(0.02, 0.4, 0.02), Vector3(1.6, 3.0, z), IRON)
			add_box(tunnel, Vector3(0.16, 0.22, 0.16), Vector3(1.6, 2.7, z), Color(1, 0.7, 0.3), 5.0)
			add_light(tunnel, Vector3(1.6, 2.6, z + 0.3), Color(1, 0.65, 0.3), 1.6, 6.0).add_to_group("flicker" if i == 4 else "lamps")
	# Rails and sleepers down the middle.
	for x in [-0.55, 0.55]:
		add_box(tunnel, Vector3(0.06, 0.08, 30), Vector3(x, 0.06, -10), Color(0.35, 0.33, 0.32))
	for i in 36:
		add_box(tunnel, Vector3(1.5, 0.06, 0.2), Vector3(0, 0.02, 4.0 - i * 0.8), wood.darkened(0.3))
	# Veins of light in the walls and roof, cyan and gold.
	for i in 14:
		var side := -1.0 if i % 2 == 0 else 1.0
		var z := 2.0 - i * 1.6
		add_vein(tunnel, Vector3(side * 2.65, randf_range(0.4, 2.8), z), Vector3(0, randf_range(-1, 1), -1), CYAN if i % 3 else Color(1, 0.75, 0.2), 6)
	for i in 4:
		add_vein(tunnel, Vector3(randf_range(-1.5, 1.5), 3.75, -2.0 - i * 4.0), Vector3(1, 0, -0.5), Color(1, 0.75, 0.2), 5)
	# The seam at the end of the tunnel, where the light is strongest.
	for i in 8:
		add_vein(tunnel, Vector3(randf_range(-1.5, 1.5), randf_range(0.5, 3), -20.9), Vector3(randf_range(-1, 1), randf_range(-1, 1), 0), CYAN, 7)
	add_light(tunnel, Vector3(0, 1.8, -19.5), CYAN, 5.0, 12.0)
	add_light(tunnel, Vector3(-2.2, 1.5, -6), CYAN, 1.5, 4.0)
	add_light(tunnel, Vector3(2.2, 2.0, -12), Color(1, 0.75, 0.2), 1.5, 4.0)
	# A mine cart full of glowing ore.
	add_box(tunnel, Vector3(1.3, 0.7, 2.0), Vector3(0, 0.65, -12), Color(0.3, 0.2, 0.12))
	for i in 5:
		add_box(tunnel, Vector3(0.3, 0.25, 0.3), Vector3(randf_range(-0.4, 0.4), 1.05, -12 + randf_range(-0.7, 0.7)), CYAN, 4.0)
	for x in [-0.55, 0.55]:
		for z in [-12.7, -11.3]:
			add_cylinder(tunnel, 0.2, 0.1, Vector3(x, 0.22, z), IRON).rotation.z = PI / 2
	# A bucket of poured Flux and the ladle above it, still pouring.
	add_cylinder(tunnel, 0.3, 0.55, Vector3(0.3, 0.28, -2.6), IRON)
	add_cylinder(tunnel, 0.27, 0.03, Vector3(0.3, 0.54, -2.6), CYAN, 6.0)
	add_cylinder(tunnel, 0.03, 0.7, Vector3(0.45, 0.95, -2.6), CYAN, 8.0)
	add_cylinder(tunnel, 0.14, 0.1, Vector3(0.5, 1.35, -2.6), IRON)
	add_light(tunnel, Vector3(0.3, 1.0, -2.2), CYAN, 3.0, 5.0)
	# A steam piston that has just started to pump.
	add_box(tunnel, Vector3(1.0, 1.6, 1.0), Vector3(-1.9, 0.8, -8), BRASS)
	add_cylinder(tunnel, 0.35, 0.5, Vector3(-1.9, 1.85, -8), BRASS.darkened(0.2))
	var crank := Node3D.new()
	crank.position = Vector3(-1.9, 2.1, -8)
	crank.set_meta("axis", 2)
	crank.set_meta("speed", 4.0)
	crank.set_meta("amount", 0.5)
	crank.add_to_group("swing")
	tunnel.add_child(crank)
	add_box(crank, Vector3(0.12, 1.2, 0.12), Vector3(0, 0.6, 0), Color(0.7, 0.7, 0.72))
	add_smoke(tunnel, Vector3(-1.9, 2.6, -8), Vector3(0.4, 0.2, 0.4), 0.4, Color(0.8, 0.8, 0.8))
	# Dust in the lamplight.
	add_particles(tunnel, Vector3(0, 1.6, -6), Vector3(4, 3, 16), 120, material(Color(1, 0.85, 0.6), 2.0), Vector3.ONE * 0.02, Vector3(0.05, 0.05, 0.0), 8.0)
	return tunnel


## The Foundry Guild's forge hall, deep underground: big round brass crucibles joined by
## pipes, channels of molten light, riveted walkways and steam. The crucible at (10, 0, -8)
## is running wild. The hall runs from z = 10 to z = -40, x = -20 to 20.
static func forge_hall() -> Node3D:
	var hall := Node3D.new()
	for x in 8:
		for z in 10:
			add_box(hall, Vector3(4.9, 0.2, 4.9), Vector3(-17.5 + x * 5, -0.1, 7.5 - z * 5), IRON * (0.8 + (x + z) % 2 * 0.3))
	var walls := facade(Color(0.3, 0.18, 0.1), [Color(1, 0.55, 0.15), Color(1, 0.75, 0.3)], 0.6)
	add_shape(hall, Vector3(42, 24, 1), Vector3(0, 12, -41), walls)
	add_shape(hall, Vector3(1, 24, 52), Vector3(-21, 12, -15), walls)
	add_shape(hall, Vector3(1, 24, 52), Vector3(21, 12, -15), walls)
	add_box(hall, Vector3(42, 1, 52), Vector3(0, 24, -15), Color(0.12, 0.08, 0.05))
	# Columns and the arches between them.
	for z in [6.0, -6.0, -18.0, -30.0]:
		for x in [-19.0, 19.0]:
			add_cylinder(hall, 1.0, 24, Vector3(x, 12, z), BRASS.darkened(0.3))
		add_box(hall, Vector3(40, 1.2, 1.2), Vector3(0, 21, z), BRASS.darkened(0.35))
	# The crucibles, linked by pipes, with molten channels running between them.
	for x in [-10.0, 0.0, 10.0]:
		for z in [-8.0, -24.0]:
			var wild: bool = x == 10.0 and z == -8.0
			add_cylinder(hall, 2.6, 4.5, Vector3(x, 2.25, z), BRASS)
			for y in [0.8, 3.6]:
				add_cylinder(hall, 2.7, 0.25, Vector3(x, y, z), BRASS.darkened(0.4), 0.0, 24)
			add_cylinder(hall, 2.3, 0.1, Vector3(x, 4.52, z), Color(0.6, 0.3, 1) if wild else Color(1, 0.55, 0.1), 6.0)
			var gauge := sigil(0.6, Color(1, 0.75, 0.25))
			gauge.position = Vector3(x, 2.3, z + 2.65)
			hall.add_child(gauge)
			add_cylinder(hall, 0.6, 16, Vector3(x, 12.5, z - 1.2), IRON)
			var glow := add_light(hall, Vector3(x, 6, z), Color(0.7, 0.4, 1) if wild else Color(1, 0.55, 0.15), 4.0, 14.0)
			if wild:
				glow.add_to_group("flicker")
				add_sparks(hall, Vector3(x, 4.8, z), Color(0.8, 0.5, 1))
				add_sparks(hall, Vector3(x + 1, 4.8, z + 0.5), Color(0.4, 0.9, 1))
			add_smoke(hall, Vector3(x, 5.5, z), Vector3(3, 0.5, 3), 1.2, Color(0.55, 0.45, 0.4))
		var pipe := add_cylinder(hall, 0.5, 16, Vector3(x, 5.5, -16), BRASS.darkened(0.15))
		pipe.rotation.x = PI / 2
		add_box(hall, Vector3(0.8, 0.12, 30), Vector3(x + 3.2, 0.02, -15), Color(1, 0.45, 0.08), 5.0)
	var cross_pipe := add_cylinder(hall, 0.4, 36, Vector3(0, 7.5, -16), BRASS.darkened(0.2))
	cross_pipe.rotation.z = PI / 2
	# A riveted walkway along each side, with railings.
	for x in [-16.0, 16.0]:
		add_box(hall, Vector3(4, 0.3, 48), Vector3(x, 7, -15), IRON)
		add_box(hall, Vector3(0.08, 1.1, 48), Vector3(x - 2 * signf(x), 7.6, -15), BRASS.darkened(0.3))
		for i in 8:
			add_box(hall, Vector3(0.4, 1.4, 0.3), Vector3(x + 1.4 * signf(x), 7.8, 6 - i * 6.0), Color(1, 0.6, 0.2), 4.0)
	add_embers(hall, Vector3(0, 3, -15), Vector3(30, 4, 40))
	return hall


## A Guild master's workshop at night: shelves of glowing Flux jars, a desk with a notebook
## and lamp at (1.6, 0, -1.5), and a great round sealed door at the back at (0, 1.8, -4.7).
static func workshop() -> Node3D:
	var room := Node3D.new()
	var wood := Color(0.28, 0.16, 0.09)
	add_box(room, Vector3(10, 0.2, 10), Vector3(0, -0.1, 0), wood.darkened(0.3))
	add_box(room, Vector3(10, 4.5, 0.3), Vector3(0, 2.25, -5), Color(0.22, 0.15, 0.1))
	add_box(room, Vector3(0.3, 4.5, 10), Vector3(-5, 2.25, 0), Color(0.22, 0.15, 0.1))
	add_box(room, Vector3(0.3, 4.5, 10), Vector3(5, 2.25, 0), Color(0.22, 0.15, 0.1))
	add_box(room, Vector3(10, 0.3, 10), Vector3(0, 4.5, 0), Color(0.12, 0.08, 0.05))
	for beam in 4:
		add_box(room, Vector3(10, 0.3, 0.3), Vector3(0, 4.2, -3.5 + beam * 2.3), wood)
	# Shelves of jars down both side walls, purple and gold.
	for x in [-4.6, 4.6]:
		for shelf in 3:
			add_box(room, Vector3(0.6, 0.06, 7), Vector3(x, 0.9 + shelf * 0.9, -0.5), wood)
			for i in 9:
				var jar_color: Color = [Color(0.65, 0.3, 1), Color(1, 0.75, 0.25), Color(0.3, 0.9, 1)][(i + shelf) % 3]
				add_cylinder(room, 0.12, randf_range(0.25, 0.4), Vector3(x, 1.1 + shelf * 0.9, -3.7 + i * 0.8), jar_color, 3.0, 10)
		add_light(room, Vector3(x * 0.85, 2.0, -0.5), Color(0.65, 0.35, 1) if x < 0 else Color(1, 0.7, 0.3), 1.5, 5.0)
	# The sealed door: a round brass slab with a gold sigil and a ring of bolts.
	var door := add_cylinder(room, 1.8, 0.4, Vector3(0, 1.9, -4.7), BRASS, 0.0, 32)
	door.rotation.x = PI / 2
	var ring := add_cylinder(room, 2.0, 0.2, Vector3(0, 1.9, -4.8), IRON, 0.0, 32)
	ring.rotation.x = PI / 2
	for i in 12:
		var angle := i * TAU / 12.0
		add_box(room, Vector3(0.15, 0.15, 0.15), Vector3(cos(angle) * 1.6, 1.9 + sin(angle) * 1.6, -4.45), Color(1, 0.75, 0.3), 3.0)
	var seal := sigil(1.1, Color(1, 0.75, 0.25))
	seal.position = Vector3(0, 1.9, -4.45)
	room.add_child(seal)
	add_light(room, Vector3(0, 1.9, -3.6), Color(1, 0.7, 0.3), 2.5, 5.0)
	# The desk, the notebook full of sigils and the lamp.
	add_box(room, Vector3(1.8, 0.08, 0.9), Vector3(1.6, 0.85, -1.5), wood)
	for x in [0.85, 2.35]:
		add_box(room, Vector3(0.08, 0.85, 0.8), Vector3(x, 0.42, -1.5), wood.darkened(0.2))
	add_box(room, Vector3(0.45, 0.06, 0.32), Vector3(1.4, 0.92, -1.45), Color(0.4, 0.22, 0.1))
	add_box(room, Vector3(0.36, 0.01, 0.26), Vector3(1.4, 0.955, -1.45), Color(0.9, 0.82, 0.6))
	add_cylinder(room, 0.08, 0.3, Vector3(2.1, 1.05, -1.6), Color(1, 0.7, 0.3), 4.0, 10)
	add_light(room, Vector3(2.1, 1.3, -1.4), Color(1, 0.7, 0.35), 1.2, 3.0).add_to_group("flicker")
	return room


## Cinder Night, seen from across the harbour: the old brass city burning, districts of
## towers in flames, smoke rolling into a red sky and a river of fire down the main street.
## The water is at z = 20 to -28; the city runs from z = -30 to -170, with the clock tower at (0, 0, -80).
static func burning_city() -> Node3D:
	var city := Node3D.new()
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.03, 0.02, 0.02)
	water.metallic = 0.9
	water.roughness = 0.08
	add_shape(city, Vector3(400, 0.2, 50), Vector3(0, -0.5, -4), water)
	add_box(city, Vector3(400, 1, 160), Vector3(0, 0, -105), Color(0.1, 0.07, 0.05))
	add_box(city, Vector3(120, 1.2, 20), Vector3(0, -0.6, 31), Color(0.17, 0.15, 0.14))
	for i in 24:
		add_box(city, Vector3(0.14, 1.1, 0.14), Vector3(-34.5 + i * 3.0, 0.55, 21.5), IRON)
	add_box(city, Vector3(120, 0.1, 0.1), Vector3(0, 1.1, 21.5), IRON)
	for spot in [Vector3(-19, 0, 6), Vector3(9, 0, 1), Vector3(24, 0, 10)]:
		add_box(city, Vector3(7, 0.9, 2.4), spot + Vector3(0, 0.1, 0), Color(0.05, 0.04, 0.04))
		add_box(city, Vector3(2.2, 1.2, 1.6), spot + Vector3(-1, 1.1, 0), Color(0.08, 0.06, 0.05))
		add_box(city, Vector3(0.15, 5, 0.15), spot + Vector3(1.5, 3, 0), Color(0.05, 0.04, 0.04))
	add_box(city, Vector3(240, 2, 1), Vector3(0, 0.2, -29), Color(0.25, 0.2, 0.16))
	var burning := facade(Color(0.32, 0.2, 0.12), [Color(1, 0.4, 0.08), Color(1, 0.7, 0.25), Color(1, 0.2, 0.05)], 0.7)
	var burnt := facade(Color(0.08, 0.06, 0.05), [Color(1, 0.3, 0.05)], 0.2)
	for column in 24:
		for row in 7:
			var x := -115.0 + column * 10.0 + randf_range(-2, 2)
			var z := -38.0 - row * 19.0
			if absf(x) < 7.0:
				continue
			var height := randf_range(8, 34) * (1.4 if row > 1 else 1.0)
			var tower := add_shape(city, Vector3(randf_range(6, 9), height, randf_range(8, 14)), Vector3(x, height / 2.0, z), burnt if randf() < 0.35 else burning)
			if randf() < 0.3:
				tower.rotation.z = randf_range(-0.08, 0.08)
			# Copper roofs and domes on the taller ones.
			if height > 25.0:
				add_cone(city, 2.5, 0.2, 6, Vector3(x, height + 3, z), Color(0.35, 0.5, 0.4), 0.0, 8)
			if randf() < 0.45:
				var flames := fire(randf_range(2.5, 5.0))
				flames.position = Vector3(x, height * randf_range(0.3, 1.0), z + 5)
				city.add_child(flames)
	# The clock tower, with fire climbing it.
	add_shape(city, Vector3(10, 60, 10), Vector3(0, 30, -80), burning)
	add_cone(city, 6, 0.5, 14, Vector3(0, 67, -80), BRASS.darkened(0.3), 0.0, 8)
	var clock := add_cylinder(city, 3.5, 0.4, Vector3(0, 50, -74.8), Color(1, 0.85, 0.55), 3.0, 32)
	clock.rotation.x = PI / 2
	for y in [12.0, 28.0, 42.0]:
		var tower_fire := fire(4.0)
		tower_fire.position = Vector3(randf_range(-4, 4), y, -74)
		city.add_child(tower_fire)
	add_puffs(city, Vector3(0, 20, -75), Vector3(4, 30, 2), 50, puff(Color(1, 0.15, 0.45), 4.0), 4.0, 3.0, 1.2, Color(1, 0.4, 0.6, 0.8))
	# The river of flame down the main street.
	add_box(city, Vector3(8, 0.3, 140), Vector3(0, 0.6, -100), Color(1, 0.4, 0.05), 6.0)
	for i in 10:
		var street_fire := fire(3.0)
		street_fire.position = Vector3(randf_range(-3, 3), 0.6, -35 - i * 14.0)
		city.add_child(street_fire)
	# Smoke over the whole city, and embers falling like snow.
	for i in 6:
		add_smoke(city, Vector3(-90 + i * 36, 40, -90), Vector3(20, 10, 60), 8.0, Color(0.08, 0.05, 0.05))
	add_particles(city, Vector3(0, 30, -40), Vector3(200, 40, 80), 900, material(Color(1, 0.5, 0.15), 8.0), Vector3.ONE * 0.25, Vector3(0.5, -1.5, 0.3), 25.0)
	add_light(city, Vector3(0, 40, -40), Color(1, 0.4, 0.15), 6.0, 200.0)
	return city


## Ashgrove's foundry across the canal: a long brick works with lit windows and three
## chimneys glowing red-magenta. Its front wall is at z = -2.5 and the canal runs from z = 0 to 14.
static func factory() -> Node3D:
	var works := Node3D.new()
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.02, 0.03, 0.05)
	water.metallic = 0.9
	water.roughness = 0.1
	add_shape(works, Vector3(80, 0.2, 14), Vector3(0, -0.4, 7), water)
	add_box(works, Vector3(80, 1, 12), Vector3(0, -0.5, -6), Color(0.14, 0.12, 0.11))
	add_box(works, Vector3(80, 1, 20), Vector3(0, -0.5, 24), Color(0.14, 0.12, 0.11))
	var brick := facade(Color(0.3, 0.16, 0.11), [Color(1, 0.7, 0.35), Color(1, 0.45, 0.2)], 0.55)
	add_shape(works, Vector3(22, 9, 6), Vector3(0, 4.5, -5.5), brick)
	for side: float in [-1.0, 1.0]:
		add_shape(works, Vector3(9, 6, 5), Vector3(side * 17, 3, -6), brick)
		add_box(works, Vector3(9.4, 0.4, 5.4), Vector3(side * 17, 6.2, -6), IRON)
	add_box(works, Vector3(22.6, 0.5, 6.6), Vector3(0, 9.2, -5.5), IRON)
	for x: float in [-8.0, 1.0, 9.0]:
		add_cylinder(works, 0.9, 10, Vector3(x, 13, -7), Color(0.22, 0.13, 0.1))
		add_cylinder(works, 1.0, 0.5, Vector3(x, 18, -7), MAGENTA, 4.0)
		add_smoke(works, Vector3(x, 19, -7), Vector3(1, 1, 1), 2.0, Color(0.3, 0.12, 0.18))
		add_light(works, Vector3(x, 18, -5), MAGENTA, 3.0, 12.0)
	for i in 14:
		add_box(works, Vector3(0.14, 1.0, 0.14), Vector3(-26 + i * 4.0, 0.5, 14.2), IRON)
	add_box(works, Vector3(56, 0.1, 0.1), Vector3(0, 1.0, 14.2), IRON)
	for x: float in [-12.0, 0.0, 12.0]:
		add_light(works, Vector3(x, 4, 1), Color(1, 0.75, 0.5), 3.0, 12.0)
	return works


## The morning after: smoking ruins in front of the Foundry's iron gates at (0, 0, -12),
## with a sign over them. Rubble, burnt walls with empty windows, and embers still glowing.
static func ruins() -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(60, 0.2, 50), Vector3(0, -0.1, -5), Color(0.14, 0.12, 0.11))
	var burnt := facade(Color(0.12, 0.09, 0.07), [Color(1, 0.35, 0.08)], 0.12)
	for x in [-18.0, -11.0, 11.0, 18.0]:
		var height := randf_range(6, 14)
		var wall := add_shape(result, Vector3(6, height, 1), Vector3(x, height / 2.0, -14), burnt)
		wall.rotation.z = randf_range(-0.05, 0.05)
	for i in 40:
		var piece := add_box(result, Vector3(randf_range(0.4, 2.0), randf_range(0.2, 0.8), randf_range(0.4, 1.6)),
				Vector3(randf_range(-24, 24), 0.2, randf_range(-12, 6)), Color(0.18, 0.14, 0.12) * randf_range(0.6, 1.2))
		piece.rotation = Vector3(randf(), randf() * PI, randf()) * 0.5
		if i % 5 == 0:
			add_box(result, Vector3(0.6, 0.06, 0.3), piece.position + Vector3(0, 0.3, 0), Color(1, 0.35, 0.05), 5.0)
	# The Foundry gates: stone posts, iron bars, a brass sign.
	for x in [-5.0, 5.0]:
		add_box(result, Vector3(1.6, 8, 1.6), Vector3(x, 4, -12), Color(0.32, 0.28, 0.24))
	for i in 15:
		add_box(result, Vector3(0.12, 6.5, 0.12), Vector3(-4 + i * 0.57, 3.25, -12), IRON)
	add_box(result, Vector3(9, 0.25, 0.2), Vector3(0, 3, -12), IRON)
	add_box(result, Vector3(7, 1.2, 0.2), Vector3(0, 7.2, -12), BRASS)
	add_text(result, "THE FOUNDRY", Vector3(0, 7.2, -11.85), Color(0.15, 0.08, 0.03), 0.02)
	add_box(result, Vector3(30, 14, 1), Vector3(0, 7, -20), Color(0.1, 0.07, 0.06))
	for x in [-14.0, 3.0, 16.0]:
		add_smoke(result, Vector3(x, 5, -16), Vector3(4, 2, 4), 3.0, Color(0.25, 0.22, 0.22))
	add_embers(result, Vector3(0, 2, -5), Vector3(30, 3, 14))
	return result


## A burning torch for an angry crowd: hold it about 2 m up, beside someone.
static func torch() -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(0.05, 0.7, 0.05), Vector3(0, -0.35, 0), Color(0.3, 0.2, 0.1))
	add_flames(result, Vector3(0, 0.05, 0), Vector3(0.1, 0.1, 0.1), 0.35)
	add_light(result, Vector3(0, 0.3, 0), Color(1, 0.55, 0.2), 1.5, 5.0).add_to_group("flicker")
	return result


## The Foundry sealed: iron doors at (-3, 0, -6) with chains across them, and a cement truck
## at (6, 0, -1) pouring concrete down the forge's ventilation shaft at (3.5, 0, -3).
static func sealed_forge() -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(40, 0.2, 24), Vector3(0, -0.1, 0), Color(0.2, 0.19, 0.18))
	add_shape(result, Vector3(40, 14, 2), Vector3(0, 7, -7.5), facade(Color(0.22, 0.17, 0.13), [Color(0.9, 0.7, 0.4)], 0.08))
	# The doors in a stone arch.
	add_box(result, Vector3(6, 6.5, 0.6), Vector3(-3, 3.25, -6.4), Color(0.35, 0.31, 0.27))
	for x in [-4.2, -1.8]:
		add_box(result, Vector3(2.3, 5, 0.3), Vector3(x, 2.5, -6.0), IRON.lightened(0.05))
		for y in [1.0, 2.5, 4.0]:
			add_box(result, Vector3(2.3, 0.12, 0.35), Vector3(x, y, -5.95), IRON.darkened(0.3))
	# Chains wrapped across, and a padlock.
	for y in [1.8, 3.2]:
		for i in 22:
			var link := MeshInstance3D.new()
			var shape := TorusMesh.new()
			shape.inner_radius = 0.05
			shape.outer_radius = 0.1
			shape.material = material(Color(0.5, 0.5, 0.52))
			link.mesh = shape
			link.position = Vector3(-5.6 + i * 0.25, y + sin(i * 0.3) * 0.1, -5.75)
			link.rotation = Vector3(PI / 2 if i % 2 else 0.0, 0, PI / 2)
			result.add_child(link)
	add_box(result, Vector3(0.35, 0.45, 0.15), Vector3(-3, 1.6, -5.65), Color(0.6, 0.55, 0.3))
	# The faint glow of the forge, nearly out, through the crack under the doors.
	add_box(result, Vector3(4.4, 0.06, 0.1), Vector3(-3, 0.05, -5.9), Color(1, 0.45, 0.1), 3.0)
	add_light(result, Vector3(-3, 0.3, -5.4), Color(1, 0.45, 0.1), 0.8, 3.0)
	# The shaft and the cement truck pouring into it.
	add_cylinder(result, 1.0, 1.4, Vector3(3.5, 0.7, -3), Color(0.35, 0.33, 0.3))
	add_cylinder(result, 0.85, 0.05, Vector3(3.5, 1.42, -3), Color(0.08, 0.08, 0.08))
	add_box(result, Vector3(2.6, 2.4, 2.4), Vector3(9.2, 1.6, -1), Color(0.55, 0.12, 0.08))
	add_box(result, Vector3(4.6, 0.5, 2.3), Vector3(6.6, 0.8, -1), IRON)
	var drum := add_cylinder(result, 1.1, 3.6, Vector3(6.4, 2.2, -1), Color(0.75, 0.72, 0.66), 0.0, 20)
	drum.rotation.z = PI / 2 - 0.25
	for spot in [Vector3(9.2, 0.45, -2.2), Vector3(9.2, 0.45, 0.2), Vector3(5.0, 0.45, -2.2), Vector3(5.0, 0.45, 0.2)]:
		add_cylinder(result, 0.45, 0.35, spot, Color(0.05, 0.05, 0.05)).rotation.x = PI / 2
	var chute := add_box(result, Vector3(0.4, 0.1, 2.6), Vector3(4.2, 1.9, -2.0), Color(0.5, 0.5, 0.5))
	chute.rotation = Vector3(-0.5, 0.6, 0)
	add_particles(result, Vector3(3.6, 1.8, -2.9), Vector3(0.3, 0.1, 0.3), 80, material(Color(0.6, 0.58, 0.55)), Vector3.ONE * 0.12, Vector3(0, -2.5, 0), 0.6)
	add_light(result, Vector3(0, 8, 4), Color(0.7, 0.8, 1), 2.0, 25.0)
	return result


## Helix's laboratory: white, bright and expensive. Benches with glass cases of the Guild's
## scorched notebooks being scanned, screens, sample racks and a Helix logo on the back wall.
## The room is x = -10 to 10, z = 6 to -14, with windows on the left.
static func lab() -> Node3D:
	var room := Node3D.new()
	var white := Color(0.72, 0.74, 0.78)
	add_shape(room, Vector3(20, 0.2, 20), Vector3(0, -0.1, -4), Surfaces.WHITE_PANEL)
	add_box(room, Vector3(20, 5, 0.2), Vector3(0, 2.5, -14), white)
	add_box(room, Vector3(0.2, 5, 20), Vector3(10, 2.5, -4), white)
	add_box(room, Vector3(20, 0.2, 20), Vector3(0, 5, -4), white)
	# Tall windows onto the green hill.
	for i in 5:
		add_box(room, Vector3(0.1, 4, 3.4), Vector3(-10, 2.4, 3.8 - i * 3.8), Color(0.75, 0.9, 1), 1.5)
		add_box(room, Vector3(0.3, 5, 0.3), Vector3(-10, 2.5, 5.7 - i * 3.8), white)
	# Light panels in the ceiling.
	for x in [-5.0, 0.0, 5.0]:
		for z in [2.0, -4.0, -10.0]:
			add_box(room, Vector3(2.5, 0.05, 1.2), Vector3(x, 4.88, z), Color(1, 1, 1), 1.2)
		add_light(room, Vector3(x, 4.2, -4), Color(0.95, 0.97, 1), 0.7, 14.0)
	# Benches: glass cases with the scorched notebooks, a blue scanning line, screens, samples.
	for z in [-3.0, -8.0]:
		for x in [-4.5, 3.5]:
			add_box(room, Vector3(4, 0.9, 1.4), Vector3(x, 0.45, z), white)
			add_box(room, Vector3(4.1, 0.05, 1.5), Vector3(x, 0.93, z), Color(0.7, 0.72, 0.75))
			add_box(room, Vector3(1.4, 0.5, 0.9), Vector3(x - 0.8, 1.2, z), Color(0.8, 0.95, 1, 0.25))
			add_box(room, Vector3(0.5, 0.06, 0.38), Vector3(x - 0.8, 0.99, z), Color(0.22, 0.12, 0.06))
			add_box(room, Vector3(1.4, 0.02, 0.03), Vector3(x - 0.8, 1.2, z + 0.1), Color(0.3, 0.7, 1), 6.0)
			add_box(room, Vector3(0.9, 0.55, 0.04), Vector3(x + 1.0, 1.35, z - 0.4), Color(0.4, 0.75, 1), 2.0)
			for i in 5:
				add_cylinder(room, 0.03, 0.22, Vector3(x + 0.6 + i * 0.12, 1.06, z + 0.35), CYAN, 4.0, 8)
	var logo := add_text(room, "HELIX", Vector3(0, 3.3, -13.85), Color(0.95, 0.15, 0.5), 0.03)
	logo.outline_size = 0
	add_box(room, Vector3(6, 1.6, 0.05), Vector3(0, 3.3, -13.9), Color(1, 1, 1), 1.0)
	return room


## Night, outside the Helix building: a bonfire of Guild sigil plates and drawings at (1.5, 0, -3),
## and through the open doorway at (-4, 0, -10) the vault: a round steel door and a wall of drawers.
static func vault_yard() -> Node3D:
	var yard := Node3D.new()
	add_box(yard, Vector3(30, 0.2, 24), Vector3(0, -0.1, -2), Color(0.3, 0.3, 0.32))
	for i in 12:
		add_box(yard, Vector3(30, 0.01, 0.04), Vector3(0, 0.01, 9 - i * 2.0), Color(0.22, 0.22, 0.24))
	var outside := facade(Color(0.55, 0.62, 0.72), [Color(0.85, 0.92, 1)], 0.5)
	add_shape(yard, Vector3(8, 9, 1), Vector3(-11, 4.5, -10), outside)
	add_shape(yard, Vector3(16, 9, 1), Vector3(6, 4.5, -10), outside)
	add_shape(yard, Vector3(30, 5, 1), Vector3(0, 11.5, -10), outside)
	# Inside the doorway: the vault room, brightly lit.
	add_box(yard, Vector3(6, 9, 0.5), Vector3(-4, 4.5, -15), Color(0.6, 0.62, 0.66))
	for row in 6:
		for column in 9:
			var x := -6.4 + column * 0.6
			if absf(x + 4.0) < 1.9 and row < 5:
				continue
			add_box(yard, Vector3(0.55, 0.4, 0.1), Vector3(x, 0.5 + row * 0.45, -14.7), Color(0.75, 0.55, 0.25))
			add_box(yard, Vector3(0.12, 0.03, 0.05), Vector3(x, 0.5 + row * 0.45, -14.62), Color(0.3, 0.2, 0.1))
	var vault := add_cylinder(yard, 1.6, 0.5, Vector3(-4, 1.8, -14.4), Color(0.7, 0.72, 0.75), 0.0, 32)
	vault.rotation.x = PI / 2
	for i in 4:
		add_box(yard, Vector3(2.6, 0.15, 0.15), Vector3(-4, 1.2 + i * 0.4, -14.1), Color(0.5, 0.52, 0.55))
	add_light(yard, Vector3(-4, 3.5, -12.5), Color(0.9, 0.95, 1), 3.0, 7.0)
	# The bonfire: brass plates and pages, the gold lines glowing as they burn.
	var bonfire := fire(1.6)
	bonfire.position = Vector3(1.5, 0, -3)
	yard.add_child(bonfire)
	for i in 6:
		var plate := sigil(0.25, Color(1, 0.75, 0.25))
		plate.position = Vector3(1.5 + randf_range(-0.9, 0.9), 0.35 + randf() * 0.3, -3 + randf_range(-0.7, 0.7))
		plate.rotation = Vector3(randf_range(-1.2, -0.4), randf() * TAU, 0)
		yard.add_child(plate)
		add_box(yard, Vector3(0.5, 0.02, 0.5), plate.position - Vector3(0, 0.03, 0), BRASS, 0.5).rotation = plate.rotation
	add_particles(yard, Vector3(1.5, 2, -3), Vector3(1, 1, 1), 20, material(Color(0.95, 0.9, 0.8), 1.0), Vector3(0.18, 0.01, 0.24), Vector3(0.2, 1.4, 0), 3.0)
	return yard


## Shot 12: the burned old city at ground level, and the giant pillars that hold up the
## Crown's deck at y = 60. Put a "crown" at (0, 60, 0) on top of them.
static func pillars() -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(700, 1, 700), Vector3(0, -0.5, -200), Color(0.08, 0.07, 0.06))
	var burnt := facade(Color(0.1, 0.08, 0.07), [Color(1, 0.6, 0.3)], 0.05)
	for i in 120:
		var height := randf_range(4, 22)
		add_shape(result, Vector3(randf_range(6, 12), height, randf_range(6, 12)),
				Vector3(randf_range(-200, 200), height / 2.0, randf_range(-400, 40)), burnt)
	for x in 5:
		for z in 6:
			add_cylinder(result, 7.0, 58, Vector3(-200 + x * 100, 29, 30 - z * 90), Color(0.5, 0.5, 0.52), 0.0, 20)
	return result


## Helix sealing the old city underground, seen from its burned streets: giant concrete
## ribs arch 110 m overhead, and the roof poured between them closes off the last strip
## of sky towards the camera. Nothing of the new city above can be seen from down here.
static func sealing() -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(700, 1, 900), Vector3(0, -0.5, -300), Color(0.08, 0.07, 0.06))
	var burnt := facade(Color(0.1, 0.08, 0.07), [Color(1, 0.6, 0.3)], 0.05)
	for i in 120:
		var height := randf_range(4, 22)
		add_shape(result, Vector3(randf_range(6, 12), height, randf_range(6, 12)),
				Vector3(randf_range(-100, 100), height / 2.0, randf_range(-500, 30)), burnt)
	var concrete := Color(0.4, 0.4, 0.42)
	var radius := 110.0
	for i in 16:
		var z := 20.0 - i * 35.0
		# Far ribs already have the roof poured between them; the nearest ones are bare.
		var depth := 35.0 if i > 4 else 6.0
		for k in 12:
			var angle := PI * (k + 0.5) / 12.0
			var segment := add_box(result, Vector3(4, radius * PI / 12.0 + 1.0, depth), Vector3(cos(angle) * radius, sin(angle) * radius, z), concrete)
			segment.rotation.z = angle
		if i % 3 == 0:
			add_box(result, Vector3(1.5, 1.5, 1.5), Vector3(0, radius - 3, z), Color(1, 0.75, 0.2), 6.0)
			add_light(result, Vector3(0, radius - 6, z), Color(1, 0.75, 0.3), 6.0, 60.0)
	return result


## The Crown: a deck of white stone in endless daylight, covered in crystalline glass
## towers. A boulevard runs down -Z along x = 0 with gardens on both sides; Helix Tower stands
## at its far end. The deck's top is at y = 0 and its front edge at z = 60.
static func crown() -> Node3D:
	var deck := Node3D.new()
	# White stone all the way to the horizon, so the city never seems to end.
	add_box(deck, Vector3(5000, 6, 5000), Vector3(0, -3, -250), Color(0.82, 0.83, 0.85))
	add_shape(deck, Vector3(640, 0.3, 620), Vector3(0, 0.1, -250), Surfaces.WHITE_PANEL)
	# The boulevard, its lanes and the gardens either side.
	add_box(deck, Vector3(26, 0.1, 600), Vector3(0, 0.3, -240), Color(0.55, 0.57, 0.6))
	for x in [-6.5, 0.0, 6.5]:
		for i in 60:
			add_box(deck, Vector3(0.15, 0.02, 3), Vector3(x, 0.36, 55 - i * 10.0), Color(1, 1, 1))
	for side in [-1.0, 1.0]:
		add_box(deck, Vector3(8, 0.5, 600), Vector3(side * 17, 0.5, -240), Color(0.45, 0.7, 0.4))
		for i in 30:
			var z := 50.0 - i * 20.0
			add_cylinder(deck, 0.25, 3, Vector3(side * 17, 2, z), Color(0.45, 0.4, 0.35), 0.0, 8)
			var leaves := MeshInstance3D.new()
			var ball := SphereMesh.new()
			ball.radius = 2.0
			ball.height = 3.4
			ball.material = material(Color(0.35, 0.65, 0.35))
			leaves.mesh = ball
			leaves.position = Vector3(side * 17, 4.6, z)
			deck.add_child(leaves)
			# Street lamps with white traffic signals, every one green.
			if i % 2 == 0:
				add_box(deck, Vector3(0.2, 7, 0.2), Vector3(side * 13.5, 3.5, z - 10), Color(0.95, 0.95, 0.97))
				add_box(deck, Vector3(0.3, 0.3, 0.1), Vector3(side * 13.5, 6.6, z - 9.9), Color(0.2, 1, 0.45), 5.0)
	# The towers: tall, white-framed glass with crystal spires, and white bands every 24 m.
	var looks := [glass(Color(0.78, 0.88, 0.97)), glass(Color(0.88, 0.93, 0.98)), glass(Color(0.72, 0.84, 0.95))]
	for column in 13:
		for row in 12:
			var x := -270.0 + column * 45.0 + randf_range(-6, 6)
			var z := 20.0 - row * 50.0 + randf_range(-6, 6)
			if absf(x) < 38.0:
				continue
			var width := randf_range(16, 28)
			var height := randf_range(70, 240) * (1.0 + row * 0.04)
			add_shape(deck, Vector3(width, height, width), Vector3(x, height / 2.0, z), looks[(column + row) % 3])
			for band in int(height / 24.0):
				add_shape(deck, Vector3(width + 0.4, 0.6, width + 0.4), Vector3(x, 24.0 * (band + 1), z), Surfaces.WHITE_PANEL)
			var spire := add_cone(deck, width * 0.7, 0.3, height * 0.25, Vector3(x, height + height * 0.125, z), Color(0.9, 0.95, 1), 0.4, 4)
			spire.rotation.y = PI / 4
			if randf() < 0.25:
				# A garden terrace halfway up.
				add_box(deck, Vector3(width + 4, 1.2, width + 4), Vector3(x, height * 0.5, z), Color(0.45, 0.72, 0.42))
	# More of the city, out to the horizon in every direction.
	for i in 90:
		var angle := randf() * TAU
		var distance := randf_range(420, 1600)
		var width := randf_range(25, 60)
		var height := randf_range(80, 320)
		var spot := Vector3(cos(angle) * distance, height / 2.0, -250 + sin(angle) * distance)
		add_shape(deck, Vector3(width, height, width), spot, looks[i % 3])
		add_cone(deck, width * 0.7, 0.5, height * 0.2, spot + Vector3(0, height * 0.6, 0), Color(0.9, 0.95, 1), 0.4, 4)
	# Helix Tower at the end of the boulevard.
	add_shape(deck, Vector3(50, 380, 50), Vector3(0, 190, -560), looks[1])
	add_cone(deck, 30, 1.0, 120, Vector3(0, 440, -560), Color(0.92, 0.96, 1), 0.5, 6)
	add_text(deck, "HELIX", Vector3(0, 330, -534.5), Color(1, 1, 1), 0.5)
	return deck


## The Kettle: the old city under the Crown's deck. The deck's underside, crossed with pipes
## and work lamps, is the only sky, 55 m up, and water leaks through as constant rain.
## Crooked buildings stacked on the ruins line a street that runs down -Z along x = 0, lit in
## every neon colour, with Helix cameras on the lamp posts and red-lit drones under the ceiling.
## One giant pillar at (-20, 0, -60) has a ladder up to a hatch sealed by Helix Construction.
static func kettle() -> Node3D:
	var under := Node3D.new()
	add_shape(under, Vector3(16, 0.2, 620), Vector3(0, -0.1, -250), Surfaces.WET_ASPHALT)
	add_shape(under, Vector3(200, 0.2, 620), Vector3(0, -0.3, -250), Surfaces.tinted(Surfaces.WET_CONCRETE, Color(0.1, 0.09, 0.08)))
	# The tunnel: a flat concrete roof down the middle, sloping down to walls 100 m out on each
	# side, with ribs, pipes and hanging lamps. There is no sky anywhere.
	var concrete := Color(0.14, 0.14, 0.15)
	add_box(under, Vector3(84, 4, 620), Vector3(0, 59, -250), concrete)
	for side: float in [-1.0, 1.0]:
		var slope := add_box(under, Vector3(64, 4, 620), Vector3(side * 69, 46, -250), concrete)
		slope.rotation.z = side * -0.5
		add_box(under, Vector3(4, 36, 620), Vector3(side * 100, 18, -250), concrete)
	add_box(under, Vector3(200, 60, 4), Vector3(0, 30, -560), concrete)
	for i in 24:
		var z := 30.0 - i * 25.0
		add_box(under, Vector3(84, 3, 3), Vector3(0, 56, z), Color(0.2, 0.2, 0.21))
		add_box(under, Vector3(0.6, 0.6, 0.6), Vector3(randf_range(-30, 30), 52, z), Color(1, 0.75, 0.4), 6.0)
		if i % 2 == 0:
			add_light(under, Vector3(randf_range(-20, 20), 50, z), Color(1, 0.7, 0.4), 4.0, 30.0)
	for x: float in [-24.0, -12.0, 10.0, 26.0]:
		var pipe := add_cylinder(under, 0.9, 620, Vector3(x, 54.5, -250), Color(0.35, 0.28, 0.2))
		pipe.rotation.x = PI / 2
	# Buildings stacked up both sides of the street, in front of a taller back row.
	var ledge := Surfaces.tinted(Surfaces.CONCRETE, Color(0.2, 0.19, 0.18))
	var looks := [
		facade(Color(0.24, 0.15, 0.11), [NEON[0], NEON[2]], 0.5),
		facade(Color(0.18, 0.17, 0.16), [NEON[1], NEON[4]], 0.45),
		facade(Color(0.28, 0.2, 0.12), [NEON[2], Color(1, 0.85, 0.6)], 0.55),
		facade(Color(0.15, 0.16, 0.18), [NEON[3], NEON[1]], 0.4),
		facade(Color(0.22, 0.12, 0.14), [NEON[5], NEON[0], NEON[4]], 0.5),
	]
	for side in [-1.0, 1.0]:
		for i in 60:
			var z := 10.0 - i * 9.0
			if side < 0.0 and z < -48.0 and z > -72.0:
				continue
			var y := 0.0
			for level in randi_range(3, 6):
				var height := randf_range(3.5, 7.0)
				var depth := randf_range(7, 10)
				var front: float = side * randf_range(8.5, 10.0)
				var width := randf_range(7.5, 9.0)
				add_shape(under, Vector3(depth, height, width), Vector3(front + side * depth / 2.0, y + height / 2.0, z), looks[(i + level) % looks.size()])
				# A concrete ledge along the top of each floor.
				add_shape(under, Vector3(depth + 0.3, 0.25, width + 0.3), Vector3(front + side * depth / 2.0, y + height, z), ledge)
				# Balconies and air vents on some levels.
				if randf() < 0.5:
					add_box(under, Vector3(1.2, 0.15, 4), Vector3(front - side * 0.4, y + 0.1, z), Color(0.2, 0.2, 0.22))
				y += height
			var sign_color: Color = NEON[(i * 7 + int(side + 1.0)) % NEON.size()]
			var sign_spot := Vector3(side * 8.2, randf_range(3.5, 9.0), z + randf_range(-2, 2))
			add_box(under, Vector3(0.2, randf_range(1, 3), randf_range(0.6, 1.2)), sign_spot, sign_color, 6.0)
			add_light(under, sign_spot - Vector3(side * 1.5, 0, 0), sign_color, 1.5, 9.0)
			# Graffiti on the ground floor.
			add_box(under, Vector3(0.05, randf_range(0.6, 1.4), randf_range(1.5, 3)), Vector3(side * 8.45, 1.0, z + 2.5), NEON[(i * 3) % NEON.size()].darkened(0.3), 0.5)
			# The back row, taller.
			var back_height := randf_range(18, 40)
			add_shape(under, Vector3(16, back_height, 9), Vector3(side * 30, back_height / 2.0, z), looks[(i + 2) % looks.size()])
			add_shape(under, Vector3(16.6, 0.6, 9.6), Vector3(side * 30, back_height, z), ledge)
			# Cables strung across the street.
			if i % 3 == 0:
				add_box(under, Vector3(18, 0.05, 0.05), Vector3(0, randf_range(8, 16), z + 3), Color(0.05, 0.05, 0.05))
		# Lamp posts, each with a Helix camera on top.
		for i in 30:
			var post := traffic_camera()
			post.position = Vector3(side * 7.2, 0, 4 - i * 18.0)
			post.rotation.y = PI / 2 * -side
			under.add_child(post)
	# The pillar, its ladder and the sealed hatch above.
	add_cylinder(under, 6, 58, Vector3(-20, 29, -60), Color(0.42, 0.42, 0.44), 0.0, 24)
	for i in 100:
		add_box(under, Vector3(0.8, 0.06, 0.06), Vector3(-13.7, 0.5 + i * 0.5, -60), Color(0.45, 0.25, 0.15))
	for z in [-60.4, -59.6]:
		add_box(under, Vector3(0.08, 50, 0.08), Vector3(-13.7, 25, z), Color(0.45, 0.25, 0.15))
	add_cylinder(under, 2.0, 0.6, Vector3(-13.5, 54.8, -60), Color.BLACK)
	for i in 6:
		var barrier := add_box(under, Vector3(3.6, 0.5, 0.15), Vector3(-13.5, 54.2 - i * 0.02, -61.2 + i * 0.5), Color(1, 0.8, 0.1) if i % 2 else Color(0.08, 0.08, 0.08), 0.8)
		barrier.rotation.y = 0.2 * (i % 3)
	add_box(under, Vector3(0.1, 1.4, 3.4), Vector3(-13.3, 50.8, -60), Color(1, 0.85, 0.15), 1.0)
	var warning := add_text(under, "CROWN SEWER ACCESS 14\nSEALED BY HELIX CONSTRUCTION\nCLOSED FOR YOUR SAFETY", Vector3(-13.2, 50.8, -60), Color(0.05, 0.05, 0.05), 0.0035)
	warning.rotation.y = PI / 2
	warning.width = 800
	var pillar_camera := traffic_camera()
	pillar_camera.position = Vector3(-14.2, 14, -56)
	pillar_camera.rotation.y = -PI / 2
	under.add_child(pillar_camera)
	add_light(under, Vector3(-11, 50, -60), Color(1, 0.8, 0.3), 3.0, 12.0)
	# Red-lit drones patrolling under the ceiling.
	for i in 14:
		var patrol := drone(Color(1, 0.1, 0.15))
		patrol.position = Vector3(randf_range(-14, 14), randf_range(28, 44), 10 - i * 24.0)
		patrol.set_meta("velocity", Vector3(0, 0, randf_range(-3, -1)))
		patrol.add_to_group("drive")
		under.add_child(patrol)
	add_rain(under, Vector3(30, 40, 60))
	add_smoke(under, Vector3(6, 0.5, -20), Vector3(2, 0.5, 2), 1.5, Color(0.6, 0.65, 0.7))
	add_smoke(under, Vector3(-6, 0.5, -45), Vector3(2, 0.5, 2), 1.5, Color(0.6, 0.65, 0.7))
	return under


## A traffic camera on a lamp post: 6 m tall, looking along +X, its status light glowing red.
## The camera head turns slowly from side to side.
static func traffic_camera() -> Node3D:
	var post := Node3D.new()
	add_cylinder(post, 0.1, 6, Vector3(0, 3, 0), Color(0.18, 0.19, 0.2), 0.0, 8)
	add_box(post, Vector3(1.4, 0.1, 0.1), Vector3(0.6, 5.9, 0), Color(0.18, 0.19, 0.2))
	add_box(post, Vector3(0.6, 0.12, 0.3), Vector3(1.2, 5.85, 0), Color(1, 0.85, 0.6), 1.2)
	var head := Node3D.new()
	head.position = Vector3(0, 6.15, 0)
	head.set_meta("axis", 1)
	head.set_meta("speed", 0.6)
	head.set_meta("amount", 0.5)
	head.set_meta("phase", randf() * TAU)
	head.add_to_group("swing")
	post.add_child(head)
	add_box(head, Vector3(0.5, 0.25, 0.25), Vector3(0.2, 0, 0), Color(0.9, 0.9, 0.92))
	add_box(head, Vector3(0.55, 0.04, 0.32), Vector3(0.22, 0.15, 0), Color(0.85, 0.85, 0.88))
	# A dark ring round the lens, so the glowing middle reads as an eye.
	add_cylinder(head, 0.11, 0.08, Vector3(0.48, 0, 0), Color(0.05, 0.05, 0.06), 0.0, 16).rotation.z = PI / 2
	add_cylinder(head, 0.06, 0.02, Vector3(0.53, 0, 0), Color(1, 0.08, 0.15), 6.0, 12).rotation.z = PI / 2
	add_box(head, Vector3(0.05, 0.05, 0.05), Vector3(0.1, 0.0, 0.14), Color(1, 0.05, 0.1), 8.0)
	add_light(head, Vector3(0.6, 0, 0), Color(1, 0.1, 0.15), 1.0, 3.0)
	return post


## A small Helix drone: a flat body, four rotors and a light underneath in `color`.
static func drone(color: Color, body := Color(0.9, 0.9, 0.92)) -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(0.8, 0.18, 0.5), Vector3.ZERO, body)
	for x in [-0.55, 0.55]:
		for z in [-0.4, 0.4]:
			add_box(result, Vector3(0.4, 0.04, 0.05), Vector3(x * 0.6, 0.05, z * 0.6), Color(0.3, 0.3, 0.32))
			add_cylinder(result, 0.22, 0.01, Vector3(x, 0.1, z), Color(0.5, 0.5, 0.55, 0.5), 0.0, 12)
	add_box(result, Vector3(0.12, 0.06, 0.12), Vector3(0, -0.12, 0), color, 8.0)
	add_light(result, Vector3(0, -0.4, 0), color, 2.0, 7.0)
	return result


## The advert's home: a warm living room in the Crown. The Helix Flux cell glows in the back
## wall like a fireplace at (0, 0.9, -3.4); a sofa, rug, bookshelf and lamps; snow outside the window.
static func home() -> Node3D:
	var room := Node3D.new()
	var cream := Color(0.68, 0.52, 0.4)
	var wood := Color(0.55, 0.36, 0.2)
	add_box(room, Vector3(10, 0.2, 9), Vector3(0, -0.1, 0), wood)
	for i in 18:
		add_box(room, Vector3(10, 0.005, 0.02), Vector3(0, 0.005, -4.4 + i * 0.5), wood.darkened(0.25))
	add_box(room, Vector3(10, 4, 0.2), Vector3(0, 2, -3.6), cream)
	add_box(room, Vector3(0.2, 4, 9), Vector3(-4.6, 2, 0), cream)
	add_box(room, Vector3(0.2, 4, 9), Vector3(4.6, 2, 0), cream)
	add_box(room, Vector3(10, 0.2, 9), Vector3(0, 4, 0), cream.lightened(0.2))
	add_box(room, Vector3(10, 0.25, 0.1), Vector3(0, 0.12, -3.48), Color(0.95, 0.93, 0.9))
	# The Flux hearth.
	add_box(room, Vector3(2.4, 1.8, 0.3), Vector3(0, 0.9, -3.4), Color(0.95, 0.93, 0.9))
	add_box(room, Vector3(1.7, 1.1, 0.32), Vector3(0, 0.85, -3.38), Color(1, 0.7, 0.3), 5.0)
	add_box(room, Vector3(2.8, 0.12, 0.5), Vector3(0, 1.85, -3.3), Color(0.95, 0.93, 0.9))
	add_text(room, "HELIX", Vector3(0, 1.5, -3.2), Color(0.8, 0.2, 0.4), 0.004)
	add_light(room, Vector3(0, 1.0, -2.6), Color(1, 0.65, 0.3), 4.0, 8.0)
	for i in 3:
		add_box(room, Vector3(0.2, 0.25, 0.1), Vector3(-0.8 + i * 0.8, 2.05, -3.35), [Color(0.4, 0.6, 0.8), Color(0.8, 0.5, 0.4), Color(0.5, 0.7, 0.4)][i])
	# The window, with snow falling in the blue night outside.
	add_box(room, Vector3(0.05, 2, 2.6), Vector3(-4.48, 2.1, -0.5), Color(0.25, 0.35, 0.6), 1.2)
	add_box(room, Vector3(0.1, 2.1, 0.08), Vector3(-4.45, 2.1, -0.5), Color(0.95, 0.93, 0.9))
	add_particles(room, Vector3(-5.5, 3.5, -0.5), Vector3(1, 0.2, 3), 60, material(Color(1, 1, 1), 1.0), Vector3.ONE * 0.04, Vector3(0.1, -0.6, 0), 5.0)
	# The rug, the sofa and its cushions, the coffee table with mugs.
	add_box(room, Vector3(4, 0.02, 2.6), Vector3(0, 0.01, -0.6), Color(0.7, 0.2, 0.15))
	var sofa := Color(0.35, 0.45, 0.6)
	add_box(room, Vector3(3.2, 0.45, 1.0), Vector3(1.0, 0.25, 1.6), sofa)
	add_box(room, Vector3(3.2, 0.8, 0.25), Vector3(1.0, 0.65, 2.05), sofa)
	for x in [-0.6, 2.6]:
		add_box(room, Vector3(0.25, 0.7, 1.0), Vector3(x, 0.4, 1.6), sofa.darkened(0.1))
	for x in [0.3, 1.7]:
		add_box(room, Vector3(0.5, 0.4, 0.15), Vector3(x, 0.7, 1.85), Color(0.9, 0.75, 0.3))
	add_box(room, Vector3(1.4, 0.06, 0.8), Vector3(0.3, 0.42, -0.4), wood.darkened(0.2))
	for x in [-0.3, 0.9]:
		add_box(room, Vector3(0.06, 0.4, 0.06), Vector3(x, 0.2, -0.4), wood.darkened(0.3))
	for x in [0.0, 0.5]:
		add_cylinder(room, 0.05, 0.1, Vector3(x, 0.5, -0.35), Color(0.95, 0.95, 0.95), 0.0, 10)
		add_puffs(room, Vector3(x, 0.6, -0.35), Vector3(0.05, 0.05, 0.05), 6, puff(Color(1, 1, 1), 0.0), 0.12, 0.2, 2.0, Color(1, 1, 1, 0.3))
	# A bookshelf and a floor lamp.
	add_box(room, Vector3(0.4, 2.4, 1.6), Vector3(4.3, 1.2, -2.0), wood)
	for shelf in 4:
		for i in 6:
			add_box(room, Vector3(0.3, 0.38, 0.14), Vector3(4.2, 0.35 + shelf * 0.55, -2.6 + i * 0.22), NEON[(shelf + i) % NEON.size()].darkened(0.5))
	add_cylinder(room, 0.03, 1.6, Vector3(-3.6, 0.8, 1.8), Color(0.2, 0.18, 0.15), 0.0, 8)
	add_cone(room, 0.25, 0.15, 0.3, Vector3(-3.6, 1.7, 1.8), Color(1, 0.85, 0.6), 2.0, 12)
	add_light(room, Vector3(-3.6, 1.6, 1.6), Color(1, 0.8, 0.55), 2.5, 7.0)
	add_light(room, Vector3(0, 3.6, 0.5), Color(1, 0.9, 0.75), 1.5, 10.0).shadow_enabled = true
	# Stripes on the wallpaper, family pictures and a door.
	for i in 19:
		add_box(room, Vector3(0.12, 3.7, 0.01), Vector3(-4.5 + i * 0.5, 2.1, -3.49), cream.darkened(0.12))
	for i in 4:
		var x: float = [-3.4, -2.3, 2.3, 3.3][i]
		add_box(room, Vector3(0.75, 0.95, 0.04), Vector3(x, 2.4 + i % 2 * 0.25, -3.46), wood.darkened(0.45))
		add_box(room, Vector3(0.6, 0.8, 0.02), Vector3(x, 2.4 + i % 2 * 0.25, -3.43), [Color(0.35, 0.55, 0.75), Color(0.85, 0.65, 0.35), Color(0.4, 0.6, 0.45), Color(0.75, 0.4, 0.4)][i])
	add_box(room, Vector3(0.06, 2.4, 1.1), Vector3(4.47, 1.2, 1.0), wood.darkened(0.3))
	return room


## A Kettle market stall: an awning, crates of fruit and lanterns. The counter is at (0, 0, 0)
## facing +Z.
static func market_stall() -> Node3D:
	var stall := Node3D.new()
	add_box(stall, Vector3(3, 1.0, 0.9), Vector3(0, 0.5, 0), Color(0.35, 0.22, 0.12))
	for x in [-1.4, 1.4]:
		add_box(stall, Vector3(0.1, 2.6, 0.1), Vector3(x, 1.3, -0.4), Color(0.2, 0.2, 0.2))
	var awning := add_box(stall, Vector3(3.4, 0.05, 1.8), Vector3(0, 2.6, 0.2), Color(0.1, 0.5, 0.55))
	awning.rotation.x = 0.25
	for i in 6:
		add_box(stall, Vector3(0.4, 0.2, 0.35), Vector3(-1.1 + i * 0.44, 1.1, 0.1), [Color(1, 0.5, 0.1), Color(0.9, 0.15, 0.2), Color(0.4, 0.8, 0.2)][i % 3])
	for x in [-1.0, 1.0]:
		add_cylinder(stall, 0.12, 0.25, Vector3(x, 2.25, 0.6), Color(1, 0.4, 0.5), 4.0, 10)
	add_light(stall, Vector3(0, 2.0, 0.8), Color(1, 0.6, 0.5), 2.0, 5.0)
	return stall


## A round stool with a red seat `height` off the floor and a ring to rest the feet on.
static func add_stool(parent: Node3D, position: Vector3, height: float) -> void:
	var steel := Color(0.5, 0.52, 0.55)
	add_cylinder(parent, 0.2, 0.07, position + Vector3(0, height - 0.035, 0), Color(0.45, 0.07, 0.07))
	add_cylinder(parent, 0.035, height - 0.07, position + Vector3(0, (height - 0.07) / 2.0, 0), steel)
	add_cylinder(parent, 0.19, 0.03, position + Vector3(0, 0.015, 0), steel)
	add_cylinder(parent, 0.17, 0.025, position + Vector3(0, height - 0.39, 0), steel)


## Auntie Shu's counter: five stools, a bowl and chopsticks at each place, steaming pots on
## the back bench, lanterns and a clock face behind the time.
static func noodle_counter() -> Node3D:
	var stall := Node3D.new()
	var china := Color(0.8, 0.78, 0.72)
	var steam := puff(Color(0.8, 0.8, 0.85), 0.0)
	for i in 5:
		var x := i - 2.0
		add_stool(stall, Vector3(x, 0, -0.85), 0.75)
		add_cone(stall, 0.07, 0.13, 0.1, Vector3(x, 1.21, -1.65), china)
		add_cylinder(stall, 0.115, 0.01, Vector3(x, 1.262, -1.65), Color(0.6, 0.35, 0.08))
		add_box(stall, Vector3(0.05, 0.015, 0.04), Vector3(x + 0.03, 1.27, -1.67), Color(0.9, 0.8, 0.5))
		add_cylinder(stall, 0.025, 0.012, Vector3(x - 0.04, 1.27, -1.62), Color(0.2, 0.45, 0.12))
		for side in [0.16, 0.19]:
			add_box(stall, Vector3(0.012, 0.012, 0.3), Vector3(x + side, 1.17, -1.63), Color(0.55, 0.36, 0.18))
		add_cylinder(stall, 0.045, 0.11, Vector3(x - 0.3, 1.215, -1.85), Color(0.2, 0.35, 0.4))
		add_puffs(stall, Vector3(x, 1.3, -1.65), Vector3(0.08, 0.02, 0.08), 5, steam, 0.14, 0.18, 2.0, Color(1, 1, 1, 0.3))
	for x in [-1.5, 0.5, 1.5]:
		add_cylinder(stall, 0.03, 0.2, Vector3(x, 1.26, -2.15), Color(0.35, 0.06, 0.04))
	# The back bench with its pots, and a stack of clean bowls.
	add_box(stall, Vector3(5.6, 0.95, 0.5), Vector3(0, 0.475, -3.25), Color(0.25, 0.2, 0.17))
	for x in [-1.3, 1.2]:
		add_cylinder(stall, 0.27, 0.42, Vector3(x, 1.16, -3.15), Color(0.42, 0.44, 0.48))
		add_cylinder(stall, 0.29, 0.03, Vector3(x, 1.38, -3.15), Color(0.6, 0.62, 0.66))
		add_puffs(stall, Vector3(x, 1.42, -3.15), Vector3(0.3, 0.02, 0.3), 9, steam, 0.34, 0.35, 2.4, Color(1, 1, 1, 0.4))
	for i in 5:
		add_cone(stall, 0.08, 0.13, 0.05, Vector3(2.1, 0.98 + i * 0.045, -3.15), china)
	# Paper lanterns along the awning.
	for i in 6:
		var at := Vector3(-3.0 + i * 1.2, 2.56, -1.2)
		add_cylinder(stall, 0.13, 0.26, at, Color(0.85, 0.2, 0.1) if i % 2 == 0 else Color(0.9, 0.55, 0.15), 1.1, 10)
		add_cylinder(stall, 0.07, 0.04, at + Vector3(0, 0.15, 0), IRON)
	# The clock's face, behind the time on the wall.
	add_box(stall, Vector3(0.8, 0.5, 0.04), Vector3(2.5, 2.2, -3.4), Color(0.12, 0.08, 0.05))
	add_box(stall, Vector3(0.7, 0.4, 0.05), Vector3(2.5, 2.2, -3.39), Color(0.75, 0.72, 0.62))
	return stall


## A bank of white floodlights on a tall pole, lighting the circuit from above.
static func floodlight() -> Node3D:
	var result := Node3D.new()
	add_box(result, Vector3(0.4, 18, 0.4), Vector3(0, 9, 0), Color(0.3, 0.3, 0.32))
	add_box(result, Vector3(3, 1.5, 0.3), Vector3(0, 18, 0.3), Color(0.15, 0.15, 0.17))
	for x in 4:
		for y in 2:
			add_box(result, Vector3(0.6, 0.6, 0.05), Vector3(-1.05 + x * 0.7, 17.6 + y * 0.7, 0.47), Color(1, 1, 1), 8.0)
	var beam := SpotLight3D.new()
	beam.position = Vector3(0, 17.5, 0.8)
	beam.rotation_degrees = Vector3(-55, 0, 0)
	beam.light_energy = 12.0
	beam.spot_range = 60.0
	beam.spot_angle = 50.0
	result.add_child(beam)
	return result


## The pile-up against the pit wall: cars on their sides and roofs, wheels and wings
## scattered, a tyre barrier, small fires and smoke. The wall runs along X at z = -2.
static func crash_pile() -> Node3D:
	var pile := Node3D.new()
	add_box(pile, Vector3(30, 1.2, 0.6), Vector3(0, 0.6, -2.4), Color(0.6, 0.6, 0.58))
	for i in 10:
		add_box(pile, Vector3(3, 0.25, 0.62), Vector3(-13.5 + i * 3, 1.05, -2.4), Color(0.9, 0.15, 0.15) if i % 2 else Color(0.95, 0.95, 0.95))
	# The tyre barrier, stacked in front of the wall.
	for i in 24:
		for level in 3:
			var tyre := MeshInstance3D.new()
			var ring := TorusMesh.new()
			ring.inner_radius = 0.18
			ring.outer_radius = 0.36
			ring.material = material(Color(0.05, 0.05, 0.05))
			tyre.mesh = ring
			tyre.position = Vector3(-12 + i * 0.72 + level * 0.2, 0.12 + level * 0.25, -1.7)
			pile.add_child(tyre)
	var wrecks := [
		[Vector3(-2.5, 0.2, -0.5), Vector3(0, 70, 85), "#d4a020"],
		[Vector3(-0.3, 0.15, 0.4), Vector3(0, 150, 0), "#9a2b2b"],
		[Vector3(-1.2, 1.4, -0.1), Vector3(0, 30, 175), "#2b4f9a"],
		[Vector3(2.2, 0.15, 0.2), Vector3(10, 110, -20), "#3b3b3f"],
		[Vector3(4.4, 0.4, -0.6), Vector3(0, 60, 95), "#5d2b8a"],
		[Vector3(-5.0, 0.1, 1.2), Vector3(0, 200, 10), "#2b8a5d"],
	]
	for wreck in wrecks:
		var body := car({"paint": wreck[2], "neon": "#ff1a1a"})
		body.position = wreck[0]
		body.rotation_degrees = wreck[1]
		pile.add_child(body)
	for i in 30:
		var piece := add_box(pile, Vector3(randf_range(0.2, 1.0), 0.05, randf_range(0.1, 0.5)),
				Vector3(randf_range(-7, 7), 0.03, randf_range(-1, 5)), Color(0.15, 0.15, 0.16) if i % 3 else Color(0.85, 0.65, 0.15))
		piece.rotation.y = randf() * TAU
	for spot in [Vector3(6, 0.35, 3), Vector3(-6.5, 0.35, 3.5)]:
		add_cylinder(pile, 0.33, 0.3, spot, Color(0.05, 0.05, 0.05), 0.0, 16).rotation.x = PI / 2
	for spot in [Vector3(-2, 0, -0.5), Vector3(3.5, 0, 0.2)]:
		var flames := fire(0.9)
		flames.position = spot
		pile.add_child(flames)
	add_smoke(pile, Vector3(0, 2, -0.5), Vector3(6, 1, 2), 3.0, Color(0.15, 0.14, 0.14))
	add_sparks(pile, Vector3(-1.2, 1.5, 0), Color(1, 0.8, 0.4))
	return pile


## A rainy Kettle backstreet years later: an open garage door at (0, 0, -3) lit by a bare bulb,
## a go-kart frame being welded inside, and blue welding sparks.
static func backstreet() -> Node3D:
	var street := Node3D.new()
	add_shape(street, Vector3(20, 0.2, 20), Vector3(0, -0.1, 0), Surfaces.WET_ASPHALT)
	var brick := facade(Color(0.3, 0.17, 0.12), [NEON[0], NEON[2], NEON[1]], 0.35)
	add_shape(street, Vector3(5, 10, 1), Vector3(-5, 5, -3.5), brick)
	add_shape(street, Vector3(5, 10, 1), Vector3(5, 5, -3.5), brick)
	add_shape(street, Vector3(5, 6, 1), Vector3(0, 7, -3.5), brick)
	add_shape(street, Vector3(1, 12, 20), Vector3(-7.5, 6, 3), brick)
	add_shape(street, Vector3(1, 12, 20), Vector3(7.5, 6, 3), facade(Color(0.2, 0.2, 0.22), [NEON[4], NEON[3]], 0.4))
	# Inside the garage.
	add_box(street, Vector3(5, 4, 0.2), Vector3(0, 2, -8), Color(0.22, 0.2, 0.18))
	add_box(street, Vector3(0.2, 4, 4.5), Vector3(-2.5, 2, -5.8), Color(0.22, 0.2, 0.18))
	add_box(street, Vector3(0.2, 4, 4.5), Vector3(2.5, 2, -5.8), Color(0.22, 0.2, 0.18))
	add_box(street, Vector3(5, 0.5, 0.3), Vector3(0, 3.9, -3.5), Color(0.3, 0.3, 0.32))
	for i in 8:
		add_box(street, Vector3(0.3, 0.4, 0.05), Vector3(-2.0 + i * 0.55, 2.2, -7.85), [Color(0.6, 0.6, 0.62), Color(0.7, 0.3, 0.1)][i % 2])
	add_box(street, Vector3(0.02, 0.6, 0.02), Vector3(0, 3.6, -5.5), Color(0.1, 0.1, 0.1))
	add_box(street, Vector3(0.12, 0.15, 0.12), Vector3(0, 3.25, -5.5), Color(1, 0.85, 0.55), 6.0)
	add_light(street, Vector3(0, 3.0, -5.5), Color(1, 0.8, 0.5), 2.5, 7.0)
	# The go-kart frame and its wheels.
	for z in [-6.2, -5.0]:
		add_box(street, Vector3(1.8, 0.05, 0.05), Vector3(0.3, 0.3, z), Color(0.6, 0.6, 0.62))
	for x in [-0.5, 1.1]:
		add_box(street, Vector3(0.05, 0.05, 1.2), Vector3(x, 0.3, -5.6), Color(0.6, 0.6, 0.62))
		for z in [-6.3, -4.9]:
			add_cylinder(street, 0.2, 0.15, Vector3(x, 0.2, z), Color(0.05, 0.05, 0.05), 0.0, 12).rotation.x = PI / 2
	add_sparks(street, Vector3(0.3, 0.35, -5.0), Color(0.6, 0.85, 1))
	var welding := add_light(street, Vector3(0.3, 0.6, -4.8), Color(0.5, 0.8, 1), 3.0, 4.0)
	welding.add_to_group("flicker")
	var neon_sign := Node3D.new()
	street.add_child(neon_sign)
	add_neon_sign(neon_sign, Vector3(0.1, 0.6, 2.2), Vector3(-6.9, 4.5, 1), NEON[0])
	add_light(street, Vector3(-6, 4.5, 1), NEON[0], 2.0, 8.0)
	add_rain(street, Vector3(14, 12, 12))
	return street


## A row of pit garages along +X with their roll-up doors facing +Z, each 6 m wide.
## The second is Jax's rented bay, its door stuck half open. The last is Helix bay 01:
## white, spotless and glass-fronted, lit like an operating theatre.
static func pit_row() -> Node3D:
	var row := Node3D.new()
	var wall := Color(0.3, 0.3, 0.32)
	var door := Color(0.32, 0.33, 0.35)
	for i in 6:
		var x := 3.0 + i * 6.0
		var is_helix := i == 5
		var paint := Color(0.92, 0.93, 0.95) if is_helix else wall
		add_box(row, Vector3(6, 4.2, 0.3), Vector3(x, 2.1, -5), paint)
		add_box(row, Vector3(0.3, 4.2, 5), Vector3(x - 3, 2.1, -2.5), paint)
		add_box(row, Vector3(6.3, 0.3, 5.4), Vector3(x, 4.35, -2.5), paint)
		add_box(row, Vector3(6, 0.25, 5), Vector3(x, 0.02, -2.5), paint.darkened(0.4))
		if is_helix:
			add_shape(row, Vector3(5.6, 3.6, 0.05), Vector3(x, 1.9, 0), glass(Color(0.75, 0.85, 0.95)))
			add_box(row, Vector3(4, 0.08, 1.2), Vector3(x, 4.1, -2.5), Color(1, 1, 1), 4.0)
			add_light(row, Vector3(x, 3.2, -1.5), Color(0.95, 0.97, 1), 4.0, 9.0)
			add_text(row, "HELIX  01", Vector3(x, 3.85, 0.2), Color(1, 0.3, 0.75), 0.012)
			continue
		# The roll-up door: down on most bays, stuck half open and crooked on Jax's.
		var bottom := 2.1 if i == 1 else 0.0
		var curtain := add_box(row, Vector3(5.6, 4.0 - bottom, 0.06), Vector3(x, bottom + (4.0 - bottom) / 2.0, 0), door.darkened(0.1 * (i % 3)))
		if i == 1:
			curtain.rotation.z = 0.04
			add_light(row, Vector3(x, 2.4, -2.5), Color(1, 0.75, 0.45), 2.0, 6.0)
		for k in int((4.0 - bottom) / 0.3):
			add_box(row, Vector3(5.6, 0.02, 0.08), Vector3(x, 4.0 - k * 0.3, 0.02), door.darkened(0.35))
		add_text(row, "%02d" % (i + 2), Vector3(x + 2.4, 3.85, 0.1), Color(0.9, 0.9, 0.8), 0.006)
	add_box(row, Vector3(0.3, 4.2, 5), Vector3(36, 2.1, -2.5), Color(0.92, 0.93, 0.95))
	# The floodlit pit lane in front of the bays.
	for x: float in [6.0, 18.0, 30.0]:
		add_light(row, Vector3(x, 6.0, 4.0), Color(0.85, 0.9, 1), 3.0, 14.0)
	return row


## Jax's Mark One: a cargo-loader exosuit on a stand, facing +Z. Mismatched carbon plates
## on its right side, bare frame on its left, an empty core slot in its chest, MK I on the
## shoulder. "tarp" is "on", "half" (half pulled off) or "off" (in a heap on the floor).
## "live" lights the core slot and the piping cyan.
static func loader_suit(tarp: String, live: bool) -> Node3D:
	var suit := Node3D.new()
	var frame := Color(0.22, 0.22, 0.24)
	var plate := Color(0.09, 0.09, 0.1)
	var yellow := Color(0.75, 0.55, 0.1)
	# The stand.
	add_box(suit, Vector3(1.3, 0.08, 1.0), Vector3(0, 0.04, 0), Color(0.15, 0.15, 0.16))
	for x: float in [-0.6, 0.6]:
		add_box(suit, Vector3(0.08, 2.3, 0.08), Vector3(x, 1.15, -0.42), frame)
	add_box(suit, Vector3(1.28, 0.08, 0.08), Vector3(0, 2.3, -0.42), frame)
	# Legs and feet.
	for side: float in [-1.0, 1.0]:
		add_box(suit, Vector3(0.3, 0.12, 0.45), Vector3(side * 0.22, 0.14, 0.05), yellow.darkened(0.3))
		add_box(suit, Vector3(0.22, 0.6, 0.26), Vector3(side * 0.22, 0.5, 0), frame)
		add_box(suit, Vector3(0.26, 0.55, 0.3), Vector3(side * 0.22, 1.05, 0), plate if side > 0 else frame)
	# Hips and the chest cage.
	add_box(suit, Vector3(0.62, 0.22, 0.36), Vector3(0, 1.42, 0), frame)
	for x: float in [-0.36, 0.36]:
		add_box(suit, Vector3(0.05, 0.75, 0.5), Vector3(x, 1.88, 0), frame)
	add_box(suit, Vector3(0.78, 0.05, 0.5), Vector3(0, 2.25, 0), frame)
	add_box(suit, Vector3(0.78, 0.05, 0.5), Vector3(0, 1.52, 0), frame)
	# Carbon plates on the right only. The left is still bare frame.
	add_box(suit, Vector3(0.36, 0.62, 0.05), Vector3(0.18, 1.88, 0.26), plate)
	add_box(suit, Vector3(0.34, 0.6, 0.05), Vector3(0.18, 1.88, -0.26), plate)
	for y: float in [1.65, 1.88, 2.1]:
		add_box(suit, Vector3(0.36, 0.03, 0.03), Vector3(-0.18, y, 0.25), frame.lightened(0.2))
	# The core slot in the middle of the chest.
	var core_glow := 4.0 if live else 0.0
	var slot := add_cylinder(suit, 0.12, 0.08, Vector3(0, 1.9, 0.27), CYAN if live else Color(0.05, 0.05, 0.06), core_glow)
	slot.rotation.x = PI / 2
	add_cylinder(suit, 0.15, 0.05, Vector3(0, 1.9, 0.25), Color(0.45, 0.45, 0.48)).rotation.x = PI / 2
	# Shoulders, arms and the loader clamps.
	for side: float in [-1.0, 1.0]:
		var bare := side < 0.0
		add_box(suit, Vector3(0.32, 0.24, 0.42), Vector3(side * 0.56, 2.15, 0), frame if bare else plate)
		add_box(suit, Vector3(0.12 if bare else 0.2, 0.55, 0.14 if bare else 0.22), Vector3(side * 0.6, 1.75, 0), frame if bare else plate)
		add_box(suit, Vector3(0.22, 0.5, 0.26), Vector3(side * 0.6, 1.22, 0.06), yellow.darkened(0.2))
		for z: float in [-0.06, 0.18]:
			add_box(suit, Vector3(0.06, 0.22, 0.06), Vector3(side * 0.6, 0.86, z), Color(0.5, 0.5, 0.52))
	add_text(suit, "MK I", Vector3(0.56, 2.2, 0.22), Color(0.92, 0.92, 0.9), 0.004)
	# The head cage, open at the front.
	add_box(suit, Vector3(0.42, 0.05, 0.4), Vector3(0, 2.62, 0), frame)
	for x: float in [-0.19, 0.19]:
		add_box(suit, Vector3(0.04, 0.35, 0.04), Vector3(x, 2.45, 0.17), frame)
	if live:
		add_box(suit, Vector3(0.02, 0.6, 0.02), Vector3(0.0, 1.88, 0.28), CYAN, 3.0)
		add_light(suit, Vector3(0, 1.9, 0.7), CYAN, 2.5, 4.0)
	# The tarp.
	var cloth := Color(0.12, 0.18, 0.14)
	match tarp:
		"on":
			add_box(suit, Vector3(1.4, 2.5, 1.05), Vector3(0, 1.3, 0), cloth)
		"half":
			add_box(suit, Vector3(0.75, 2.5, 1.05), Vector3(-0.35, 1.3, 0), cloth)
			var hanging := add_box(suit, Vector3(0.7, 1.2, 0.06), Vector3(0.45, 0.6, 0.55), cloth)
			hanging.rotation.x = -0.35
		"off":
			var heap := add_box(suit, Vector3(1.2, 0.18, 0.9), Vector3(1.1, 0.09, 0.5), cloth)
			heap.rotation.y = 0.4
	return suit


## A Helix crash test dummy on a stack of three tyres, the kind Rook sets up for the suit test.
static func dummy() -> Node3D:
	var result := tyres(3)
	var skin := Color(0.85, 0.7, 0.45)
	add_box(result, Vector3(0.45, 0.62, 0.26), Vector3(0, 1.13, 0), skin)
	add_box(result, Vector3(0.47, 0.06, 0.27), Vector3(0, 1.2, 0), MAGENTA, 1.0)
	add_cylinder(result, 0.13, 0.26, Vector3(0, 1.6, 0), skin)
	for side: float in [-1.0, 1.0]:
		var arm := add_box(result, Vector3(0.12, 0.5, 0.12), Vector3(side * 0.3, 1.1, 0.05), skin.darkened(0.1))
		arm.rotation.z = side * 0.25
	add_text(result, "HELIX", Vector3(0, 1.3, 0.14), Color(0.1, 0.1, 0.1), 0.0025)
	return result


## Old tyres stacked on their sides.
static func tyres(count: int) -> Node3D:
	var result := Node3D.new()
	for i in count:
		add_cylinder(result, 0.38, 0.25, Vector3(sin(i * 1.7) * 0.04, 0.13 + i * 0.26, 0), Color(0.05, 0.05, 0.05))
	return result


## A racing helmet with a dark visor, facing +Z.
static func helmet() -> Node3D:
	var result := Node3D.new()
	var shell := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.16
	mesh.height = 0.3
	mesh.material = material(Color(0.85, 0.85, 0.82))
	shell.mesh = mesh
	result.add_child(shell)
	add_box(result, Vector3(0.22, 0.08, 0.04), Vector3(0, 0.02, 0.14), Color(0.05, 0.05, 0.07))
	add_box(result, Vector3(0.02, 0.2, 0.3), Vector3(0, 0.08, 0), CYAN, 1.5)
	return result
