extends RefCounted
const Surfaces := preload("res://materials/surfaces.gd")
const CrownCity := preload("res://places/crown_city.gd")
const Dock := preload("res://places/dock.gd")
## Set dressing for a place, so its rooms and yards are more than bare boxes.
##
## Every room gets skirting, a cornice, a vent and a cable conduit. On top of that, the
## place's "dressing" list in places.json names the kits that fit it:
##   "home"        shelves of books, pictures, a rug and a hanging lamp
##   "industrial"  pipes and beams overhead, corrugated wall panels, work lamps, drums and crates
##   "clinical"    tiled walls, a bumper rail, bright ceiling panels and hand gel by the doors
##   "office"      wood panelling, filing cabinets, plants and notice boards
##   "market"      strings of lights, hanging cloths, lanterns, crates and sacks
##   "ruins"       rubble, fallen beams, charred ceiling beams and scorch marks
##   "tower"       steel mullions, planters and ceiling panels
##   "sim"         the Globe: glowing seams on every edge and a patch of unfinished wireframe
##   "street"      outdoors: kerbs, puddles, street lamps and lit buildings past the edges
##   "dock"        outdoors: a timber pier over the harbour, with lamps and cranes (places/dock.gd)
##   "cemetery"    outdoors: a stone wall with iron railings, trees and the city beyond
##   "sky"         outdoors, high up: railings, and towers rising out of the drop all round
##   "helix"       the entrance of Helix Tower at the far end of its boulevard
##   "crown"       up in the Crown: daylight through tall windows indoors; outdoors, the
##                 white and glass city of places/crown_city.gd in every direction
## Outdoor places with no list get "street".
##
## Things that stand on the floor keep clear of the place's props, people and spots, and
## anything repeated many times is drawn as one mesh.

const STREET_LIGHT := preload("res://props/street_light.tscn")
const PROPS := preload("res://cutscene/cutscene_props.gd")
const NEON := [Color(1, 0.1, 0.55), Color(0, 0.9, 1), Color(1, 0.65, 0.2), Color(0.5, 1, 0.4), Color(0.7, 0.4, 1)]

var place: Node3D
var data: Dictionary
var size: Vector3
var half: Vector3
var height: float
var wall_color: Color
var dice := RandomNumberGenerator.new()
## Floor space already used, by props, people, spots and dressing.
var taken: Array[AABB] = []
var glows := {}


func _init(for_place: Node3D, place_data: Dictionary) -> void:
	place = for_place
	data = place_data
	size = Vector3(data.size[0], data.size[1], data.size[2])
	half = size / 2.0
	height = size.y
	wall_color = Color.html(data.get("walls", "#303030"))
	dice.seed = hash(data.get("name", ""))
	mark_taken()


func dress() -> void:
	var outdoor: bool = data.get("outdoor", false)
	if not outdoor:
		add_room_trim()
	var kits: Array = data.get("dressing", ["street"] if outdoor else [])
	for kit: String in kits:
		match kit:
			"home":
				add_home()
			"industrial":
				add_industrial()
			"clinical":
				add_clinical()
			"office":
				add_office()
			"market":
				add_market()
			"ruins":
				add_ruins()
			"tower":
				add_tower()
			"sim":
				add_sim()
			"street":
				add_street()
			"dock":
				Dock.new(self).build()
			"cemetery":
				add_cemetery()
			"sky":
				add_sky()
			"crown":
				add_crown()
			"helix":
				add_helix_entrance()


## Notes where the props stand and where people and spots are, so nothing is put there.
func mark_taken() -> void:
	for prop: Dictionary in data.get("props", []):
		if prop.has("car"):
			taken.append(AABB(to_vector(prop.at) - Vector3(1.2, 0, 2.6), Vector3(2.4, 1.5, 5.2)))
		elif prop.has("box"):
			var box := to_vector(prop.box)
			taken.append(AABB(to_vector(prop.at) - box / 2.0, box))
		elif prop.has("grid"):
			var piece := to_vector(prop.grid)
			var spread := to_vector(prop.step) * Vector3(prop.count[0] - 1, 0, prop.count[1] - 1)
			taken.append(AABB(to_vector(prop.from) - piece / 2.0, piece + spread.abs()))
	var spots: Array = []
	if data.has("spawn"):
		spots.append(data.spawn)
	if data.has("exit"):
		spots.append(data.exit.at)
	for list: String in ["people", "looks", "choices", "sigils"]:
		for thing: Dictionary in data.get(list, []):
			spots.append(thing.at)
	for single: String in ["buy", "race_at"]:
		if data.has(single):
			spots.append(data[single].at)
	for spot: Array in spots:
		taken.append(AABB(to_vector(spot) - Vector3(1.0, 1.0, 1.0), Vector3(2.0, 2.0, 2.0)))


# ---------- Every room ----------

## Skirting along the floor, a cornice under the ceiling, a vent and a cable conduit.
func add_room_trim() -> void:
	var skirting := Surfaces.tinted(Surfaces.PAINT, wall_color.darkened(0.45))
	var cornice := Surfaces.tinted(Surfaces.PAINT, wall_color.lightened(0.1))
	for wall: Wall in walls():
		box(span(wall, 0.03, 0.12), on_wall(wall, 0.015, 0.06), skirting)
		box(span(wall, 0.12, 0.12), on_wall(wall, 0.06, height - 0.06), cornice)
	var back := walls()[0]
	var vent := Surfaces.tinted(Surfaces.CORRUGATED_METAL, Color(0.45, 0.46, 0.48))
	box(Vector3(0.6, 0.3, 0.04), on_wall(back, 0.02, height - 0.45, size.x * 0.3), vent)
	var conduit := cylinder(0.025, size.x, on_wall(back, 0.05, height - 0.25), Surfaces.tinted(Surfaces.PAINT, Color(0.55, 0.55, 0.53)))
	conduit.rotation.z = PI / 2.0


# ---------- Kits ----------

func add_home() -> void:
	var wood := Surfaces.WOOD
	# Shelves on the side walls, with books.
	for wall: Wall in [walls()[2], walls()[3]]:
		var along := dice.randf_range(-0.2, 0.2) * wall.length
		if not wall_free(wall, along, 1.0, 1.7):
			continue
		for shelf_height: float in [1.4, 1.8]:
			box(Vector3(1.0, 0.03, 0.22) if wall.along == Vector3.RIGHT else Vector3(0.22, 0.03, 1.0), on_wall(wall, 0.11, shelf_height, along), wood)
			var offset := -0.45
			while offset < 0.4:
				var book := Vector3(0.04, dice.randf_range(0.16, 0.24), 0.16)
				var book_size := book if wall.along == Vector3.RIGHT else Vector3(book.z, book.y, book.x)
				box(book_size, on_wall(wall, 0.1, shelf_height + 0.015 + book.y / 2.0, along + offset), paint(NEON[dice.randi() % NEON.size()].darkened(0.5)))
				offset += dice.randf_range(0.045, 0.08)
	# Pictures on the back wall, and a rug.
	var back := walls()[0]
	for along: float in [-size.x * 0.25, size.x * 0.25]:
		if wall_free(back, along, 1.0, 1.6):
			box(Vector3(0.5, 0.4, 0.03), on_wall(back, 0.015, 1.6, along), paint(Color(0.1, 0.08, 0.06)))
			box(Vector3(0.42, 0.32, 0.01), on_wall(back, 0.035, 1.6, along), paint(Color(dice.randf(), dice.randf(), dice.randf()).darkened(0.3)))
	box(Vector3(size.x * 0.4, 0.01, size.z * 0.35), Vector3(0, 0.005, 0), Surfaces.tinted(Surfaces.PAINT, Color(0.35, 0.12, 0.1)))
	add_hanging_lamp(Vector3(0, height, 0), Color(1, 0.75, 0.45), 0.6)


func add_industrial() -> void:
	# Pipes along the length of the ceiling, and beams across it in tall halls.
	var long_x := size.x >= size.z
	var length := size.x if long_x else size.z
	var width := size.z if long_x else size.x
	for i in 3:
		var across := -width * 0.35 + i * width * 0.3
		var at := Vector3(0, height - 0.35 - i * 0.12, across) if long_x else Vector3(across, height - 0.35 - i * 0.12, 0)
		var pipe := cylinder(0.08 + i * 0.03, length, at, Surfaces.RUSTY_METAL)
		if long_x:
			pipe.rotation.z = PI / 2.0
		else:
			pipe.rotation.x = PI / 2.0
	if height >= 5.0:
		var beams: Array[Transform3D] = []
		var step := -length / 2.0 + 2.0
		while step < length / 2.0:
			var at := Vector3(step, height - 0.2, 0) if long_x else Vector3(0, height - 0.2, step)
			beams.append(Transform3D(Basis.IDENTITY, at))
			step += 4.0
		var beam := BoxMesh.new()
		beam.size = Vector3(0.3, 0.4, width) if long_x else Vector3(width, 0.4, 0.3)
		repeats(beam, Surfaces.DARK_METAL, beams)
	# Corrugated panels on the lower walls.
	var panels := Surfaces.tinted(Surfaces.CORRUGATED_METAL, wall_color.lightened(0.15))
	for wall: Wall in walls():
		box(span(wall, 0.03, 1.4), on_wall(wall, 0.03, 0.7), panels)
	# Work lamps.
	var spacing := 6.0 if height >= 5.0 else 4.0
	for at: Vector3 in ceiling_grid(spacing):
		add_hanging_lamp(at, Color(1, 0.8, 0.5), minf(1.5, height * 0.25))
	# Oil drums and crates against the walls.
	var colors := [Color(0.5, 0.15, 0.1), Color(0.15, 0.3, 0.45), Color(0.4, 0.38, 0.1)]
	for spot: Transform3D in floor_spots(0.5, 1.6, Vector3(1.0, 1.0, 1.0), 0.5):
		if dice.randf() < 0.5:
			solid_drum(spot.origin, Surfaces.tinted(Surfaces.RUSTY_METAL, colors[dice.randi() % colors.size()]))
		else:
			solid_box(Vector3(0.8, 0.8, 0.8), spot.origin + Vector3(0, 0.4, 0), Surfaces.WOOD, dice.randf_range(-0.3, 0.3))
			if dice.randf() < 0.4:
				box(Vector3(0.6, 0.6, 0.6), spot.origin + Vector3(0, 1.1, 0), Surfaces.WOOD).rotation.y = dice.randf_range(-0.6, 0.6)


func add_clinical() -> void:
	var tiles := Surfaces.tinted(Surfaces.TILES, Color(0.82, 0.88, 0.9))
	var rail := Surfaces.tinted(Surfaces.PAINT, Color(0.6, 0.66, 0.7))
	for wall: Wall in walls():
		box(span(wall, 0.02, 1.2), on_wall(wall, 0.01, 0.6), tiles)
		box(span(wall, 0.05, 0.12), on_wall(wall, 0.04, 0.95), rail)
	for at: Vector3 in ceiling_grid(3.0):
		box(Vector3(1.2, 0.04, 0.6), at - Vector3(0, 0.02, 0), glow(Color(0.92, 0.97, 1), 2.0))
	# Hand gel on the side walls.
	for wall: Wall in [walls()[2], walls()[3]]:
		var along := -wall.length / 2.0 + 3.0
		while along < wall.length / 2.0:
			if wall_free(wall, along, 0.3, 1.3):
				box(Vector3(0.12, 0.2, 0.08), on_wall(wall, 0.04, 1.3, along), paint(Color(0.95, 0.95, 0.95)))
				box(Vector3(0.04, 0.04, 0.09), on_wall(wall, 0.05, 1.25, along), glow(Color(0.2, 0.6, 1), 1.0))
			along += 6.0


func add_office() -> void:
	for wall: Wall in walls():
		box(span(wall, 0.02, 1.0), on_wall(wall, 0.01, 0.5), Surfaces.WOOD)
	for at: Vector3 in ceiling_grid(3.0):
		box(Vector3(1.2, 0.04, 0.3), at - Vector3(0, 0.02, 0), glow(Color(1, 0.97, 0.9), 1.8))
	var back := walls()[0]
	if wall_free(back, 0.0, 1.2, 1.5):
		box(Vector3(1.2, 0.8, 0.03), on_wall(back, 0.015, 1.5), paint(Color(0.55, 0.4, 0.25)))
		for i in 5:
			box(Vector3(0.18, 0.24, 0.005), on_wall(back, 0.035, 1.5 + dice.randf_range(-0.2, 0.2), -0.45 + i * 0.22), paint(Color(0.92, 0.9, 0.82)))
	var cabinet := Surfaces.tinted(Surfaces.DARK_METAL, Color(0.45, 0.47, 0.5))
	for spot: Transform3D in floor_spots(0.35, 2.0, Vector3(0.7, 1.4, 0.7), 0.6):
		if dice.randf() < 0.6:
			solid_box(Vector3(0.5, 1.3, 0.6), spot.origin + Vector3(0, 0.65, 0), cabinet, 0.0)
		else:
			add_plant(spot.origin)


func add_market() -> void:
	# Strings of bulbs criss-crossing the hall.
	var string_height := minf(height - 0.5, 4.5)
	for color_index in 2:
		var bulbs: Array[Transform3D] = []
		for strand in 4:
			var from := Vector3(-half.x, string_height, dice.randf_range(-half.z, half.z))
			var to := Vector3(half.x, string_height, dice.randf_range(-half.z, half.z))
			for i in 30:
				var t := (i + 0.5 * color_index) / 30.0
				var sag := sin(t * PI) * 0.8
				bulbs.append(Transform3D(Basis.IDENTITY, from.lerp(to, t) - Vector3(0, sag, 0)))
		var bulb := SphereMesh.new()
		bulb.radius = 0.05
		bulb.height = 0.1
		repeats(bulb, glow([Color(1, 0.75, 0.4), Color(1, 0.3, 0.5)][color_index], 4.0), bulbs)
	# Cloths hanging from the top of the walls, and red lanterns.
	for wall: Wall in walls():
		var along := -wall.length / 2.0 + 2.0
		while along < wall.length / 2.0 - 1.0:
			var cloth := Color.from_hsv(dice.randf(), 0.6, 0.5)
			var drop := dice.randf_range(1.0, 2.0)
			box(Vector3(1.2, drop, 0.02) if wall.along == Vector3.RIGHT else Vector3(0.02, drop, 1.2), on_wall(wall, 0.05, height - 0.3 - drop / 2.0, along), paint(cloth))
			along += dice.randf_range(3.0, 5.0)
	for at: Vector3 in ceiling_grid(8.0):
		sphere(0.15, Vector3(at.x, string_height - 1.2, at.z), glow(Color(1, 0.2, 0.1), 2.0))
	# Crates and sacks of produce along the walls.
	for spot: Transform3D in floor_spots(0.5, 1.4, Vector3(0.9, 0.9, 0.9), 0.5):
		if dice.randf() < 0.5:
			solid_box(Vector3(0.7, 0.5, 0.5), spot.origin + Vector3(0, 0.25, 0), Surfaces.WOOD, dice.randf_range(-0.4, 0.4))
		else:
			var sack := sphere(0.3, spot.origin + Vector3(0, 0.25, 0), paint(Color(0.55, 0.45, 0.3)))
			sack.scale = Vector3(1, 0.8, 0.8)


func add_ruins() -> void:
	var rubble: Array[Transform3D] = []
	for wall: Wall in walls():
		for i in int(wall.length / 1.5):
			var along := dice.randf_range(-0.5, 0.5) * wall.length
			var at := on_wall(wall, dice.randf_range(0.3, 1.2), 0.1, along)
			if not is_free(AABB(at - Vector3(0.4, 0.1, 0.4), Vector3(0.8, 0.5, 0.8))):
				continue
			var turn := Basis.from_euler(Vector3(dice.randf_range(-0.6, 0.6), dice.randf() * TAU, dice.randf_range(-0.6, 0.6)))
			rubble.append(Transform3D(turn.scaled(Vector3.ONE * dice.randf_range(0.5, 1.6)), at))
	var chunk := BoxMesh.new()
	chunk.size = Vector3(0.4, 0.25, 0.3)
	repeats(chunk, Surfaces.tinted(Surfaces.CONCRETE, Color(0.2, 0.17, 0.14)), rubble)
	# Beams fallen against the walls, and charred ones still overhead.
	var charred := Surfaces.tinted(Surfaces.WOOD, Color(0.08, 0.06, 0.05))
	for wall: Wall in walls():
		if dice.randf() < 0.6:
			var along := dice.randf_range(-0.3, 0.3) * wall.length
			var at := on_wall(wall, 0.6, 1.2, along)
			if is_free(AABB(at - Vector3(0.8, 1.2, 0.8), Vector3(1.6, 2.4, 1.6))):
				var beam := box(Vector3(0.25, 3.0, 0.25), at, charred)
				beam.rotation = Vector3(wall.into.z * 0.5, 0, -wall.into.x * 0.5)
	for at: Vector3 in ceiling_grid(4.0):
		box(Vector3(size.x, 0.35, 0.3), Vector3(0, height - 0.3, at.z), charred)
	# Scorch marks.
	var soot := radial_stain(Color(0.02, 0.015, 0.01))
	for i in 10:
		var mark := Decal.new()
		mark.texture_albedo = soot
		var width := dice.randf_range(1.5, 4.0)
		mark.size = Vector3(width, 1.0, width)
		mark.position = Vector3(dice.randf_range(-half.x, half.x), 0.2, dice.randf_range(-half.z, half.z))
		place.add_child(mark)


func add_tower() -> void:
	var steel := Surfaces.tinted(Surfaces.METAL_PLATES, Color(0.25, 0.26, 0.28))
	var mullions: Array[Transform3D] = []
	for wall: Wall in walls():
		var along := -wall.length / 2.0 + 1.0
		while along < wall.length / 2.0:
			mullions.append(Transform3D(Basis.IDENTITY, on_wall(wall, 0.05, height / 2.0, along)))
			along += 2.0
	var mullion := BoxMesh.new()
	mullion.size = Vector3(0.1, height, 0.1)
	repeats(mullion, steel, mullions)
	for at: Vector3 in ceiling_grid(3.0):
		box(Vector3(0.8, 0.03, 0.8), at - Vector3(0, 0.015, 0), glow(Color(1, 1, 1), 1.5))
	for spot: Transform3D in floor_spots(0.5, 3.0, Vector3(0.9, 1.6, 0.9), 0.5):
		add_plant(spot.origin)


func add_sim() -> void:
	var seam := glow(Color(0.75, 0.95, 1), 2.5)
	for wall: Wall in walls():
		box(span(wall, 0.03, 0.03), on_wall(wall, 0.02, 0.02), seam)
		if not data.get("outdoor", false):
			box(span(wall, 0.03, 0.03), on_wall(wall, 0.02, height - 0.02), seam)
	# Floor seams every two metres, far too even.
	var lines: Array[Transform3D] = []
	var x := -half.x + 2.0
	while x < half.x:
		lines.append(Transform3D(Basis.IDENTITY, Vector3(x, 0.006, 0)))
		x += 2.0
	var line := BoxMesh.new()
	line.size = Vector3(0.015, 0.01, size.z)
	repeats(line, glow(Color(0.75, 0.95, 1), 0.6), lines)
	# Somewhere the Globe forgot to finish: a patch of wireframe where a wall should be.
	var wall := walls()[dice.randi() % 4]
	var along := dice.randf_range(-0.25, 0.25) * wall.length
	var wire := glow(Color(0, 0.9, 1), 3.0)
	for row in 5:
		box(Vector3(2.4, 0.02, 0.02) if wall.along == Vector3.RIGHT else Vector3(0.02, 0.02, 2.4), on_wall(wall, 0.03, 0.6 + row * 0.4, along), wire)
	for column in 7:
		var offset := -1.2 + column * 0.4
		box(Vector3(0.02, 1.6, 0.02), on_wall(wall, 0.03, 1.4, along + offset), wire)
	add_perfect_day()


## The Globe's idea of a nice room: the same window onto the same sunny sky, with the same
## cloud in it, and the same round bush under each one.
func add_perfect_day() -> void:
	var sky := glow(Color(0.35, 0.65, 1), 0.7)
	var cloud := paint(Color.WHITE)
	var frame := paint(Color(0.92, 0.93, 0.95))
	var pot := paint(Color(0.85, 0.87, 0.9))
	var leaves := paint(Color(0.16, 0.5, 0.2))
	for wall: Wall in walls():
		# Turns a size given as across, up and out so that "across" runs along the wall.
		var turned := func(across: float, up: float, out: float) -> Vector3:
			return Vector3(across, up, out) if wall.along == Vector3.RIGHT else Vector3(out, up, across)
		var along := -wall.length / 2.0 + 2.5
		while along < wall.length / 2.0 - 1.5:
			var middle := minf(height - 1.0, 2.0)
			if is_free(AABB(on_wall(wall, 0.3, middle, along) - Vector3(1, 0.8, 1), Vector3(2, 1.6, 2))):
				box(turned.call(1.8, 1.4, 0.03), on_wall(wall, 0.02, middle, along), sky)
				for bar: float in [-0.9, 0.0, 0.9]:
					box(turned.call(0.07, 1.47, 0.07), on_wall(wall, 0.04, middle, along + bar), frame)
				for edge: float in [-0.7, 0.7]:
					box(turned.call(1.87, 0.07, 0.07), on_wall(wall, 0.04, middle + edge, along), frame)
				for puff: Array in [[-0.55, 0.3, 0.16], [-0.38, 0.36, 0.22], [-0.2, 0.29, 0.15]]:
					box(turned.call(puff[2], puff[2] * 0.6, 0.02), on_wall(wall, 0.04, middle + puff[1], along + puff[0]), cloud)
				if is_free(AABB(on_wall(wall, 0.45, 0.5, along) - Vector3(0.35, 0.5, 0.35), Vector3(0.7, 1.0, 0.7))):
					cylinder(0.22, 0.4, on_wall(wall, 0.45, 0.2, along), pot)
					sphere(0.3, on_wall(wall, 0.45, 0.65, along), leaves)
			along += 4.0


func add_street() -> void:
	add_apron(Surfaces.WET_ASPHALT)
	var kerb := Surfaces.tinted(Surfaces.WET_CONCRETE, Color(0.35, 0.35, 0.37))
	for wall: Wall in walls():
		box(span(wall, 0.3, 0.15), on_wall(wall, -0.15, 0.075), kerb)
	add_puddles(12)
	# Street lamps along the long sides, and lit buildings past every edge.
	for wall: Wall in [walls()[0], walls()[1]]:
		var along := -wall.length / 2.0 + 4.0
		while along < wall.length / 2.0:
			var lamp: Node3D = STREET_LIGHT.instantiate()
			lamp.position = on_wall(wall, -0.6, 0.0, along)
			lamp.rotation.y = atan2(wall.into.x, wall.into.z)
			place.add_child(lamp)
			along += 12.0
	add_backdrop_buildings(1.5, 8.0, 26.0)


func add_cemetery() -> void:
	add_apron(Surfaces.tinted(Surfaces.WET_CONCRETE, Color(0.12, 0.15, 0.12)))
	var stone := Surfaces.tinted(Surfaces.CONCRETE, Color(0.32, 0.33, 0.3))
	var posts: Array[Transform3D] = []
	for wall: Wall in walls():
		box(span(wall, 0.4, 0.9), on_wall(wall, -0.2, 0.45), stone)
		box(span(wall, 0.05, 0.05), on_wall(wall, -0.2, 1.95), Surfaces.DARK_METAL)
		var along := -wall.length / 2.0
		while along < wall.length / 2.0:
			posts.append(Transform3D(Basis.IDENTITY, on_wall(wall, -0.2, 1.4, along)))
			along += 0.25
		# Old trees just outside the wall.
		along = -wall.length / 2.0 + 3.0
		while along < wall.length / 2.0:
			var at := on_wall(wall, -dice.randf_range(2.0, 4.0), 0.0, along)
			cylinder(0.25, 4.0, at + Vector3(0, 2.0, 0), Surfaces.tinted(Surfaces.WOOD, Color(0.15, 0.12, 0.1)))
			sphere(dice.randf_range(1.6, 2.4), at + Vector3(0, 4.6, 0), paint(Color(0.1, 0.16, 0.1)))
			along += dice.randf_range(5.0, 8.0)
	var post := BoxMesh.new()
	post.size = Vector3(0.03, 1.1, 0.03)
	repeats(post, Surfaces.DARK_METAL, posts)
	add_backdrop_buildings(14.0, 20.0, 60.0)


func add_sky() -> void:
	var posts: Array[Transform3D] = []
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.7, 0.85, 1, 0.18)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.05
	glass.metallic = 0.5
	for wall: Wall in walls():
		box(span(wall, 0.08, 0.08), on_wall(wall, 0.04, 1.1), Surfaces.METAL_PLATES)
		box(span(wall, 0.02, 0.95), on_wall(wall, 0.04, 0.55), glass)
		var along := -wall.length / 2.0
		while along <= wall.length / 2.0:
			posts.append(Transform3D(Basis.IDENTITY, on_wall(wall, 0.04, 0.55, along)))
			along += 1.5
	var post := BoxMesh.new()
	post.size = Vector3(0.06, 1.1, 0.06)
	repeats(post, Surfaces.METAL_PLATES, posts)
	# Towers all around, rising out of the haze far below. The Crown's are its own glass ones.
	if data.dressing.has("crown"):
		return
	for i in 18:
		var angle := i * TAU / 18.0 + dice.randf_range(-0.1, 0.1)
		var distance := maxf(half.x, half.z) + dice.randf_range(40.0, 140.0)
		var tower_width := dice.randf_range(14.0, 30.0)
		var top := dice.randf_range(-60.0, 80.0)
		var look := PROPS.facade(Color(0.1, 0.1, 0.13), [NEON[i % NEON.size()], Color(1, 0.85, 0.6)], 0.4)
		var at := Vector3(cos(angle) * distance, (top - 320.0) / 2.0, sin(angle) * distance)
		box(Vector3(tower_width, top + 320.0, tower_width), at, look)
		box(Vector3(0.6, 0.6, 0.6), Vector3(at.x, top + 1.0, at.z), glow(Color(1, 0.1, 0.1), 4.0))


func add_crown() -> void:
	if data.get("outdoor", false):
		place.add_child(CrownCity.new(half, data.dressing.has("sky")))
	else:
		add_daylight_windows()


## The front of Helix Tower at the far end, built over the tower's block and the doors in
## it: a glass wall between white pylons, a portal with a canopy and Helix's double helix,
## wings to either side and the tower stepping up to a spire.
func add_helix_entrance() -> void:
	var white := paint(Color(0.93, 0.94, 0.96))
	var glass := Surfaces.tinted(Surfaces.WHITE_PANEL, Color(0.34, 0.5, 0.68)).duplicate() as StandardMaterial3D
	glass.metallic = 0.7
	glass.roughness = 0.08
	var light := glow(Color(0.45, 0.85, 1), 2.0)
	var face := -half.z
	# Mullions and floor bands over the glass of the block.
	for i in range(-4, 5):
		box(Vector3(0.12, 24.0, 0.12), Vector3(i * 1.2, 18.0, face + 0.05), white)
	for floor_number in range(2, 9):
		box(Vector3(10.2, 0.25, 0.2), Vector3(0, floor_number * 3.6, face + 0.05), white)
	for side: float in [-1.0, 1.0]:
		# The pylons, with a line of light up each.
		box(Vector3(1.4, 36.0, 1.6), Vector3(side * 5.7, 18.0, face - 0.4), white)
		box(Vector3(0.14, 34.0, 0.1), Vector3(side * 5.7, 18.0, face + 0.45), light)
		cylinder(0.12, 6.0, Vector3(side * 5.7, 39.0, face - 0.4), white)
		# The wings, set back from the front.
		box(Vector3(8.0, 11.0, 3.0), Vector3(side * 10.5, 5.5, face - 2.0), glass)
		for y: float in [3.8, 7.4, 11.0]:
			box(Vector3(8.4, 0.35, 3.4), Vector3(side * 10.5, y, face - 2.0), white)
		for x: float in [7.6, 10.5, 13.4]:
			box(Vector3(0.3, 11.0, 0.3), Vector3(side * x, 5.5, face - 0.4), white)
		# The portal: two round columns, the glass doors and their tall handles.
		cylinder(0.28, 3.7, Vector3(side * 2.2, 1.85, face + 0.35), white)
		box(Vector3(1.35, 3.2, 0.06), Vector3(side * 0.72, 1.62, face + 0.22), glass)
		box(Vector3(0.06, 1.2, 0.08), Vector3(side * 0.16, 1.5, face + 0.3), white)
		box(Vector3(0.1, 3.4, 0.14), Vector3(side * 1.48, 1.7, face + 0.22), white)
	box(Vector3(0.06, 3.2, 0.1), Vector3(0, 1.62, face + 0.24), white)
	box(Vector3(6.4, 0.35, 1.7), Vector3(0, 3.85, face + 0.85), white)
	box(Vector3(5.8, 0.05, 1.3), Vector3(0, 3.65, face + 0.85), light)
	box(Vector3(6.4, 0.08, 0.08), Vector3(0, 4.05, face + 1.72), light)
	# A pale step before the doors.
	box(Vector3(5.6, 0.04, 2.6), Vector3(0, 0.02, face + 1.4), white)
	# The double helix above the name.
	for i in 40:
		var turn := i * 0.32
		var y := 6.6 + i * 0.16
		for strand: float in [0.0, PI]:
			sphere(0.14, Vector3(sin(turn + strand) * 0.9, y, face + 0.35 + cos(turn + strand) * 0.2), light)
		if i % 4 == 0:
			box(Vector3(absf(sin(turn)) * 1.8 + 0.1, 0.06, 0.06), Vector3(0, y, face + 0.35), white)
	# The tower above, stepping in to a spire.
	var base := 30.0
	for tier: Array in [[8.0, 18.0], [6.0, 16.0], [4.0, 14.0]]:
		box(Vector3(tier[0], tier[1], 3.0), Vector3(0, base + tier[1] / 2.0, face - 1.6), glass)
		box(Vector3(tier[0] + 0.8, 0.6, 3.6), Vector3(0, base + tier[1], face - 1.6), white)
		base += tier[1]
	cylinder(0.3, 22.0, Vector3(0, base + 11.0, face - 1.6), white)


## A row of tall windows down one long wall, bright with the daylight outside.
func add_daylight_windows() -> void:
	var wall := walls()[2] if size.z >= size.x else walls()[0]
	var top := minf(height - 0.4, 4.5)
	var tall := top - 0.9
	var sky := glow(Color(0.75, 0.87, 1), 1.6)
	var frame := paint(Color(0.95, 0.96, 0.97))
	var along := -wall.length / 2.0 + 1.0
	while along < wall.length / 2.0 - 1.0:
		if wall_free(wall, along, 1.5, 0.9 + tall / 2.0):
			var pane := Vector3(1.4, tall, 0.02) if wall.along == Vector3.RIGHT else Vector3(0.02, tall, 1.4)
			box(pane, on_wall(wall, 0.02, 0.9 + tall / 2.0, along), sky)
			box(Vector3(0.08, tall, 0.06) if wall.along == Vector3.RIGHT else Vector3(0.06, tall, 0.08), on_wall(wall, 0.04, 0.9 + tall / 2.0, along + 0.75), frame)
		along += 1.6
	box(span(wall, 0.12, 0.08), on_wall(wall, 0.06, 0.86), frame)
	box(span(wall, 0.12, 0.08), on_wall(wall, 0.06, top + 0.04), frame)


# ---------- Shared pieces ----------

## Ground past the edges of an outdoor place, so the world doesn't stop at the fence.
func add_apron(look: Material) -> void:
	box(Vector3(size.x + 120.0, 0.2, size.z + 120.0), Vector3(0, -0.12, 0), look)


## Rows of lit buildings just past each edge, `gap` metres out.
func add_backdrop_buildings(gap: float, low: float, high: float) -> void:
	var ledge := Surfaces.tinted(Surfaces.CONCRETE, Color(0.2, 0.19, 0.18))
	for wall: Wall in walls():
		var along := -wall.length / 2.0 - 6.0
		while along < wall.length / 2.0 + 6.0:
			var width := dice.randf_range(6.0, 12.0)
			var depth := 8.0
			var tall := dice.randf_range(low, high)
			var wall_tint := Color(dice.randf_range(0.12, 0.3), dice.randf_range(0.1, 0.2), dice.randf_range(0.1, 0.2))
			var look := PROPS.facade(wall_tint, [NEON[dice.randi() % NEON.size()], Color(1, 0.8, 0.55)], 0.45)
			var middle := on_wall(wall, -(gap + depth / 2.0), tall / 2.0, along + width / 2.0)
			var footprint := Vector3(width, tall, depth) if wall.along == Vector3.RIGHT else Vector3(depth, tall, width)
			box(footprint, middle, look)
			box(footprint + Vector3(0.4, 0.4 - tall, 0.4), Vector3(middle.x, tall, middle.z), ledge)
			along += width + 0.5


func add_puddles(count: int) -> void:
	var water := Color(0.01, 0.01, 0.015)
	var shape := radial_stain(water)
	var smooth := GradientTexture2D.new()
	smooth.gradient = Gradient.new()
	smooth.gradient.set_color(0, Color(1, 0, 0))
	smooth.gradient.set_color(1, Color(1, 0, 0))
	for i in count:
		var puddle := Decal.new()
		puddle.texture_albedo = shape
		puddle.texture_orm = smooth
		puddle.albedo_mix = 0.6
		var width := dice.randf_range(1.0, 3.5)
		puddle.size = Vector3(width, 0.6, width * dice.randf_range(0.3, 0.8))
		puddle.position = Vector3(dice.randf_range(-half.x, half.x), 0.1, dice.randf_range(-half.z, half.z))
		puddle.rotation.y = dice.randf_range(0, PI)
		place.add_child(puddle)


## A dark round patch that fades out at its edge, for puddles and soot.
func radial_stain(color: Color) -> GradientTexture2D:
	var stain := GradientTexture2D.new()
	stain.fill = GradientTexture2D.FILL_RADIAL
	stain.fill_from = Vector2(0.5, 0.5)
	stain.fill_to = Vector2(1.0, 0.5)
	stain.gradient = Gradient.new()
	stain.gradient.set_color(0, color)
	stain.gradient.set_color(1, Color(color, 0.0))
	stain.gradient.add_point(0.7, Color(color, 0.85))
	return stain


## A lamp on a cord from the ceiling point `top`, `drop` metres down.
func add_hanging_lamp(top: Vector3, color: Color, drop: float) -> void:
	box(Vector3(0.015, drop, 0.015), top - Vector3(0, drop / 2.0, 0), paint(Color(0.05, 0.05, 0.05)))
	var shade := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.05
	cone.bottom_radius = 0.22
	cone.height = 0.18
	cone.radial_segments = 12
	cone.material = Surfaces.tinted(Surfaces.PAINT, Color(0.2, 0.22, 0.2))
	shade.mesh = cone
	shade.position = top - Vector3(0, drop + 0.09, 0)
	place.add_child(shade)
	sphere(0.06, top - Vector3(0, drop + 0.16, 0), glow(color, 5.0))


func add_plant(at: Vector3) -> void:
	solid_drum(at, Surfaces.tinted(Surfaces.CONCRETE, Color(0.35, 0.3, 0.28)), 0.25, 0.5)
	var leaf := SphereMesh.new()
	leaf.radius = 0.09
	leaf.height = 0.18
	var leaves: Array[Transform3D] = []
	for i in 40:
		var turn := i * 2.4
		var up := i / 40.0
		var spread := 0.32 * sin(PI * (0.15 + up * 0.8))
		var flat := Basis.from_euler(Vector3(0.6 * sin(turn), turn, 0.4)).scaled(Vector3(1.0, 0.25, 1.8))
		leaves.append(Transform3D(flat, at + Vector3(cos(turn) * spread, 0.55 + up * 0.85, sin(turn) * spread)))
	repeats(leaf, paint(Color(0.15, 0.4, 0.17)), leaves)


# ---------- Placing things ----------

## One side of the place: the middle of it at floor level, the way along it, the way into
## the place, and how long it is.
class Wall:
	var middle: Vector3
	var along: Vector3
	var into: Vector3
	var length: float

	func _init(wall_middle: Vector3, wall_along: Vector3, wall_into: Vector3, wall_length: float) -> void:
		middle = wall_middle
		along = wall_along
		into = wall_into
		length = wall_length


## The four walls. The first is the back wall, at -Z.
func walls() -> Array[Wall]:
	return [
		Wall.new(Vector3(0, 0, -half.z), Vector3.RIGHT, Vector3.BACK, size.x),
		Wall.new(Vector3(0, 0, half.z), Vector3.RIGHT, Vector3.FORWARD, size.x),
		Wall.new(Vector3(-half.x, 0, 0), Vector3.BACK, Vector3.RIGHT, size.z),
		Wall.new(Vector3(half.x, 0, 0), Vector3.BACK, Vector3.LEFT, size.z),
	]


## A point `out` metres into the room from `wall`, `up` metres high and `along` it.
func on_wall(wall: Wall, out: float, up: float, along := 0.0) -> Vector3:
	return wall.middle + wall.into * out + wall.along * along + Vector3(0, up, 0)


## The size of a strip running the whole length of `wall`, `depth` thick and `tall` high.
func span(wall: Wall, depth: float, tall: float) -> Vector3:
	return (wall.along * wall.length + wall.into * depth).abs() + Vector3(0, tall, 0)


## Whether the wall is clear of props for `width` metres around `along`, at `up` metres high.
func wall_free(wall: Wall, along: float, width: float, up: float) -> bool:
	var middle := on_wall(wall, 0.2, up, along)
	var extent := (wall.along * width + wall.into * 0.4).abs() + Vector3(0, 0.8, 0)
	return is_free(AABB(middle - extent / 2.0, extent))


## Points spread under the ceiling, `spacing` metres apart.
func ceiling_grid(spacing: float) -> Array[Vector3]:
	var points: Array[Vector3] = []
	var x := -half.x + spacing / 2.0
	while x < half.x:
		var z := -half.z + spacing / 2.0
		while z < half.z:
			points.append(Vector3(x, height, z))
			z += spacing
		x += spacing
	return points


## Free places on the floor along the walls, `from_wall` metres out and about `spacing`
## metres apart, each big enough for `footprint`. Only `share` of them are used.
func floor_spots(from_wall: float, spacing: float, footprint: Vector3, share: float) -> Array[Transform3D]:
	var spots: Array[Transform3D] = []
	for wall: Wall in walls():
		var along := -wall.length / 2.0 + from_wall + 0.3
		while along < wall.length / 2.0 - from_wall - 0.3:
			var at := on_wall(wall, from_wall, 0.0, along)
			var area := AABB(at - Vector3(footprint.x / 2.0, 0, footprint.z / 2.0), footprint)
			if dice.randf() < share and is_free(area):
				taken.append(area)
				spots.append(Transform3D(Basis.IDENTITY, at))
			along += spacing
	return spots


func is_free(area: AABB) -> bool:
	for other: AABB in taken:
		if other.intersects(area):
			return false
	return true


# ---------- Building blocks ----------

func paint(color: Color) -> StandardMaterial3D:
	return Surfaces.tinted(Surfaces.PAINT, color)


func glow(color: Color, energy: float) -> StandardMaterial3D:
	var key := "%s %s" % [color, energy]
	if not glows.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = energy
		glows[key] = material
	return glows[key]


func box(box_size: Vector3, at: Vector3, look: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = box_size
	return add_mesh(mesh, at, look)


func cylinder(radius: float, length: float, at: Vector3, look: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh.radial_segments = 12
	return add_mesh(mesh, at, look)


func sphere(radius: float, at: Vector3, look: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	return add_mesh(mesh, at, look)


func add_mesh(mesh: PrimitiveMesh, at: Vector3, look: Material) -> MeshInstance3D:
	mesh.material = look
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	place.add_child(instance)
	return instance


## A box Jax can't walk through, turned `turn` radians.
func solid_box(box_size: Vector3, at: Vector3, look: Material, turn: float) -> void:
	var body := StaticBody3D.new()
	body.position = at
	body.rotation.y = turn
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = box_size
	body.add_child(shape)
	place.add_child(body)
	var mesh := BoxMesh.new()
	mesh.size = box_size
	mesh.material = look
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	body.add_child(instance)


## An upright drum standing on the floor at `at`, such as an oil drum or a plant pot.
func solid_drum(at: Vector3, look: Material, radius := 0.3, tall := 0.9) -> void:
	var body := StaticBody3D.new()
	body.position = at + Vector3(0, tall / 2.0, 0)
	var shape := CollisionShape3D.new()
	shape.shape = CylinderShape3D.new()
	shape.shape.radius = radius
	shape.shape.height = tall
	body.add_child(shape)
	place.add_child(body)
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = tall
	mesh.radial_segments = 16
	mesh.material = look
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	body.add_child(instance)


## Many copies of one mesh, drawn together.
func repeats(mesh: PrimitiveMesh, look: Material, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	mesh.material = look
	var copies := MultiMesh.new()
	copies.transform_format = MultiMesh.TRANSFORM_3D
	copies.mesh = mesh
	copies.instance_count = transforms.size()
	for i in transforms.size():
		copies.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = copies
	place.add_child(instance)


static func to_vector(values: Array) -> Vector3:
	return Vector3(values[0], values[1], values[2])
