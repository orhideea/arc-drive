extends RefCounted
## The "dock" dressing kit: a wet timber pier over black water, with lamps, bollards, nets,
## cranes, a moored barge and the city across the harbour. Also builds the shipping
## containers and crate stacks a place lists in its "props".
## Built with the pieces of places/place_dressing.gd.

const Surfaces := preload("res://materials/surfaces.gd")
const PROPS := preload("res://cutscene/cutscene_props.gd")
const WATER_LEVEL := -1.6
const LAMP_COLOR := Color(1, 0.72, 0.36)
const HELIX_PINK := Color(1, 0.2, 0.55)
const CARGO_COLORS := [Color(0.42, 0.17, 0.12), Color(0.12, 0.3, 0.38), Color(0.4, 0.33, 0.12), Color(0.2, 0.23, 0.4)]

var kit: RefCounted
var half: Vector3


func _init(dressing: RefCounted) -> void:
	kit = dressing
	half = dressing.half


func build() -> void:
	add_water()
	add_edges()
	add_lamps()
	add_route_paint()
	add_fence()
	add_nets()
	add_clutter()
	add_cranes()
	add_barge()
	add_far_shore()


func add_water() -> void:
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.008, 0.022, 0.035)
	water.roughness = 0.08
	water.metallic = 0.3
	var ripples := NoiseTexture2D.new()
	ripples.noise = FastNoiseLite.new()
	ripples.seamless = true
	ripples.as_normal_map = true
	ripples.bump_strength = 3.0
	water.normal_enabled = true
	water.normal_texture = ripples
	water.uv1_triplanar = true
	water.uv1_scale = Vector3.ONE / 14.0
	kit.box(Vector3(500, 0.2, 500), Vector3(0, WATER_LEVEL, 0), water)


## The pier's sides going down into the water, its pilings, and bollards with chain along
## the three edges that look onto the harbour.
func add_edges() -> void:
	var timber := Surfaces.tinted(Surfaces.WOOD, Color(0.14, 0.1, 0.07))
	var iron := Surfaces.tinted(Surfaces.DARK_METAL, Color(0.16, 0.16, 0.18))
	var hazard: StandardMaterial3D = kit.paint(Color(0.85, 0.65, 0.05))
	var walls: Array = kit.walls()
	for wall in [walls[0], walls[2], walls[3]]:
		kit.box(kit.span(wall, 0.4, 0.5), kit.on_wall(wall, -0.2, -0.45), timber)
		kit.box(kit.span(wall, 0.25, 0.02), kit.on_wall(wall, 0.35, 0.01), hazard)
		var along: float = -wall.length / 2.0 + 1.0
		while along < wall.length / 2.0:
			kit.cylinder(0.22, 2.4, kit.on_wall(wall, -0.45, -1.1, along), timber)
			kit.cylinder(0.14, 0.55, kit.on_wall(wall, -0.05, 0.27, along), iron)
			kit.sphere(0.19, kit.on_wall(wall, -0.05, 0.57, along), iron)
			along += 3.5
		kit.box(kit.span(wall, 0.04, 0.04), kit.on_wall(wall, -0.05, 0.42), iron)


## Sodium lamps down both sides, each throwing its own pool of light on the boards.
func add_lamps() -> void:
	var post := Surfaces.tinted(Surfaces.DARK_METAL, Color(0.22, 0.23, 0.26))
	for side: float in [-1.0, 1.0]:
		for z: float in [14.0, 3.0, -8.0, -19.0]:
			var at := Vector3(side * (half.x - 0.4), 0, z + side * 2.5)
			kit.cylinder(0.08, 5.0, at + Vector3(0, 2.5, 0), post)
			kit.box(Vector3(1.4, 0.1, 0.1), at + Vector3(-side * 0.65, 5.0, 0), post)
			var head := at + Vector3(-side * 1.3, 4.9, 0)
			kit.box(Vector3(0.45, 0.16, 0.3), head, post)
			kit.box(Vector3(0.35, 0.05, 0.22), head - Vector3(0, 0.1, 0), kit.glow(LAMP_COLOR, 6.0))
			var light := SpotLight3D.new()
			light.position = head - Vector3(0, 0.2, 0)
			light.rotation = Vector3(-PI / 2.0, 0, 0)
			light.light_color = LAMP_COLOR
			light.light_energy = 14.0
			light.spot_range = 9.0
			light.spot_angle = 55.0
			kit.place.add_child(light)


## Painted arrows from the gate to the far berth, so the way on reads at a glance.
func add_route_paint() -> void:
	for spot: Array in [[Vector2(0, 16), 0.0], [Vector2(3.5, 9.5), -25.0], [Vector2(-3, 0.5), 30.0],
			[Vector2(1.5, -12.5), 35.0], [Vector2(-3.5, -16.5), 60.0]]:
		add_floor_text("▲", spot[0], spot[1], 0.012)
	add_floor_text("BERTH 9  ·  HELIX CARGO", Vector2(0, 14.6), 0.0, 0.005)
	add_floor_text("LOADING ONLY", Vector2(-6, -15.6), 0.0, 0.006)
	var paint: StandardMaterial3D = kit.paint(Color(0.85, 0.65, 0.05))
	# A painted bay round the crate.
	for offset: Vector3 in [Vector3(0, 0, -1.4), Vector3(0, 0, 1.4)]:
		kit.box(Vector3(2.9, 0.012, 0.12), Vector3(-6, 0.006, -18) + offset, paint)
	for offset: Vector3 in [Vector3(-1.4, 0, 0), Vector3(1.4, 0, 0)]:
		kit.box(Vector3(0.12, 0.012, 2.9), Vector3(-6, 0.006, -18) + offset, paint)


func add_floor_text(text: String, at: Vector2, yaw: float, pixel_size: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 128
	label.pixel_size = pixel_size
	label.modulate = Color(0.9, 0.7, 0.1, 0.8)
	label.outline_size = 0
	label.shaded = true
	label.position = Vector3(at.x, 0.02, at.y)
	label.rotation = Vector3(-PI / 2.0, deg_to_rad(yaw), 0)
	kit.place.add_child(label)


## The chain-link fence and open gate on the shore side, behind where Jax comes in.
func add_fence() -> void:
	var steel: StandardMaterial3D = kit.paint(Color(0.45, 0.47, 0.5))
	var posts: Array[Transform3D] = []
	var wires: Array[Transform3D] = []
	var x := -half.x
	while x <= half.x:
		if absf(x) > 1.6:
			posts.append(Transform3D(Basis.IDENTITY, Vector3(x, 1.2, half.z)))
			for y: float in [0.3, 0.7, 1.1, 1.5, 1.9, 2.3]:
				wires.append(Transform3D(Basis.IDENTITY, Vector3(x + 0.25, y, half.z)))
		x += 0.5
	var post := BoxMesh.new()
	post.size = Vector3(0.04, 2.4, 0.04)
	kit.repeats(post, steel, posts)
	var wire := BoxMesh.new()
	wire.size = Vector3(0.5, 0.02, 0.02)
	kit.repeats(wire, steel, wires)
	for side: float in [-1.6, 1.6]:
		kit.box(Vector3(0.14, 2.8, 0.14), Vector3(side, 1.4, half.z), steel)
	# The frame the far end's sign hangs from.
	var rust := Surfaces.tinted(Surfaces.RUSTY_METAL, Color(0.35, 0.28, 0.2))
	for side: float in [-3.0, 3.0]:
		kit.box(Vector3(0.25, 4.2, 0.25), Vector3(side, 2.1, -half.z + 0.1), rust)
	kit.box(Vector3(6.3, 0.25, 0.25), Vector3(0, 4.2, -half.z + 0.1), rust)


## Fishing nets hung to dry on racks, with their cork floats.
func add_nets() -> void:
	var timber := Surfaces.tinted(Surfaces.WOOD, Color(0.3, 0.22, 0.14))
	var twine: StandardMaterial3D = kit.paint(Color(0.25, 0.42, 0.38))
	var cork: StandardMaterial3D = kit.paint(Color(0.8, 0.35, 0.1))
	for at: Vector3 in [Vector3(-half.x + 1.0, 0, 13.0), Vector3(half.x - 1.0, 0, -3.0), Vector3(-half.x + 1.0, 0, -11.0)]:
		for z: float in [-1.6, 1.6]:
			kit.cylinder(0.07, 2.0, at + Vector3(0, 1.0, z), timber)
		kit.box(Vector3(0.1, 0.1, 3.4), at + Vector3(0, 2.0, 0), timber)
		# Solid, so Jax walks round it and the camera never looks out from inside it.
		var rack := solid(Vector3(0.6, 2.0, 3.4), at + Vector3(0, 1.0, 0))
		kit.place.add_child(rack)
		var strands: Array[Transform3D] = []
		for i in 17:
			var z := -1.6 + i * 0.2
			strands.append(Transform3D(Basis(Vector3.RIGHT, 0.45), at + Vector3(0, 1.2, z)))
			strands.append(Transform3D(Basis(Vector3.RIGHT, -0.45), at + Vector3(0, 1.2, z)))
		var strand := BoxMesh.new()
		strand.size = Vector3(0.012, 1.7, 0.012)
		kit.repeats(strand, twine, strands)
		for i in 6:
			kit.sphere(0.09, at + Vector3(0.05, 0.45, -1.4 + i * 0.55), cork)


## Coiled rope, pallets, drums and tyre fenders around the edges.
func add_clutter() -> void:
	var rope: StandardMaterial3D = kit.paint(Color(0.55, 0.45, 0.28))
	for at: Vector3 in [Vector3(-10.5, 0, 17.5), Vector3(10.8, 0, 3.0), Vector3(-10.8, 0, -5.0), Vector3(10.5, 0, -17.5)]:
		for turn in 3:
			var coil := TorusMesh.new()
			coil.inner_radius = 0.28 - turn * 0.02
			coil.outer_radius = 0.44 - turn * 0.02
			kit.add_mesh(coil, at + Vector3(0, 0.07 + turn * 0.12, 0), rope)
	for at: Vector3 in [Vector3(10.8, 0, 16.0), Vector3(11.3, 0, 14.4), Vector3(-11.2, 0, 7.5), Vector3(11.2, 0, -14.0)]:
		kit.solid_drum(at, Surfaces.tinted(Surfaces.RUSTY_METAL, CARGO_COLORS[int(absf(at.z)) % CARGO_COLORS.size()]))
	for at: Vector3 in [Vector3(-10.6, 0, -17.0), Vector3(9.8, 0, 19.0)]:
		for layer in 4:
			kit.box(Vector3(1.2, 0.06, 1.0), at + Vector3(0, 0.05 + layer * 0.14, 0), Surfaces.WOOD)
			for x: float in [-0.5, 0.0, 0.5]:
				kit.box(Vector3(0.12, 0.08, 1.0), at + Vector3(x, 0.12 + layer * 0.14, 0), Surfaces.WOOD)


## Two gantry cranes standing in the water off each side, with their jibs over the pier.
func add_cranes() -> void:
	var yellow := Surfaces.tinted(Surfaces.RUSTY_METAL, Color(0.75, 0.52, 0.08))
	var cable: StandardMaterial3D = kit.paint(Color(0.1, 0.1, 0.1))
	for crane: Array in [[-1.0, -6.0], [1.0, 6.0]]:
		var side: float = crane[0]
		var x: float = side * (half.x + 5.0)
		var z: float = crane[1]
		for dx: float in [-2.0, 2.0]:
			for dz: float in [-2.5, 2.5]:
				kit.box(Vector3(0.45, 14.0, 0.45), Vector3(x + dx, 5.4, z + dz), yellow)
		kit.box(Vector3(5.0, 0.8, 5.8), Vector3(x, 12.6, z), yellow)
		kit.box(Vector3(2.2, 1.8, 2.2), Vector3(x, 14.0, z), yellow)
		kit.box(Vector3(1.6, 0.6, 0.05), Vector3(x - side * 1.11, 14.2, z), kit.glow(Color(1, 0.85, 0.5), 2.0))
		# The jib reaches in over the pier, with a container hanging from it.
		kit.box(Vector3(16.0, 0.6, 0.8), Vector3(x - side * 7.0, 13.4, z), yellow)
		var hook_x: float = x - side * 13.0
		for dz: float in [-0.8, 0.8]:
			kit.box(Vector3(0.05, 5.4, 0.05), Vector3(hook_x, 10.4, z + dz), cable)
		kit.box(Vector3(2.4, 2.4, 5.0), Vector3(hook_x, 6.6, z), Surfaces.tinted(Surfaces.CORRUGATED_METAL, CARGO_COLORS[1]))
		kit.sphere(0.25, Vector3(x, 15.2, z), kit.glow(Color(1, 0.1, 0.1), 5.0))


## A cargo barge tied up along one side, loaded with containers.
func add_barge() -> void:
	var hull := Surfaces.tinted(Surfaces.RUSTY_METAL, Color(0.14, 0.1, 0.1))
	var x := -half.x - 6.5
	kit.box(Vector3(7.0, 2.2, 22.0), Vector3(x, -0.9, 10.0), hull)
	kit.box(Vector3(7.2, 0.25, 22.2), Vector3(x, 0.3, 10.0), Surfaces.tinted(Surfaces.RUSTY_METAL, Color(0.45, 0.14, 0.1)))
	for i in 5:
		for level in 1 + i % 2:
			var look := Surfaces.tinted(Surfaces.CORRUGATED_METAL, CARGO_COLORS[(i + level) % CARGO_COLORS.size()])
			kit.box(Vector3(5.0, 2.3, 3.4), Vector3(x, 1.6 + level * 2.35, 2.0 + i * 3.7), look)
	# The wheelhouse at the stern, its windows lit.
	kit.box(Vector3(4.0, 3.0, 2.6), Vector3(x, 1.9, 21.0), kit.paint(Color(0.6, 0.62, 0.6)))
	kit.box(Vector3(3.4, 0.8, 0.05), Vector3(x, 2.6, 19.68), kit.glow(Color(1, 0.8, 0.45), 2.0))


## The city across the harbour: towers far enough off to read as a skyline.
func add_far_shore() -> void:
	for i in 34:
		var angle: float = i * TAU / 34.0 + kit.dice.randf_range(-0.05, 0.05)
		var distance: float = kit.dice.randf_range(90.0, 150.0)
		var width: float = kit.dice.randf_range(9.0, 18.0)
		var tall: float = kit.dice.randf_range(10.0, 45.0)
		var light: Color = [Color(0, 0.9, 1), Color(1, 0.3, 0.6), Color(1, 0.8, 0.55), Color(1, 0.8, 0.55)][i % 4]
		var look := PROPS.facade(Color(0.06, 0.07, 0.1), [light], 0.3)
		kit.box(Vector3(width, tall, width), Vector3(cos(angle) * distance, tall / 2.0 + WATER_LEVEL, sin(angle) * distance), look)


## A shipping container: the box of prop "box" in prop "color", ribbed, with doors at one
## end and prop "container" stencilled on its long sides. Solid.
static func container(prop: Dictionary, color: Color) -> Node3D:
	var size := Vector3(prop.box[0], prop.box[1], prop.box[2])
	var body := solid(size, Vector3(prop.at[0], prop.at[1], prop.at[2]))
	PROPS.add_shape(body, size - Vector3(0.1, 0.1, 0.1), Vector3.ZERO, Surfaces.tinted(Surfaces.CORRUGATED_METAL, color))
	var long_x := size.x >= size.z
	var length := size.x if long_x else size.z
	var width := size.z if long_x else size.x
	# Built lying along X, then turned if the container lies along Z.
	var frame := Node3D.new()
	body.add_child(frame)
	if not long_x:
		frame.rotation.y = PI / 2.0
	var trim := Surfaces.tinted(Surfaces.DARK_METAL, color.darkened(0.45))
	var rib := Surfaces.tinted(Surfaces.PAINT, color.lightened(0.08))
	for side: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			PROPS.add_shape(frame, Vector3(length, 0.14, 0.14), Vector3(0, y * (size.y - 0.14) / 2.0, side * (width - 0.14) / 2.0), trim)
		for end: float in [-1.0, 1.0]:
			PROPS.add_shape(frame, Vector3(0.16, size.y, 0.16), Vector3(end * (length - 0.16) / 2.0, 0, side * (width - 0.16) / 2.0), trim)
		var x := -length / 2.0 + 0.4
		while x < length / 2.0 - 0.3:
			PROPS.add_shape(frame, Vector3(0.14, size.y - 0.3, 0.05), Vector3(x, 0, side * (width / 2.0 - 0.03)), rib)
			x += 0.42
		var label := PROPS.floating_text(prop.container, Color(0.92, 0.92, 0.88), 0.0045)
		label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		label.double_sided = false
		label.position = Vector3(0, 0.45, side * (width / 2.0 + 0.02))
		label.rotation.y = 0.0 if side > 0.0 else PI
		frame.add_child(label)
	for z: float in [-0.5, -0.18, 0.18, 0.5]:
		PROPS.add_box(frame, Vector3(0.05, size.y - 0.3, 0.05), Vector3(length / 2.0, 0, z * width * 0.8), Color(0.6, 0.62, 0.65))
	return body


## Two Helix cargo crates, one on the other: tall enough to stand behind.
static func crate_stack(prop: Dictionary) -> Node3D:
	var size := Vector3(prop.box[0], prop.box[1], prop.box[2])
	var body := solid(size, Vector3(prop.at[0], prop.at[1], prop.at[2]))
	var shell := Surfaces.tinted(Surfaces.PAINT, Color(0.55, 0.57, 0.62))
	var edge := Surfaces.tinted(Surfaces.DARK_METAL, Color(0.2, 0.2, 0.22))
	var half_height := size.y / 2.0
	for level: float in [-0.5, 0.5]:
		var middle := Vector3(0.0 if level < 0 else 0.06, level * half_height, 0)
		PROPS.add_shape(body, Vector3(size.x - 0.08, half_height - 0.08, size.z - 0.08), middle, shell)
		PROPS.add_shape(body, Vector3(size.x - 0.04, 0.08, size.z - 0.04), middle + Vector3(0, half_height / 2.0 - 0.06, 0), edge)
		PROPS.add_box(body, Vector3(size.x - 0.06, 0.1, size.z - 0.06), middle - Vector3(0, 0.12, 0), HELIX_PINK, 1.2)
		for side: float in [-1.0, 1.0]:
			var label := PROPS.floating_text("HELIX", Color(0.1, 0.1, 0.14), 0.0035)
			label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
			label.double_sided = false
			label.outline_size = 0
			label.position = middle + Vector3(0, 0.1, side * (size.z / 2.0 - 0.02))
			label.rotation.y = 0.0 if side > 0.0 else PI
			body.add_child(label)
	return body


static func solid(size: Vector3, at: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = at
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	return body
