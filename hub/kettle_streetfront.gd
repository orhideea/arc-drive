extends "res://hub/kettle_city.gd"
## The neon of Kettle Street itself: shopfronts with awnings along both sides, signs hanging
## out from the walls and fixed flat to them at every height, huge signs on the towers and
## past the ends of the street, and their light lying on the wet ground.
##
## It borrows the sign and lamp helpers of the city around it (hub/kettle_city.gd).

## The fronts of the street's buildings, which the signs hang from.
const NORTH_WALL := -3.7
const SOUTH_WALL := 19.7
## The shops: [middle x, width, on the north side, name]. They stand between the gates,
## the doors and the graffiti.
const SHOPS := [
	[-55.0, 3.6, true, "EEL PIES"], [-41.8, 4.6, true, "OLD MOTHER WEI"], [-10.6, 3.6, true, "SOCKET & SON"],
	[11.6, 4.8, true, "LUCKY RIVET"], [21.5, 3.4, true, "LOANS"], [33.9, 3.6, true, "BRASS KETTLE TEAS"],
	[-49.7, 3.6, false, "GRAFTS"], [-34.5, 3.0, false, "KEYS CUT"], [-17.5, 2.6, false, "PIPS"],
	[18.0, 4.4, false, "MOTH LANTERN CO"], [35.5, 4.2, false, "RAMEN 9"], [43.0, 5.0, false, "SECOND HAND ARMS"],
]
## Signs hanging out from the walls: [x, lowest point, size, on the north side, word].
const HANGING := [
	[-56.5, 5.5, 1.3, true, "OXTAIL"], [-46.5, 8.0, 1.7, true, "LUCKY 8"], [-48.5, 17.5, 1.2, true, "BATHS"],
	[-43.5, 5.0, 1.0, true, "DENTIST"], [-39.0, 12.5, 1.9, true, "NIGHTOWL"], [-31.0, 6.0, 1.3, true, "EMBER"],
	[-28.0, 12.0, 2.2, true, "GILDED"], [-24.0, 6.5, 1.0, true, "COIN-OP"], [-15.5, 13.5, 1.5, true, "SYNTH"],
	[-9.5, 5.0, 1.2, true, "CHOW"], [9.5, 6.5, 1.4, true, "KITE"], [14.5, 12.0, 2.3, true, "VIOLET"],
	[22.5, 5.0, 1.0, true, "LUMEN"], [26.0, 8.0, 1.3, true, "MOTH"], [35.0, 6.0, 1.2, true, "RIVET"],
	[38.5, 11.5, 2.4, true, "HOTEL"], [44.0, 5.5, 1.1, true, "RAMEN"], [49.5, 8.5, 1.8, true, "EMBASSY"],
	[56.5, 6.0, 1.3, true, "SOUP"],
	[-58.5, 7.0, 1.3, false, "RAMEN"], [-51.5, 9.0, 1.6, false, "EELS"], [-44.0, 6.0, 1.2, false, "SOCKETS"],
	[-37.5, 11.0, 2.2, false, "GRAFTS"], [-27.0, 6.5, 1.3, false, "PAWN"], [-18.0, 6.0, 1.4, false, "LOANS"],
	[-10.0, 9.5, 2.0, false, "CANDLE"], [-5.5, 5.0, 1.0, false, "BEDS"], [1.0, 7.0, 1.4, false, "SPARKS"],
	[6.0, 11.0, 1.2, false, "ORCHID"], [13.0, 6.5, 1.3, false, "TAILOR"], [18.5, 9.0, 2.2, false, "LANTERN"],
	[29.5, 6.0, 1.3, false, "CURIOS"], [33.0, 11.0, 2.3, false, "OVERLOCK"], [42.5, 7.0, 1.4, false, "FUSE"],
	[47.0, 12.0, 1.8, false, "DUMPLING"], [55.0, 6.0, 1.3, false, "TEETH"],
]
## Boards fixed flat to the walls: [x, height, on the north side, words, letter size].
const BOARDS := [
	[-51.0, 9.8, true, "SILVER EEL\nBATH HOUSE", 0.012], [-36.8, 8.4, true, "RENT-A-LUNG", 0.011],
	[-19.0, 9.0, true, "TWIN MOON NOODLES", 0.009], [-21.0, 17.0, true, "SPARKWELL\nCELLS", 0.018],
	[16.0, 8.6, true, "THE PATCHED ARM", 0.012], [30.0, 13.0, true, "NIGHT\nMARKET", 0.02],
	[47.0, 21.0, true, "GLOWCAP\nTONIC", 0.028],
	[-53.0, 15.5, false, "LAST LIGHT\nLODGING", 0.016], [-33.0, 8.8, false, "HOT PIPE BAR", 0.014],
	[-12.0, 20.5, false, "COGWORTH\nLIMBS", 0.024], [2.0, 14.0, false, "DRIP & DRY", 0.014],
	[18.0, 22.0, false, "JADE RAT\nCASINO", 0.022], [38.0, 8.6, false, "NEEDLE ALLEY", 0.013],
	[39.0, 18.0, false, "VAPOUR\nPARLOUR", 0.028],
]
## Huge signs on the towers behind the buildings: [x, height, on the north side, word].
const TOWER_SIGNS := [
	[-88.0, 34.0, true, "EMBER"], [-57.0, 52.0, true, "KETTLE"], [-2.0, 44.0, true, "LUMEN"], [31.0, 56.0, true, "BRASS"],
	[68.0, 34.0, true, "ORCHID"], [-72.0, 46.0, false, "GILDED"], [-35.0, 38.0, false, "VIOLET"],
	[14.0, 54.0, false, "MOTHS"], [55.0, 42.0, false, "SPARKS"], [92.0, 36.0, false, "HOTEL"],
]
## Boards hung under the street's bridges: [x, height, z, words].
const HUNG := [[-40.0, 8.6, 5.0, "UNDERMARKET"], [-12.0, 8.5, 10.5, "KETTLE ST"], [22.0, 8.6, 6.0, "STEAM BATHS"],
		[46.0, 8.4, 10.0, "LAST TRAM"]]

var ripples: ImageTexture
var spills := {}


func _ready() -> void:
	dice.seed = 1204
	steel = Surfaces.tinted(Surfaces.DARK_METAL, Color(0.1, 0.1, 0.12))
	rust = Surfaces.tinted(Surfaces.RUSTY_METAL, Color(0.3, 0.19, 0.13))
	ripples = ripple_texture()
	var quad := QuadMesh.new()
	meshes["quad"] = quad
	for i in SHOPS.size():
		add_shop(SHOPS[i][0], SHOPS[i][1], SHOPS[i][2], SHOPS[i][3], NEON[i % NEON.size()])
	for i in HANGING.size():
		add_hanging(HANGING[i], NEON[(i * 5 + 1) % NEON.size()])
	for i in BOARDS.size():
		var board: Array = BOARDS[i]
		var front := 0.0 if board[2] else 180.0
		var z := NORTH_WALL if board[2] else SOUTH_WALL
		var color: Color = NEON[(i * 5 + 2) % NEON.size()]
		add_board(board[3], Vector3(board[0], board[1], z), front, color, board[4])
		add_spill(board[0], board[2], color)
	for i in TOWER_SIGNS.size():
		add_tower_sign(TOWER_SIGNS[i], NEON[i % NEON.size()])
	for i in HUNG.size():
		add_hung_board(HUNG[i], NEON[(i + 1) % NEON.size()])
	add_far_end_signs()
	draw_batches()
	# Lettering too far off to read is not drawn.
	for label: Label3D in find_children("*", "Label3D", false, false):
		label.visibility_range_end = 220.0


## A shop: a lit window full of goods behind a counter, an awning with lanterns under it
## and the name over the top.
func add_shop(x: float, width: float, north: bool, shop_name: String, color: Color) -> void:
	var out := 1.0 if north else -1.0
	var wall := NORTH_WALL - 0.1 if north else SOUTH_WALL + 0.1
	var warm: Color = [Color(1, 0.62, 0.25), Color(1, 0.75, 0.45), Color(0.45, 0.9, 0.75), Color(1, 0.45, 0.55)][dice.randi() % 4]
	glow_block(Vector3(width, 1.9, 0.06), Vector3(x, 1.75, wall + out * 0.06), warm.darkened(0.45), 0.9)
	for shelf: float in [1.45, 2.05]:
		block(Vector3(width, 0.06, 0.2), Vector3(x, shelf, wall + out * 0.16), steel)
		var goods := x - width / 2.0 + 0.25
		while goods < x + width / 2.0 - 0.2:
			var size := Vector3(dice.randf_range(0.14, 0.34), dice.randf_range(0.14, 0.42), 0.14)
			block(size, Vector3(goods, shelf + size.y / 2.0, wall + out * 0.18), steel if dice.randf() < 0.6 else rust)
			goods += dice.randf_range(0.3, 0.6)
	block(Vector3(width + 0.1, 0.8, 0.35), Vector3(x, 0.55, wall + out * 0.2), rust)
	block(Vector3(width + 0.25, 0.08, 0.45), Vector3(x, 0.98, wall + out * 0.22), steel)
	for post in 3:
		block(Vector3(0.12, 2.8, 0.2), Vector3(x + (post - 1) * width / 2.0, 1.4, wall + out * 0.12), steel)
	# The awning slopes down over the pavement, with a neon tube along its edge.
	var slope := Basis(Vector3.RIGHT, out * 0.28)
	var cloth := Surfaces.tinted(Surfaces.CORRUGATED_METAL, color.darkened(0.6))
	add_to("box", cloth, Transform3D(slope * Basis.from_scale(Vector3(width + 0.5, 0.07, 1.3)), Vector3(x, 2.92, wall + out * 0.66)))
	glow_block(Vector3(width + 0.5, 0.07, 0.07), Vector3(x, 2.72, wall + out * 1.3), color, 2.5)
	for i in int(width):
		var at := Vector3(x - width / 2.0 + 0.6 + i, 2.4, wall + out * 1.0)
		block(Vector3(0.02, 0.3, 0.02), at + Vector3(0, 0.3, 0), steel)
		add_to("ball", glow(warm, 2.2), Transform3D(Basis.from_scale(Vector3(0.14, 0.18, 0.14)), at))
	add_board(shop_name, Vector3(x, 3.6, wall + out * 0.25), 0.0 if north else 180.0, color,
			minf(0.009, width / (shop_name.length() * 46.0)))
	add_spill(x, north, warm)
	add_spill(x + 0.8, north, color)


## A board with a glowing frame and words on it, facing the way `turn` says.
func add_board(words: String, at: Vector3, turn: float, color: Color, letter_size: float) -> void:
	var lines := words.split("\n")
	var longest := 0
	for line in lines:
		longest = maxi(longest, line.length())
	var size := Vector2(longest * 46.0 + 50.0, lines.size() * 74.0 + 26.0) * letter_size
	var basis := Basis(Vector3.UP, deg_to_rad(turn))
	add_to("box", glow(color.darkened(0.85), 0.6), Transform3D(basis * Basis.from_scale(Vector3(size.x, size.y, 0.12)), at))
	for edge: float in [-1.0, 1.0]:
		add_to("box", glow(color, 2.5), Transform3D(basis * Basis.from_scale(Vector3(size.x + 0.1, 0.07, 0.16)), at + Vector3(0, edge * size.y / 2.0, 0)))
		add_to("box", glow(color, 2.5), Transform3D(basis * Basis.from_scale(Vector3(0.07, size.y, 0.16)), at + basis.x * edge * size.x / 2.0))
	add_words(words, at + basis.z * 0.09, turn, color, letter_size)


## A sign standing out from a wall on two iron arms, read walking up or down the street.
func add_hanging(sign: Array, color: Color) -> void:
	var grow: float = sign[2]
	var out := 1.0 if sign[3] else -1.0
	var wall := NORTH_WALL if sign[3] else SOUTH_WALL
	var tall: float = sign[4].length() * 0.62 * grow + 0.5
	var at := Vector3(sign[0], sign[1] + tall / 2.0, wall + out * (0.55 * grow + 0.25))
	add_blade_sign(at, sign[4], color, grow)
	for y: float in [-0.35, 0.35]:
		beam(Vector3(at.x, at.y + y * tall, wall), Vector3(at.x, at.y + y * tall, at.z), 0.09, steel)
	add_spill(sign[0], sign[3], color)


func add_tower_sign(sign: Array, color: Color) -> void:
	var z := -36.0 if sign[2] else 50.0
	var back := -40.0 if sign[2] else 54.0
	var at := Vector3(sign[0], sign[1], z)
	add_blade_sign(at, sign[3], color, 4.5)
	for y: float in [-5.0, 5.0]:
		beam(Vector3(at.x, at.y + y, back), Vector3(at.x, at.y + y, z), 0.4, steel)


## A board on two chains under a bridge, readable from both ways along the street.
func add_hung_board(hung: Array, color: Color) -> void:
	var at := Vector3(hung[0], hung[1], hung[2])
	for turn: float in [90.0, -90.0]:
		add_board(hung[3], at + Vector3(0.07 * signf(turn), 0, 0), turn, color, 0.009)
	for z: float in [-1.4, 1.4]:
		beam(at + Vector3(0, 0.4, z), Vector3(at.x, at.y + 2.6, at.z + z), 0.05, steel)


## What closes the view down the street: tall signs on the blocks across the road and more
## on the buildings before them.
func add_far_end_signs() -> void:
	var words := ["HOTEL", "GILDED", "EMBER", "SYNTH", "LUMEN", "RAMEN", "ORCHID", "KITE"]
	var i := 0
	for side: float in [-1.0, 1.0]:
		var facing := -90.0 * side
		for spot: Array in [[-11.0, 17.0], [-3.0, 8.0], [19.0, 10.0], [27.0, 19.0]]:
			var color: Color = NEON[i % NEON.size()]
			var letters := "\n".join(words[i % words.size()].split(""))
			add_board(letters, Vector3(side * 95.7, spot[1], spot[0]), facing, color, 0.028)
			i += 1
		# Hanging out from the buildings past the barrier.
		for spot: Array in [[66.0, 8.0, true], [73.0, 14.0, false], [79.0, 6.0, true], [86.0, 11.0, false], [90.0, 17.0, true]]:
			add_hanging([side * spot[0], spot[1], 2.0, spot[2], words[i % words.size()]], NEON[(i + 3) % NEON.size()])
			i += 1


## A sign's light lying on the wet ground: a patch on the pavement under it and another out
## on the road, broken up by ripples.
func add_spill(x: float, north: bool, color: Color) -> void:
	var out := 1.0 if north else -1.0
	var wall := NORTH_WALL if north else SOUTH_WALL
	add_patch(Vector3(x, 0.17, wall + out * 2.0), Vector2(3.6, 3.2), color, 0.32)
	add_patch(Vector3(x + dice.randf_range(-3, 3), 0.03, wall + out * dice.randf_range(5.0, 10.0)),
			Vector2(dice.randf_range(3.5, 7.0), dice.randf_range(1.0, 2.6)), color, 0.28)


func add_patch(at: Vector3, size: Vector2, color: Color, strength: float) -> void:
	var key := "%s %s" % [color, strength]
	if not spills.has(key):
		var look := StandardMaterial3D.new()
		look.albedo_texture = ripples
		look.albedo_color = Color(color, strength)
		look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		look.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		spills[key] = look
	var flat := Basis(Vector3.RIGHT, -PI / 2.0) * Basis.from_scale(Vector3(size.x, size.y, 1))
	add_to("quad", spills[key], Transform3D(flat, at))


## A white patch fading to its edges and broken into short dashes, as light looks on
## rippled water.
func ripple_texture() -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.seed = 9
	noise.frequency = 0.09
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var edge := maxf(1.0 - Vector2(x - 31.5, y - 31.5).length() / 32.0, 0.0)
			var dash := smoothstep(-0.2, 0.4, noise.get_noise_2d(x * 3.0, y * 0.8))
			image.set_pixel(x, y, Color(1, 1, 1, edge * dash))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
