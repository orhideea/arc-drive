extends "res://props/batched.gd"
## The rest of the Kettle around Kettle Street: towers behind the street's buildings, shacks
## stacked on their roofs, bridges, cables and pipes overhead, neon, steam, districts
## climbing the tunnel walls and the arches of the tunnel roof. Further out it is the older
## undercity: brass, verdigris domes, stone viaducts and green gas light.
##
## None of it can be reached, so it is all drawn in batches (props/batched.gd).

const Surfaces := preload("res://materials/surfaces.gd")

const MAGENTA := Color(1, 0.1, 0.55)
const CYAN := Color(0, 0.9, 1)
const AMBER := Color(1, 0.62, 0.2)
const GREEN := Color(0.65, 1, 0.35)
const VIOLET := Color(0.65, 0.35, 1)
const RED := Color(1, 0.18, 0.12)
const GAS := Color(0.72, 0.95, 0.32)
## The undercity's own colours, further out: old brass, moss and dirty lamp light.
const OLD_BRASS := Color(0.85, 0.62, 0.22)
const MOSS := Color(0.45, 0.62, 0.22)
const NEON := [MAGENTA, CYAN, AMBER, GREEN, VIOLET, RED]
## The roofs of the street's own buildings: [west edge, east edge, front, roof height].
## The front is the side facing the street; north roofs run back towards -Z.
const ROOFS := [
	[-57.0, -45.5, -3.5, 16.0], [-44.0, -30.0, -5.0, 23.0], [-28.5, -10.0, -6.0, 26.0],
	[9.5, 23.0, -5.0, 23.0], [24.5, 36.0, -3.5, 16.0], [38.0, 57.0, -6.0, 26.0],
	[-59.0, -48.0, 20.0, 16.0], [-45.0, -26.0, 22.0, 26.0], [-18.5, -5.0, 21.0, 23.0],
	[-2.0, 9.0, 20.0, 16.0], [12.0, 25.5, 21.0, 23.0], [29.0, 47.0, 22.0, 26.0],
]
## Bridges over the street: [x, height, width]. The first four stand on the old pillars.
const STREET_BRIDGES := [[-40.0, 11.0, 3.4], [-12.0, 11.0, 3.4], [22.0, 11.0, 3.4], [46.0, 11.0, 3.4],
		[-38.0, 19.0, 2.4], [-16.0, 22.5, 2.0], [18.0, 18.0, 2.4], [42.0, 24.0, 2.0]]
## Bridges above the roofs, from the towers on one side to the towers on the other.
const HIGH_BRIDGES := [[-55.0, 38.0, 3.0], [-29.0, 33.0, 3.5], [4.0, 46.0, 3.0], [26.0, 36.0, 4.0], [56.0, 52.0, 3.0]]
## The long bridges further off, seen down the street: [x, height, width].
const FAR_BRIDGES := [[-175.0, 30.0, 7.0], [-128.0, 46.0, 6.0], [-86.0, 30.0, 5.0],
		[78.0, 34.0, 5.0], [122.0, 22.0, 6.0], [168.0, 52.0, 7.0]]
## The stone viaducts of the older quarters: [x, deck height].
const VIADUCTS := [[-222.0, 56.0], [-112.0, 36.0], [100.0, 44.0], [235.0, 62.0]]
## The words on the upright neon signs.
const SIGN_WORDS := ["NOODLES", "HOTEL", "PAWN", "SYNTH", "REPAIR", "ARCADE", "CHARGE", "PARTS",
		"TEA", "FLUX BAR", "CLINIC", "OPEN", "TATTOO", "DINER"]

var dice := RandomNumberGenerator.new()
var lamps := {}
var windows: Array[StandardMaterial3D] = []
## Gas and lamp lit windows, for the older quarters far from the street.
var old_windows: Array[StandardMaterial3D] = []
var concrete: StandardMaterial3D
var steel: StandardMaterial3D
var rust: StandardMaterial3D
var brass: StandardMaterial3D
var verdigris: StandardMaterial3D
var stone: StandardMaterial3D
var halo: StandardMaterial3D


func _ready() -> void:
	dice.seed = 2077
	windows = [
		window_material([AMBER, AMBER, Color(1, 0.85, 0.55), GREEN], 1),
		window_material([CYAN, Color(0.55, 0.7, 1), Color(0.8, 0.9, 1), AMBER], 2),
		window_material([MAGENTA, VIOLET, AMBER, CYAN], 3),
	]
	old_windows = [
		window_material([AMBER, AMBER, GAS, Color(1, 0.75, 0.4)], 4),
		window_material([GAS, OLD_BRASS, AMBER], 5),
	]
	# Their walls are weathered a mossy brown, not the grey of the newer blocks.
	for look in old_windows:
		look.albedo_color = Color(1.5, 1.25, 0.6)
	concrete = Surfaces.tinted(Surfaces.CONCRETE, Color(0.17, 0.17, 0.19))
	steel = Surfaces.tinted(Surfaces.DARK_METAL, Color(0.16, 0.17, 0.19))
	rust = Surfaces.tinted(Surfaces.RUSTY_METAL, Color(0.3, 0.19, 0.13))
	brass = polished(Color(0.62, 0.44, 0.17))
	verdigris = polished(Color(0.17, 0.42, 0.33))
	stone = Surfaces.tinted(Surfaces.BRICK, Color(0.36, 0.34, 0.18))
	halo = mist(Color(GAS, 0.28))
	meshes["quad"] = QuadMesh.new()
	var dome := SphereMesh.new()
	dome.radius = 1.0
	dome.height = 1.0
	dome.is_hemisphere = true
	dome.radial_segments = 12
	dome.rings = 4
	meshes["dome"] = dome

	add_floor_blocks()
	add_wall_districts()
	add_near_towers()
	add_roof_shacks()
	for spot: Array in STREET_BRIDGES:
		add_bridge(spot[0], spot[1], spot[2], -4.0, 20.0)
	for spot: Array in HIGH_BRIDGES:
		add_bridge(spot[0], spot[1], spot[2], -40.0, 54.0)
	for spot: Array in FAR_BRIDGES:
		add_bridge(spot[0], spot[1], spot[2], -70.0, 84.0)
	var lamp_haze := mist(Color(0.6, 0.55, 0.18, 0.24))
	for spot: Array in VIADUCTS:
		for z: float in [-90.0, 8.0, 110.0]:
			add_to("quad", lamp_haze, Transform3D(Basis.from_scale(Vector3(75, 45, 1)), Vector3(spot[0] + 9.0, spot[1] * 0.6, z)))
		add_viaduct(spot[0], spot[1], -150.0, 170.0)
	add_gateway(-64.5)
	add_gateway(64.5)
	add_street_brass()
	add_cables()
	add_pipes()
	add_industry()
	add_signs()
	add_roof_arches()
	add_steam()
	add_glow_banks()
	draw_batches()
	add_haze()


# ---------- Blocks of flats ----------

## One building in each 26 metre plot of the tunnel floor, taller towards the walls.
func add_floor_blocks() -> void:
	var district := Rect2(-126.0, -78.0, 252.0, 170.0)
	var x := -465.0
	while x < 470.0:
		var z := -215.0
		while z < 240.0:
			if not district.intersects(Rect2(x - 13, z - 13, 26, 26)):
				var toward_wall := minf(absf(z - 10.0) / 240.0, 1.0)
				var height := dice.randf_range(16, 36) + toward_wall * dice.randf_range(10, 45)
				add_building(Vector3(x, 0, z), Vector2(dice.randf_range(14, 22), dice.randf_range(14, 22)), height)
			z += 26.0
		x += 26.0


## A building standing on `foot`: a block, a narrower block on top and something on the roof.
func add_building(foot: Vector3, plan: Vector2, height: float) -> void:
	var far := Vector2(foot.x / 1.6, foot.z).length() > 85.0
	var old := far and dice.randf() < 0.9
	var looks := old_windows if old else windows
	var look: StandardMaterial3D = looks[dice.randi() % looks.size()]
	block(Vector3(plan.x, height, plan.y), foot + Vector3(0, height / 2.0, 0), look)
	block(Vector3(plan.x + 0.8, 0.8, plan.y + 0.8), foot + Vector3(0, height, 0), brass if old else concrete)
	var top := dice.randf_range(4, 14)
	block(Vector3(plan.x * 0.6, top, plan.y * 0.6), foot + Vector3(0, height + top / 2.0, 0), look)
	if dice.randf() < (0.4 if far else 0.15):
		add_dome(foot + Vector3(0, height + top, 0), minf(plan.x, plan.y) * 0.34)
		return
	match dice.randi() % 4:
		0:
			drum(plan.x * 0.18, 5.0, foot + Vector3(plan.x * 0.25, height + 3.0, 0), rust)
		1:
			drum(1.0, 16.0, foot + Vector3(-plan.x * 0.3, height + 8.0, plan.y * 0.2), steel)
		2:
			block(Vector3(0.4, 10.0, 0.4), foot + Vector3(0, height + top + 5.0, 0), steel)
			lamp(foot + Vector3(0, height + top + 10.0, 0), RED, 0.6)


## Ledges up the long walls, each a district of its own with lamps along its edge and
## struts beneath it.
func add_wall_districts() -> void:
	for wall_z: float in [-230.0, 250.0]:
		var inward := 1.0 if wall_z < 0 else -1.0
		for tier in 3:
			var top := 30.0 + tier * 30.0
			var depth := 36.0 - tier * 8.0
			var edge := wall_z + inward * depth
			block(Vector3(960, 2.0, depth), Vector3(0, top - 1.0, wall_z + inward * depth / 2.0), concrete)
			var x := -470.0
			while x < 470.0:
				lamp(Vector3(x, top - 2.4, edge), OLD_BRASS if tier != 1 else GAS, 0.5)
				x += 9.0
			x = -460.0
			while x < 470.0:
				beam(Vector3(x, top - 16.0, wall_z), Vector3(x, top - 2.0, edge - inward * 4.0), 1.2, steel)
				x += 40.0
			x = -470.0
			while x < 460.0:
				var width := dice.randf_range(9, 17)
				var deep := dice.randf_range(8, depth - 5)
				add_building(Vector3(x + width / 2.0, top, wall_z + inward * (deep / 2.0 + 1.0)),
						Vector2(width, deep), dice.randf_range(8, 17))
				x += width + dice.randf_range(1, 6)


## Tall towers right behind the street's buildings, so they rise over its roofs.
func add_near_towers() -> void:
	for north: bool in [true, false]:
		var out := -1.0 if north else 1.0
		var x := -122.0
		while x < 118.0:
			var width := dice.randf_range(11, 18)
			var front := -40.0 if north else 54.0
			# The transmitter tower stands here, so these keep back from it.
			if north and x + width > -38.0 and x < -8.0:
				front = -62.0
			add_tower(x + width / 2.0, front, out, width, dice.randf_range(48, 108))
			x += width + dice.randf_range(2, 7)


## A tower that steps in as it rises, with balconies and pipes on the side facing the street.
## `front` is that side, and `out` is the direction away from the street.
func add_tower(x: float, front: float, out: float, width: float, height: float) -> void:
	var look: StandardMaterial3D = windows[dice.randi() % windows.size()]
	var base := 0.0
	var depth := 16.0
	for i in 3:
		var tall: float = height * [0.5, 0.3, 0.2][i]
		var wide := width * (1.0 - i * 0.2)
		var middle := front + out * (depth / 2.0 + i * 1.5)
		block(Vector3(wide, tall, depth - i * 3.0), Vector3(x, base + tall / 2.0, middle), look)
		block(Vector3(wide + 1.4, 0.9, depth - i * 3.0 + 1.4), Vector3(x, base + tall, middle), concrete)
		base += tall
	var y := dice.randf_range(14, 20)
	while y < height * 0.5:
		var face := front - out * 0.8
		block(Vector3(width * 0.8, 0.25, 1.6), Vector3(x, y, face), steel)
		block(Vector3(width * 0.8, 0.08, 0.08), Vector3(x, y + 1.1, face - out * 0.75), rust)
		for i in 6:
			block(Vector3(0.08, 1.1, 0.08), Vector3(x + width * (i / 6.25 - 0.4), y + 0.55, face - out * 0.75), rust)
		if dice.randf() < 0.5:
			lamp(Vector3(x + dice.randf_range(-0.3, 0.3) * width, y + 1.6, face), NEON[dice.randi() % NEON.size()], 0.3)
		y += dice.randf_range(8, 13)
	for i in 2:
		var pipe_x := x + width * (-0.46 + i * 0.92)
		drum(dice.randf_range(0.35, 0.8), height * 0.55, Vector3(pipe_x, height * 0.275, front - out * 0.5), rust)
	if dice.randf() < 0.5:
		add_dome(Vector3(x, height, front + out * 6.0), width * 0.28)
	else:
		block(Vector3(0.5, 14.0, 0.5), Vector3(x, height + 7.0, front + out * 5.0), steel)
		lamp(Vector3(x, height + 14.0, front + out * 5.0), RED, 0.7)


## A verdigris dome on a brass drum, with lit windows round the drum and a finial.
func add_dome(foot: Vector3, radius: float) -> void:
	drum(radius * 1.05, radius * 0.5, foot + Vector3(0, radius * 0.25, 0), brass)
	for i in 8:
		var angle := i * TAU / 8.0
		var round_wall := Vector3(cos(angle), 0, sin(angle)) * radius * 1.04
		block(Vector3(radius * 0.22, radius * 0.3, radius * 0.22), foot + round_wall + Vector3(0, radius * 0.25, 0), glow(AMBER, 1.6), -angle)
	drum(radius * 1.15, radius * 0.1, foot + Vector3(0, radius * 0.52, 0), brass)
	add_to("dome", verdigris, Transform3D(Basis.from_scale(Vector3(radius, radius * 1.15, radius)), foot + Vector3(0, radius * 0.55, 0)))
	drum(radius * 0.2, radius * 0.35, foot + Vector3(0, radius * 1.75, 0), brass)
	lamp(foot + Vector3(0, radius * 2.0, 0), GAS, radius * 0.14)
	drum(radius * 0.04, radius * 0.8, foot + Vector3(0, radius * 2.4, 0), brass)


## Shacks built on the street's roofs, one on top of another, with stove pipes and tanks.
func add_roof_shacks() -> void:
	var walls := [rust, Surfaces.tinted(Surfaces.CORRUGATED_METAL, Color(0.2, 0.3, 0.3)),
			Surfaces.tinted(Surfaces.CORRUGATED_METAL, Color(0.33, 0.2, 0.2))]
	for roof: Array in ROOFS:
		var back := -1.0 if roof[2] < 0.0 else 1.0
		var x: float = roof[0]
		while x < roof[1] - 4.0:
			var width := dice.randf_range(3.5, 6.0)
			var floor_y: float = roof[3]
			for storey in dice.randi_range(1, 3):
				var tall := dice.randf_range(2.6, 3.6)
				var at := Vector3(x + width / 2.0 + dice.randf_range(-0.6, 0.6), floor_y + tall / 2.0, roof[2] + back * dice.randf_range(3.5, 5.5))
				block(Vector3(width, tall, 4.0), at, walls[dice.randi() % walls.size()])
				block(Vector3(width + 0.6, 0.15, 4.6), at + Vector3(0, tall / 2.0, 0), steel)
				glow_block(Vector3(width * 0.45, 0.9, 0.05), at + Vector3(0, 0, -back * 2.03),
						[AMBER, AMBER, CYAN, MAGENTA][dice.randi() % 4], 0.9)
				floor_y += tall
				width *= 0.85
			drum(0.2, 3.0, Vector3(x + 0.8, floor_y + 1.5, roof[2] + back * 4.5), steel)
			x += width + dice.randf_range(1.5, 4.0)


# ---------- Overhead ----------

## A bridge across the street from `from_z` to `to_z`: a deck with railings, an arch under
## it and lamps beneath and above.
func add_bridge(x: float, y: float, width: float, from_z: float, to_z: float) -> void:
	var length := to_z - from_z
	var middle := (from_z + to_z) / 2.0
	block(Vector3(width, 0.5, length), Vector3(x, y + 0.25, middle), steel)
	for side: float in [-1.0, 1.0]:
		var edge := x + side * width / 2.0
		block(Vector3(0.3, 0.8, length), Vector3(edge, y - 0.1, middle), rust)
		block(Vector3(0.1, 0.1, length), Vector3(edge, y + 1.6, middle), brass)
		# Filigree between the posts, and a brass pipe slung along under the deck.
		var z := from_z
		while z <= to_z:
			block(Vector3(0.1, 1.1, 0.1), Vector3(edge, y + 1.05, z), brass)
			block(Vector3(0.2, 0.2, 0.2), Vector3(edge, y + 1.72, z), brass)
			if z + 1.5 <= to_z:
				beam(Vector3(edge, y + 0.55, z), Vector3(edge, y + 1.55, z + 1.5), 0.05, brass)
				beam(Vector3(edge, y + 1.55, z), Vector3(edge, y + 0.55, z + 1.5), 0.05, brass)
				add_to("box", brass, Transform3D(Basis(Vector3.RIGHT, PI / 4.0) * Basis.from_scale(Vector3.ONE * 0.22), Vector3(edge, y + 1.05, z + 0.75)))
			z += 1.5
		add_to("drum", brass if side < 0 else verdigris, Transform3D(Basis(Vector3.RIGHT, PI / 2.0)
				* Basis.from_scale(Vector3(0.22, length, 0.22)), Vector3(edge + side * 0.25, y - 0.55, middle)))
		z = from_z + 2.0
		while z < to_z:
			block(Vector3(0.55, 0.55, 0.2), Vector3(edge + side * 0.25, y - 0.55, z), brass)
			z += 6.0
		# The arch, and the hangers from it up to the deck.
		var rise := minf(length * 0.14, 6.0)
		var last := Vector3(edge, y - rise, from_z)
		for i in range(1, 17):
			var t := i / 16.0
			var next := Vector3(edge, y - rise + sin(t * PI) * (rise - 0.5), from_z + t * length)
			beam(last, next, 0.35, brass)
			if i % 2 == 0 and i < 16:
				beam(next, Vector3(edge, y, next.z), 0.12, rust)
			last = next
	# Every other bridge or so has a neon line along its sides.
	if dice.randf() < 0.45:
		var color: Color = NEON[dice.randi() % NEON.size()]
		for side: float in [-1.0, 1.0]:
			glow_block(Vector3(0.06, 0.06, length), Vector3(x + side * (width / 2.0 + 0.18), y - 0.45, middle), color, 1.2)
	for end: float in [from_z, to_z]:
		add_gas_lamp(Vector3(x + width / 2.0, y + 3.0, end + signf(middle - end) * 5.0), 0.45)
	var z := from_z + 3.0
	while z < to_z - 2.0:
		block(Vector3(0.1, 2.2, 0.1), Vector3(x - width / 2.0, y + 1.6, z), steel)
		lamp(Vector3(x - width / 2.0, y + 2.8, z), AMBER, 0.18)
		lamp(Vector3(x, y - 0.2, z + 1.5), Color(1, 0.8, 0.55), 0.14)
		z += 6.0


# ---------- The older quarters ----------

## A stone viaduct across the tunnel: tall piers, round arches between them, a parapet with
## a brass rail and a gas lamp over every pier.
func add_viaduct(x: float, deck: float, from_z: float, to_z: float) -> void:
	var span := 32.0
	var z := from_z
	while z <= to_z:
		block(Vector3(7.0, deck, 5.0), Vector3(x, deck / 2.0, z), stone)
		for y: float in [deck * 0.35, deck * 0.65]:
			block(Vector3(8.2, 1.0, 6.2), Vector3(x, y, z), brass)
		add_dome(Vector3(x, deck + 1.0, z), 2.2)
		for side: float in [-4.0, 4.0]:
			add_gas_lamp(Vector3(x + side, deck - 3.0, z), 1.0)
		if z + span <= to_z:
			var spring := deck - span / 2.0 - 1.0
			var last := Vector3(x, spring, z + 2.0)
			for i in range(1, 13):
				var angle := i * PI / 12.0
				var next := Vector3(x, spring + sin(angle) * (span / 2.0 - 2.0), z + span / 2.0 - cos(angle) * (span / 2.0 - 2.0))
				beam(last, next, 2.2, stone)
				for side: float in [-3.2, 3.2]:
					beam(last + Vector3(side, 0, 0), next + Vector3(side, 0, 0), 0.5, brass)
				if i % 2 == 0 and i < 12:
					beam(next, Vector3(x, deck, next.z), 0.6, stone)
				last = next
		z += span
	var length := to_z - from_z
	var middle := (from_z + to_z) / 2.0
	block(Vector3(8.0, 1.6, length), Vector3(x, deck, middle), stone)
	for side: float in [-4.0, 4.0]:
		block(Vector3(0.4, 0.3, length), Vector3(x + side, deck + 2.6, middle), brass)
		z = from_z
		while z <= to_z:
			block(Vector3(0.35, 1.8, 0.35), Vector3(x + side, deck + 1.6, z), brass)
			z += 4.0


## An old iron arch over the road past each end of the street, on stone piers, with a great
## gas lantern hanging from it.
func add_gateway(x: float) -> void:
	for z: float in [-2.6, 18.6]:
		block(Vector3(2.4, 11.0, 2.4), Vector3(x, 5.5, z), stone)
		for y: float in [0.6, 8.0, 11.0]:
			block(Vector3(2.9, 0.6, 2.9), Vector3(x, y, z), brass)
		add_dome(Vector3(x, 11.3, z), 1.3)
	for rise: float in [5.0, 7.5]:
		var last := Vector3(x, 8.0, -2.6)
		for i in range(1, 25):
			var t := i / 24.0
			var next := Vector3(x, 8.0 + sin(t * PI) * rise, -2.6 + t * 21.2)
			beam(last, next, 0.35, brass)
			if rise > 6.0 and i % 2 == 0 and i < 24:
				beam(next, Vector3(x, 8.0 + sin(t * PI) * 5.0, next.z), 0.15, verdigris)
				add_to("ball", brass, Transform3D(Basis.from_scale(Vector3.ONE * 0.35), next))
			last = next
	block(Vector3(0.1, 3.0, 0.1), Vector3(x, 11.6, 8), steel)
	add_gas_lamp(Vector3(x, 9.6, 8), 1.4)


## Brass and copper pipes climbing the fronts of the street's buildings where they meet,
## with a gas lamp on a bracket beside some of them.
func add_street_brass() -> void:
	# [x, on the north side, height].
	var runs := [[-56.8, true, 16.0], [-44.8, true, 22.0], [-29.2, true, 24.0], [-8.9, true, 24.0],
			[8.9, true, 22.0], [22.6, true, 16.0], [35.8, true, 24.0], [57.2, true, 24.0],
			[-59.5, false, 16.0], [-45.6, false, 24.0], [-19.2, false, 22.0], [-4.6, false, 22.0],
			[9.4, false, 16.0], [26.2, false, 22.0], [48.0, false, 24.0]]
	for i in runs.size():
		var out := 1.0 if runs[i][1] else -1.0
		var z := -3.75 if runs[i][1] else 19.75
		var tall: float = runs[i][2]
		var x: float = runs[i][0]
		for pipe: Array in [[0.0, 0.16, brass], [0.42, 0.09, verdigris]]:
			drum(pipe[1], tall, Vector3(x + pipe[0], tall / 2.0, z), pipe[2])
		var y := 2.0
		while y < tall:
			block(Vector3(0.75, 0.14, 0.4), Vector3(x + 0.2, y, z), brass)
			y += 3.5
		if i % 2 == 0:
			var at := Vector3(x, 4.6, z + out * 0.9)
			beam(Vector3(x, 5.3, z), at + Vector3(0, 0.7, 0), 0.08, brass)
			add_gas_lamp(at, 0.32)


## A green gas lantern in a brass cage, with its glow in the damp air. `at` is the flame.
func add_gas_lamp(at: Vector3, size: float) -> void:
	lamp(at, GAS, size * 0.55)
	for side: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		block(Vector3(0.1, 1.5, 0.1) * size, at + Vector3(side.x, 0, side.y) * size * 0.5, brass)
	add_to("dome", brass, Transform3D(Basis.from_scale(Vector3(0.85, 0.6, 0.85) * size), at + Vector3(0, size * 0.7, 0)))
	drum(size * 0.45, size * 0.2, at - Vector3(0, size * 0.8, 0), brass)
	add_to("quad", halo, Transform3D(Basis.from_scale(Vector3.ONE * size * 6.0), at))


## Sagging cables strung across the street, some carrying paper lanterns.
func add_cables() -> void:
	var cable := Surfaces.tinted(Surfaces.DARK_METAL, Color(0.06, 0.06, 0.07))
	var x := -60.0
	while x < 62.0:
		var from := Vector3(x, dice.randf_range(10, 26), -4.0)
		var to := Vector3(x + dice.randf_range(-7, 7), dice.randf_range(10, 26), 20.0)
		var sag := dice.randf_range(0.8, 3.0)
		var color: Color = [RED, AMBER, GREEN, MAGENTA][dice.randi() % 4]
		var with_lanterns := dice.randf() < 0.45
		var last := from
		for i in range(1, 13):
			var t := i / 12.0
			var next := from.lerp(to, t) - Vector3(0, sin(t * PI) * sag, 0)
			beam(last, next, 0.05, cable)
			if with_lanterns and i % 2 == 0 and i < 12:
				block(Vector3(0.03, 0.4, 0.03), next - Vector3(0, 0.2, 0), cable)
				add_to("ball", glow(color, 1.8), Transform3D(Basis.from_scale(Vector3(0.28, 0.34, 0.28)), next - Vector3(0, 0.7, 0)))
			last = next
		x += dice.randf_range(3.5, 7.0)


## Big pipes with collars running the length of the district, and smaller ones across it.
func add_pipes() -> void:
	var along := Basis(Vector3.BACK, PI / 2.0)
	for run: Array in [[-33.0, 31.0, 1.6, rust], [-36.0, 35.0, 0.9, brass], [47.0, 33.0, 2.0, brass], [50.0, 41.0, 1.1, rust]]:
		add_to("drum", run[3], Transform3D(along * Basis.from_scale(Vector3(run[2], 320, run[2])), Vector3(0, run[1], run[0])))
		var x := -150.0
		while x < 150.0:
			add_to("drum", steel, Transform3D(along * Basis.from_scale(Vector3(run[2] * 1.25, 0.7, run[2] * 1.25)), Vector3(x, run[1], run[0])))
			block(Vector3(0.4, run[1], 0.4), Vector3(x + 6.0, run[1] / 2.0, run[0]), steel)
			x += 14.0
	for pipe: Array in [[-58.0, 29.0, 0.8], [-3.0, 29.5, 1.2], [15.0, 31.0, 0.5], [51.0, 30.0, 1.0]]:
		beam(Vector3(pipe[0], pipe[1], -34), Vector3(pipe[0], pipe[1], 48), pipe[2] * 2.0, rust)


## Gas holders and smoking chimneys beyond the ends of the street, and great wheels on the
## towers.
func add_industry() -> void:
	for spot: Array in [[-150.0, -34.0, 15.0, 34.0], [-205.0, 46.0, 18.0, 46.0], [140.0, 52.0, 14.0, 40.0], [215.0, -30.0, 20.0, 55.0]]:
		var at := Vector3(spot[0], 0, spot[1])
		drum(spot[2], spot[3], at + Vector3(0, spot[3] / 2.0, 0), rust)
		var y := 8.0
		while y <= spot[3]:
			drum(spot[2] + 0.6, 0.8, at + Vector3(0, y, 0), brass)
			y += 9.0
		for i in 12:
			var angle := i * TAU / 12.0
			var out := Vector3(cos(angle), 0, sin(angle)) * (spot[2] as float + 1.5)
			block(Vector3(0.6, spot[3] + 8.0, 0.6), at + out + Vector3(0, spot[3] / 2.0 + 4.0, 0), steel)
			lamp(at + out + Vector3(0, spot[3] + 8.0, 0), AMBER, 0.5)
	for spot: Vector3 in [Vector3(-105, 0, 4), Vector3(-138, 0, 24), Vector3(132, 0, -4), Vector3(190, 0, 20)]:
		drum(3.0, 78.0, spot + Vector3(0, 39, 0), concrete)
		for y in [52.0, 66.0, 78.0]:
			drum(3.5, 1.4, spot + Vector3(0, y, 0), rust)
		lamp(spot + Vector3(0, 80, 0), RED, 1.0)
	for spot: Array in [[Vector3(-100, 30, -38), 9.0], [Vector3(96, 44, 52), 12.0], [Vector3(20, 58, -38), 7.0]]:
		var middle: Vector3 = spot[0]
		var radius: float = spot[1]
		var last := middle + Vector3(radius, 0, 0)
		for i in range(1, 25):
			var angle := i * TAU / 24.0
			var next := middle + Vector3(cos(angle), sin(angle), 0) * radius
			beam(last, next, 1.1, brass)
			block(Vector3(1.2, 1.2, 0.8), middle + Vector3(cos(angle), sin(angle), 0) * (radius + 0.8), brass)
			if i % 4 == 0:
				beam(middle, next, 0.6, rust)
			last = next
		drum(1.4, 1.4, middle, steel)


# ---------- Neon ----------

## Big upright signs on the towers and past the ends of the street, and wide hoardings.
## The signs on the street's own buildings are in hub/kettle_streetfront.gd.
func add_signs() -> void:
	for spot: Array in [[-68.0, 14.0, -3.0, "TEA", AMBER], [70.0, 15.0, 19.0, "PARTS", CYAN]]:
		add_blade_sign(Vector3(spot[0], spot[1], spot[2]), spot[3], spot[4], 1.0)
	for i in 12:
		var north := i % 2 == 0
		var at := Vector3(-105.0 + i * 19.0 + dice.randf_range(-4, 4), dice.randf_range(36, 62), -38.0 if north else 52.0)
		add_blade_sign(at, SIGN_WORDS[(i * 5 + 3) % SIGN_WORDS.size()], NEON[(i + 2) % NEON.size()], 3.0)
	# Wide hoardings high on the towers, facing the street.
	for board: Array in [["HELIX\nA BETTER YOU", Vector3(-58, 44, -38.6), 0.0, CYAN],
			["OVERCLOCK\nSATURDAYS", Vector3(44, 52, -38.6), 0.0, MAGENTA],
			["GUILD ALE", Vector3(-20, 41, 52.6), 180.0, AMBER],
			["KETTLE FM 88", Vector3(66, 40, 52.6), 180.0, GREEN]]:
		var at: Vector3 = board[1]
		var front := Basis(Vector3.UP, deg_to_rad(board[2]))
		glow_block(Vector3(15, 6, 0.3), at, (board[3] as Color).darkened(0.82), 1.0)
		for y: float in [-3.1, 3.1]:
			glow_block(Vector3(15.4, 0.2, 0.4), at + Vector3(0, y, 0), board[3], 2.5)
		add_words(board[0], at + front.z * 0.25, board[2], board[3], 0.022)


## A sign standing out from a wall, its word written downwards on both faces.
func add_blade_sign(at: Vector3, word: String, color: Color, grow: float) -> void:
	var letters := "\n".join(word.split(""))
	var tall := word.length() * 0.62 * grow + 0.5
	block(Vector3(0.18, tall, 1.0 * grow), at, steel)
	for y: float in [-0.5, 0.5]:
		glow_block(Vector3(0.24, 0.1 * grow, 1.1 * grow), at + Vector3(0, y * tall, 0), color, 2.5)
	for z: float in [-0.53, 0.53]:
		glow_block(Vector3(0.24, tall, 0.06 * grow), at + Vector3(0, 0, z * grow), color, 2.5)
	for turn: float in [90.0, -90.0]:
		add_words(letters, at + Vector3(0.11 * signf(turn), 0, 0), turn, color, 0.008 * grow)


func add_words(words: String, at: Vector3, turn: float, color: Color, letter_size: float) -> void:
	var label := Label3D.new()
	label.text = words
	label.font_size = 64
	label.pixel_size = letter_size
	label.line_spacing = -8.0
	label.outline_size = 10
	label.outline_modulate = color.darkened(0.6)
	label.modulate = color.lightened(0.45)
	label.double_sided = false
	label.position = at
	label.rotation.y = deg_to_rad(turn)
	add_child(label)


# ---------- The tunnel, steam and haze ----------

## Great arches from one wall of the tunnel to the other under its roof, lit all the way
## over, so its size shows.
func add_roof_arches() -> void:
	var rock := Surfaces.tinted(Surfaces.TUNNEL_ROCK, Color(0.22, 0.2, 0.13))
	# These lamps stay bright through the haze, so the curve of the roof can be followed.
	var far_lamp := glow(Color(1, 0.6, 0.22), 2.0).duplicate() as StandardMaterial3D
	far_lamp.disable_fog = true
	var x := -420.0
	while x <= 420.0:
		var last := Vector3.ZERO
		for i in 33:
			var angle := i * PI / 32.0
			var next := Vector3(x, 20.0 + pow(sin(angle), 0.6) * 100.0, 10.0 - cos(angle) * 238.0)
			if i > 0:
				beam(last, next, 7.0, rock)
				for side: float in [-3.8, 3.8]:
					add_to("ball", far_lamp, Transform3D(Basis.from_scale(Vector3.ONE * 1.3), (last + next) / 2.0 + Vector3(side, 0, 0)))
			last = next
		x += 105.0


## Steam from the drains and manholes in the street and from the pipes overhead.
func add_steam() -> void:
	var look := StandardMaterial3D.new()
	look.albedo_texture = soft_dot()
	look.albedo_color = Color(0.6, 0.68, 0.76, 0.28)
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	look.billboard_keep_scale = true
	look.vertex_color_use_as_albedo = true
	var quad := QuadMesh.new()
	quad.material = look
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.3))
	grow.add_point(Vector2(1, 1.0))
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.9))
	fade.set_color(1, Color(1, 1, 1, 0.0))
	# [where, how big].
	for vent: Array in [[Vector3(-46, 0.1, 3.5), 1.6], [Vector3(-14, 0.1, 12.5), 1.6], [Vector3(27, 0.1, 3.5), 1.6],
			[Vector3(51, 0.1, 12.5), 1.6], [Vector3(-33, 27, -5), 4.0], [Vector3(20, 27, 21), 4.0],
			[Vector3(-58, 31, 8), 5.0], [Vector3(64, 30, -20), 6.0], [Vector3(-105, 80, 4), 14.0], [Vector3(132, 80, -4), 14.0]]:
		var steam := CPUParticles3D.new()
		steam.position = vent[0]
		steam.mesh = quad
		steam.amount = 14
		steam.lifetime = 4.0
		steam.preprocess = 4.0
		steam.direction = Vector3.UP
		steam.spread = 14.0
		steam.gravity = Vector3(0.1, 0.1, 0)
		steam.initial_velocity_min = vent[1] * 0.3
		steam.initial_velocity_max = vent[1] * 0.5
		steam.scale_amount_min = vent[1] * 0.8
		steam.scale_amount_max = vent[1] * 1.3
		steam.scale_amount_curve = grow
		steam.color_ramp = fade
		add_child(steam)


## Banks of lit mist hanging between the far districts, warm over the markets and green or
## violet elsewhere.
func add_glow_banks() -> void:
	var colors := [OLD_BRASS, MOSS, Color(0.3, 0.55, 0.3), Color(0.65, 0.6, 0.2)]
	var looks: Array[StandardMaterial3D] = []
	for color: Color in colors:
		looks.append(mist(Color(color, 0.3)))
	# [where, how wide, how tall].
	var banks := [[-112, 36, 8, 70, 45], [-190, 20, 40, 100, 50], [-300, 30, -40, 160, 80], [108, 42, 8, 70, 45],
			[175, 24, -30, 110, 55], [290, 36, 40, 170, 90], [-40, 30, -90, 90, 45], [60, 45, -130, 120, 60],
			[20, 28, 100, 100, 45], [-90, 50, 140, 130, 60], [-20, 70, -190, 160, 60], [130, 60, 180, 150, 60]]
	for i in banks.size():
		var bank: Array = banks[i]
		add_to("quad", looks[i % looks.size()], Transform3D(Basis.from_scale(Vector3(bank[3], bank[4], 1)), Vector3(bank[0], bank[1], bank[2])))


## The damp air of the tunnel: further things fade into a murky green brown.
func add_haze() -> void:
	var world: WorldEnvironment = get_parent().get_parent().get_node("WorldEnvironment")
	world.environment = world.environment.duplicate()
	world.environment.fog_light_color = Color(0.25, 0.23, 0.1)
	world.environment.fog_density = 0.0058
	world.environment.fog_sky_affect = 1.0
	world.environment.ambient_light_color = Color(0.46, 0.43, 0.34)
	world.environment.ambient_light_energy = 1.3


# ---------- Building blocks ----------

## A round white patch that fades out to nothing at its edge.
func soft_dot() -> GradientTexture2D:
	var dot := GradientTexture2D.new()
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.gradient = Gradient.new()
	dot.gradient.set_color(0, Color.WHITE)
	dot.gradient.set_color(1, Color(1, 1, 1, 0.0))
	return dot


## A soft round patch of light that always faces the camera.
func mist(color: Color) -> StandardMaterial3D:
	var look := StandardMaterial3D.new()
	look.albedo_texture = soft_dot()
	look.albedo_color = color
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	look.billboard_keep_scale = true
	look.disable_fog = true
	return look


## Metal that catches the light, with a faint glow of its own so it reads in the dark.
func polished(color: Color) -> StandardMaterial3D:
	var metal := Surfaces.tinted(Surfaces.PAINT, color).duplicate() as StandardMaterial3D
	metal.metallic = 0.6
	metal.roughness = 0.35
	metal.emission_enabled = true
	metal.emission = color
	metal.emission_energy_multiplier = 0.12
	return metal


## Dark concrete with rows of windows, a few of them lit in the given colours. The windows
## are laid out in the world's own metres, so a stretched box still has windows of one size.
static func window_material(colors: Array, seed_number: int) -> StandardMaterial3D:
	var picker := RandomNumberGenerator.new()
	picker.seed = seed_number
	var wall := Image.create(128, 128, false, Image.FORMAT_RGB8)
	var light := Image.create(128, 128, false, Image.FORMAT_RGB8)
	wall.fill(Color(0.14, 0.13, 0.14))
	light.fill(Color.BLACK)
	# Floor slabs between the storeys, and stains running down.
	for row in 8:
		wall.fill_rect(Rect2i(0, row * 16, 128, 2), Color(0.2, 0.19, 0.18))
	for i in 30:
		wall.fill_rect(Rect2i(picker.randi_range(0, 126), picker.randi_range(0, 90), 2, picker.randi_range(10, 36)), Color(0.08, 0.07, 0.07))
	for column in 8:
		for row in 8:
			var window := Rect2i(column * 16 + 5, row * 16 + 5, 7, 8)
			wall.fill_rect(window.grow(1), Color(0.19, 0.17, 0.16))
			wall.fill_rect(window, Color(0.03, 0.035, 0.05))
			if picker.randf() < 0.24:
				var color: Color = colors[picker.randi() % colors.size()]
				light.fill_rect(window, color * picker.randf_range(0.35, 1.0))
				light.fill_rect(Rect2i(window.position.x + 3, window.position.y, 1, 8), Color.BLACK)
	wall.generate_mipmaps()
	light.generate_mipmaps()
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(wall)
	material.emission_enabled = true
	material.emission_texture = ImageTexture.create_from_image(light)
	material.emission_energy_multiplier = 1.5
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	# One copy of the picture is 24 metres: eight windows of three metres each way.
	material.uv1_scale = Vector3.ONE / 24.0
	material.roughness = 0.85
	return material


func glow(color: Color, energy: float) -> StandardMaterial3D:
	var key := "%s %s" % [color, energy]
	if not lamps.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = energy
		lamps[key] = material
	return lamps[key]


func glow_block(size: Vector3, at: Vector3, color: Color, energy: float) -> void:
	block(size, at, glow(color, energy))


func lamp(at: Vector3, color: Color, radius: float) -> void:
	add_to("ball", glow(color, 3.0), Transform3D(Basis.from_scale(Vector3.ONE * radius), at))
