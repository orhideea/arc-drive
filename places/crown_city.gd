extends "res://props/batched.gd"
## The Crown outdoors: a city of white and glass towers in daylight, far bigger than the
## Kettle, with sky bridges between the towers, great spires in the distance and a clean
## plaza of pools and trees all round the place itself.

const Surfaces := preload("res://materials/surfaces.gd")

## Half the size of the place in the middle, which is left clear.
var half: Vector3
## Whether the place is high up, so the city is far below it.
var is_high: bool
var ground: float
var dice := RandomNumberGenerator.new()
var glasses: Array[StandardMaterial3D] = []
var white: StandardMaterial3D
var water: StandardMaterial3D
var leaves: StandardMaterial3D


func _init(place_half: Vector3, high: bool) -> void:
	super()
	half = place_half
	is_high = high
	ground = -320.0 if high else -0.3
	dice.seed = 451
	meshes["taper"] = cylinder_mesh(0.55, 8)
	meshes["spike"] = cylinder_mesh(0.0, 6)
	glasses = [
		glass(Color(0.36, 0.54, 0.76)),
		glass(Color(0.72, 0.83, 0.93)),
		glass(Color(0.52, 0.72, 0.8)),
	]
	white = plain(Color(0.93, 0.94, 0.96), 0.1, 0.35)
	water = plain(Color(0.08, 0.3, 0.45), 0.8, 0.03)
	leaves = plain(Color(0.2, 0.42, 0.18), 0.0, 0.9)


func _ready() -> void:
	add_plaza()
	add_near_ring()
	add_districts()
	add_great_spire(Vector3(-120, 0, -640), 1.0)
	add_great_spire(Vector3(260, 0, 780), 0.8)
	add_great_spire(Vector3(820, 0, -110), 0.6)
	draw_batches()


# ---------- The ground ----------

## White paving to the horizon with avenues, and near the place pools, trees and lamps.
func add_plaza() -> void:
	block(Vector3(3000, 0.2, 3000), Vector3(0, ground - 0.1, 0), plain(Color(0.68, 0.71, 0.75), 0.1, 0.4))
	var avenue := plain(Color(0.38, 0.42, 0.48), 0.3, 0.2)
	for i in range(-6, 7):
		block(Vector3(14, 0.02, 2400), Vector3(i * 130.0 + 65.0, ground + 0.02, 0), avenue)
		block(Vector3(2400, 0.02, 14), Vector3(0, ground + 0.03, i * 130.0 + 65.0), avenue)
	if is_high:
		# The low white city far below.
		for i in 900:
			var at := Vector3(dice.randf_range(-700, 700), ground, dice.randf_range(-700, 700))
			var tall := dice.randf_range(8, 45)
			block(Vector3(dice.randf_range(12, 34), tall, dice.randf_range(12, 34)), at + Vector3(0, tall / 2.0, 0),
					white if i % 3 else glasses[i % 2])
		return
	# Pools and rows of trees in white planters round the edges of the place.
	for side: float in [-1.0, 1.0]:
		block(Vector3(7, 0.06, half.z * 2.0), Vector3(side * (half.x + 8.0), 0.0, 0), water)
		block(Vector3(half.x * 2.0, 0.06, 7), Vector3(0, 0.0, side * (half.z + 12.0)), water)
		var z := -half.z - 4.0
		while z <= half.z + 4.0:
			add_tree(Vector3(side * (half.x + 2.5), 0, z))
			add_tree(Vector3(side * (half.x + 14.0), 0, z + 3.0))
			z += 7.0
		var x := -half.x - 2.0
		while x <= half.x + 2.0:
			add_tree(Vector3(x, 0, side * (half.z + 5.0)))
			x += 7.0


func add_tree(at: Vector3) -> void:
	drum(1.1, 0.6, at + Vector3(0, 0.3, 0), white)
	drum(0.12, 2.2, at + Vector3(0, 1.6, 0), white)
	var size := dice.randf_range(1.0, 1.4)
	add_to("ball", leaves, Transform3D(Basis.from_scale(Vector3(size, size * 1.2, size)), at + Vector3(0, 3.2, 0)))


# ---------- Towers ----------

## The closest towers, standing evenly round the place, joined by sky bridges.
func add_near_ring() -> void:
	var tops: Array[Vector3] = []
	var count := 16
	for i in count:
		var angle := i * TAU / count + dice.randf_range(-0.08, 0.08)
		var distance := maxf(half.x, half.z) + dice.randf_range(42.0, 75.0)
		var at := Vector3(cos(angle) * distance, ground, sin(angle) * distance)
		var height := dice.randf_range(45, 150) - (ground if is_high else 0.0) * 0.9
		# The view along the place stays low, open to the great spires far off.
		if not is_high and in_view(angle):
			height = dice.randf_range(16, 30)
		add_tower(at, height, dice.randf_range(9, 15), i % 4)
		tops.append(at + Vector3(0, height, 0))
	for i in count:
		var from := tops[i]
		var to := tops[(i + 1) % count]
		var level := minf(from.y, to.y) * dice.randf_range(0.45, 0.8) if not is_high else dice.randf_range(-35, 25)
		if i % 3 != 2:
			add_sky_bridge(Vector3(from.x, level, from.z), Vector3(to.x, level, to.z))


## Towers out to the horizon, thinner on the ground the further they are.
func add_districts() -> void:
	for i in 260:
		var angle := dice.randf() * TAU
		var far := dice.randf()
		var distance := 140.0 + far * far * 950.0 + far * 100.0
		var at := Vector3(cos(angle) * distance, ground, sin(angle) * distance)
		var height := dice.randf_range(40, 230)
		if is_high:
			height = dice.randf_range(120, 450)
		elif in_view(angle) and distance < 600.0:
			height = dice.randf_range(20, 70)
		add_tower(at, height, dice.randf_range(11, 26), dice.randi() % 4)


## Whether this way round from the middle looks along the place, down -Z or +Z.
func in_view(angle: float) -> bool:
	return absf(cos(angle)) < 0.3


## One tower in one of four shapes: stepped, round, tapering or a twisting stack.
func add_tower(foot: Vector3, height: float, radius: float, shape: int) -> void:
	var look: StandardMaterial3D = glasses[dice.randi() % glasses.size()]
	match shape:
		0:
			# Stepped: three blocks, each narrower, with white ledges and corner fins.
			var base := 0.0
			for i in 3:
				var tall := height * [0.55, 0.3, 0.15][i] as float
				var wide := radius * (1.6 - i * 0.4)
				block(Vector3(wide, tall, wide), foot + Vector3(0, base + tall / 2.0, 0), look)
				block(Vector3(wide + 2.0, 1.4, wide + 2.0), foot + Vector3(0, base + tall, 0), white)
				for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
					block(Vector3(0.9, tall + 4.0, 0.9), foot + Vector3(corner.x * wide / 2.0, base + tall / 2.0 + 2.0, corner.y * wide / 2.0), white)
				base += tall
			spike(foot + Vector3(0, height, 0), radius * 0.2, height * 0.25)
		1:
			# Round, with a white ring every few floors and a crown of points.
			drum(radius * 0.75, height, foot + Vector3(0, height / 2.0, 0), look)
			var y := 14.0
			while y < height:
				drum(radius * 0.75 + 0.8, 0.9, foot + Vector3(0, y, 0), white)
				y += 14.0
			drum(radius * 1.1, 2.0, foot + Vector3(0, height, 0), white)
			drum(radius * 0.45, 9.0, foot + Vector3(0, height + 5.0, 0), look)
			spike(foot + Vector3(0, height + 9.0, 0), radius * 0.25, height * 0.18)
		2:
			# Tapering, with white ribs running up to a point.
			add_to("taper", look, Transform3D(Basis.from_scale(Vector3(radius, height, radius)), foot + Vector3(0, height / 2.0, 0)))
			for i in 4:
				var angle := i * TAU / 4.0 + PI / 8.0
				var out := Vector3(cos(angle), 0, sin(angle))
				beam(foot + out * radius * 1.04, foot + out * radius * 0.57 + Vector3(0, height * 1.08, 0), 1.2, white)
			spike(foot + Vector3(0, height, 0), radius * 0.55, height * 0.2)
		3:
			# Twisting: a stack of floors, each turned a little further.
			var floors := 14
			var tall := height / floors
			for i in floors:
				var wide := radius * (1.35 - i * 0.03)
				block(Vector3(wide, tall - 0.6, wide), foot + Vector3(0, tall * (i + 0.5), 0), look, i * 0.11)
				block(Vector3(wide + 0.8, 0.6, wide + 0.8), foot + Vector3(0, tall * (i + 1), 0), white, i * 0.11)
			spike(foot + Vector3(0, height, 0), radius * 0.15, height * 0.2)


func spike(foot: Vector3, radius: float, height: float) -> void:
	add_to("spike", white, Transform3D(Basis.from_scale(Vector3(radius, height, radius)), foot + Vector3(0, height / 2.0, 0)))


## A white walkway between two towers, with glass sides and an arch beneath.
func add_sky_bridge(from: Vector3, to: Vector3) -> void:
	beam(from, to, 2.2, white)
	beam(from + Vector3(0, 2.6, 0), to + Vector3(0, 2.6, 0), 0.4, white)
	var sag := from.distance_to(to) * 0.14
	var last := from - Vector3(0, sag, 0)
	for i in range(1, 17):
		var t := i / 16.0
		var next := from.lerp(to, t) - Vector3(0, sag * (1.0 - sin(t * PI)), 0)
		beam(last, next, 0.9, white)
		var deck := from.lerp(to, t)
		beam(deck, deck + Vector3(0, 2.6, 0), 0.25, white)
		# In the middle the arch meets the deck, so there is nothing to hang.
		if i % 2 == 0 and i != 8:
			beam(next, deck, 0.3, white)
		last = next


## A far spire taller than everything round it, carrying wide ringed decks of its own.
func add_great_spire(at: Vector3, grow: float) -> void:
	var foot := Vector3(at.x, ground, at.z)
	var height := 620.0 * grow - ground
	add_to("taper", glasses[1], Transform3D(Basis.from_scale(Vector3(60 * grow, height, 60 * grow)), foot + Vector3(0, height / 2.0, 0)))
	spike(foot + Vector3(0, height, 0), 33.0 * grow, 260.0 * grow)
	for deck: Array in [[0.55, 150.0], [0.72, 105.0], [0.87, 70.0]]:
		var middle := foot + Vector3(0, height * deck[0], 0)
		var wide: float = deck[1] * grow
		drum(wide, 6.0 * grow, middle, white)
		drum(wide * 0.9, 8.0 * grow, middle - Vector3(0, 6.0 * grow, 0), glasses[0])
		for i in 18:
			var angle := i * TAU / 18.0
			var edge := middle + Vector3(cos(angle), 0, sin(angle)) * wide * 0.86
			var tall := dice.randf_range(25, 80) * grow
			add_tower(edge, tall, dice.randf_range(4, 8) * grow, i % 3)
			beam(edge, middle - Vector3(0, 60 * grow, 0), 2.0 * grow, white)
	for i in 4:
		var angle := i * TAU / 4.0 + 0.4
		var out := Vector3(cos(angle), 0, sin(angle)) * 110.0 * grow
		spike(foot + out, 22.0 * grow, height * 0.75)


# ---------- Materials ----------

func plain(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material


## Mirror glass in panes of slightly different shades, with thin white frames.
func glass(tint: Color) -> StandardMaterial3D:
	var image := Image.create(128, 128, false, Image.FORMAT_RGB8)
	for column in 8:
		for row in 8:
			var shade := tint.lightened(dice.randf_range(0.0, 0.25))
			image.fill_rect(Rect2i(column * 16, row * 16, 16, 16), shade)
	for i in 8:
		image.fill_rect(Rect2i(0, i * 16, 128, 2), Color(0.95, 0.97, 1))
		image.fill_rect(Rect2i(i * 16, 0, 1, 128), Color(0.75, 0.83, 0.9))
	image.generate_mipmaps()
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.metallic = 0.75
	material.roughness = 0.05
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	# One copy of the picture is 32 metres: eight floors of four metres.
	material.uv1_scale = Vector3.ONE / 32.0
	return material
