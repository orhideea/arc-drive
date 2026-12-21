extends RefCounted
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
		"pit_desk":
			prop = pit_desk()
		"fence":
			prop = fence(info.get("length", 20.0))
		"fire":
			prop = fire()
		"van":
			prop = van()
		"shutter":
			prop = shutter(info.get("open", 0.0), info.get("hole", false))
		"debris":
			prop = debris()
		"big_screen":
			prop = big_screen(info.text)
		"sign":
			var label := floating_text(info.text, color, info.get("size", 0.01))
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
		"box":
			prop = Node3D.new()
			var size: Array = info.size
			add_box(prop, Vector3(size[0], size[1], size[2]), Vector3.ZERO, color, info.get("energy", 0.0))
	prop.position = Vector3(info.at[0], info.at[1], info.at[2])
	prop.rotation_degrees = Vector3(info.get("pitch", 0.0), info.get("yaw", 0.0), info.get("roll", 0.0))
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


static func add_box(parent: Node3D, size: Vector3, position: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material(color, glow)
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
	var body: Car = CAR.instantiate()
	body.player_controlled = false
	body.freeze = true
	var design: Dictionary = Game.DEFAULT_DESIGN.duplicate()
	design.paint = Color.html(info.get("paint", "#4d525e"))
	design.neon = Color.html(info.get("neon", "#00e5ff"))
	body.ready.connect(body.apply_design.bind(design))
	return body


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


## Flames and their light. The cutscene makes lights in the "flicker" group flicker.
static func fire() -> Node3D:
	var result := Node3D.new()
	for i in 5:
		var flame := add_box(result, Vector3(0.6, 1.2 + i * 0.3, 0.6), Vector3(randf_range(-1.5, 1.5), 0.6, randf_range(-1, 1)), Color(1, 0.45, 0.1), 6.0)
		flame.rotation.y = randf() * PI
	var light := add_light(result, Vector3(0, 2, 0), Color(1, 0.5, 0.15), 6.0, 18.0)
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
static func shutter(open: float, hole: bool) -> Node3D:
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
	add_box(rock, Vector3(14, 6, 1), Vector3(0, 1.5, -2.5), Color(0.06, 0.06, 0.08))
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
	# Dark water above the rock.
	add_box(rock, Vector3(14, 0.05, 6), Vector3(0, 4.6, 0), Color(0.02, 0.06, 0.1, 0.8), 0.3)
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
	sphere.material = material(Color(0.85, 0.95, 1, 0.25), 0.5)
	ball.mesh = sphere
	ball.position.y = size * 1.3
	result.add_child(ball)
	# The city inside: a few towers, the tallest one red-magenta like Helix Tower.
	for i in 7:
		var angle := i * TAU / 7.0
		var height := size * (0.25 + (i % 3) * 0.15)
		var spot := Vector3(cos(angle) * size * 0.45, size * 0.55 + height / 2.0, sin(angle) * size * 0.45)
		add_box(result, Vector3(size * 0.14, height, size * 0.14), spot, Color(1, 0.85, 0.6), 2.0)
	add_box(result, Vector3(size * 0.16, size * 0.7, size * 0.16), Vector3(0, size * 0.9, 0), MAGENTA, 3.0)
	if cracked:
		for i in 3:
			var crack := add_box(result, Vector3(size * 0.03, size * 1.2, size * 0.03), Vector3(0, size * 1.3, 0), CYAN, 6.0)
			crack.rotation = Vector3(0.4 * i, i * 1.1, 0.7)
			crack.position += Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * size * 0.95
	add_light(result, Vector3(0, size * 1.3, 0), Color(1, 1, 1), 1.5, size * 8.0)
	return result
