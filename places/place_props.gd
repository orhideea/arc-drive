extends RefCounted
## The things a place lists by "model" in places.json, so that what Jax examines looks like
## what it is. Each faces +Z and is placed at "at", turned by "yaw".

const PROPS := preload("res://cutscene/cutscene_props.gd")
const PERSON := preload("res://characters/aurel.tscn")
const PAPER := Color(0.92, 0.9, 0.84)


static func make(info: Dictionary) -> Node3D:
	var result: Node3D
	match info.model:
		"drawings":
			result = drawings()
		"papers":
			result = papers()
		"card":
			result = card()
		"tunnel_window":
			result = tunnel_window()
		"garden_screen":
			result = garden_screen()
		"heart_monitor":
			result = heart_monitor()
		"ceiling_camera":
			result = ceiling_camera()
		"track_map":
			result = track_map()
		"lift_door":
			result = lift_door()
		"freight_lift":
			result = freight_lift()
		"drain_grate":
			result = drain_grate()
		"floor_grate":
			result = floor_grate()
		"statue":
			result = statue()
		"station_door":
			result = station_door()
		"calendar":
			result = calendar()
		"photo":
			result = photo()
		"shelves":
			result = shelves()
		"guild_pipes":
			result = guild_pipes()
		"implant_bin":
			result = implant_bin()
		"chalk_arrow":
			result = chalk_arrow()
		"noodle_boat":
			result = noodle_boat()
		"cash_box":
			result = cash_box()
		"stairs":
			result = stairs()
		"wanted_board":
			result = wanted_board()
		"coffee_machine":
			result = coffee_machine()
		"glass":
			result = glass(info)
		"jars":
			result = jars()
		"ring_sketch":
			result = ring_sketch()
		"face_down_photo":
			result = face_down_photo()
		"workbench":
			result = workbench()
		"packed_bag":
			result = packed_bag()
		"broken_seal":
			result = broken_seal()
		"hover_bike":
			result = hover_bike()
		"cracks":
			result = cracks()
		"office_desk":
			result = office_desk()
		"security_drone":
			result = security_drone()
		"smoke_plume":
			result = smoke_plume()
		"wedged_doors":
			result = wedged_doors()
		"camp_bed":
			result = camp_bed()
		"bell":
			result = bell()
		"handprints":
			result = handprints()
		"sigil_stone":
			result = sigil_stone()
		"robot_heads":
			result = robot_heads()
		"robot_bench":
			result = robot_bench()
		"flower_memorial":
			result = flower_memorial()
		"van":
			result = van()
		"anvil":
			result = anvil()
		"fight_board":
			result = fight_board()
	result.position = Vector3(info.at[0], info.at[1], info.at[2])
	result.rotation.y = deg_to_rad(info.get("yaw", 0.0))
	result.scale = Vector3.ONE * info.get("scale", 1.0)
	return result


static func box(parent: Node3D, size: Vector3, at: Vector3, color: Color, glow := 0.0, turn := 0.0) -> MeshInstance3D:
	var mesh := PROPS.add_box(parent, size, at, color, glow)
	mesh.rotation.z = deg_to_rad(turn)
	return mesh


## Six of a child's drawings taped to the wall, each one a cyan car. One has wings.
static func drawings() -> Node3D:
	var result := Node3D.new()
	var cyan := Color(0.0, 0.65, 0.85)
	for i in 6:
		var sheet := Node3D.new()
		sheet.position = Vector3((i % 3 - 1) * 0.42, 0.18 - (i / 3) * 0.38, 0)
		sheet.rotation.z = deg_to_rad([3.0, -4.0, 2.0, -2.0, 4.0, -3.0][i])
		result.add_child(sheet)
		box(sheet, Vector3(0.36, 0.28, 0.01), Vector3.ZERO, PAPER, 0.15)
		box(sheet, Vector3(0.24, 0.06, 0.005), Vector3(0, -0.02, 0.01), cyan, 0.4)
		box(sheet, Vector3(0.11, 0.05, 0.005), Vector3(-0.01, 0.03, 0.01), cyan, 0.4)
		for x: float in [-0.07, 0.07]:
			box(sheet, Vector3(0.045, 0.045, 0.006), Vector3(x, -0.06, 0.012), Color(0.08, 0.08, 0.1))
		box(sheet, Vector3(0.3, 0.008, 0.005), Vector3(0, -0.09, 0.01), Color(0.25, 0.25, 0.3))
		box(sheet, Vector3(0.07, 0.025, 0.006), Vector3(0, 0.14, 0.012), Color(0.75, 0.65, 0.35))
		if i == 1:
			box(sheet, Vector3(0.12, 0.025, 0.005), Vector3(-0.1, 0.04, 0.013), cyan, 0.4, -30.0)
			box(sheet, Vector3(0.12, 0.025, 0.005), Vector3(0.09, 0.05, 0.013), cyan, 0.4, 30.0)
	return result


## A pile of bills on a table, the top one stamped in red.
static func papers() -> Node3D:
	var result := Node3D.new()
	for i in 4:
		var sheet := box(result, Vector3(0.3, 0.006, 0.4), Vector3(i * 0.05 - 0.08, 0.004 + i * 0.007, 0), PAPER, 0.1)
		sheet.rotation.y = i * 0.35 - 0.5
	var top := Node3D.new()
	top.position = Vector3(0.07, 0.033, 0)
	top.rotation.y = 0.55
	result.add_child(top)
	for row in 5:
		box(top, Vector3(0.2, 0.001, 0.012), Vector3(-0.02, 0, -0.14 + row * 0.04), Color(0.2, 0.2, 0.25))
	box(top, Vector3(0.18, 0.002, 0.07), Vector3(0.02, 0, 0.1), Color(0.85, 0.05, 0.05), 0.3)
	return result


## A folded get-well card standing on a table, with a heart on the front.
static func card() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(0.3, 0.22, 0.01), Vector3(0, 0.11, 0), Color(1.0, 0.85, 0.3), 0.15)
	for x: float in [-0.025, 0.025]:
		box(result, Vector3(0.06, 0.09, 0.005), Vector3(x, 0.12, 0.008), Color(0.95, 0.1, 0.3), 0.4, -x * 1600.0)
	return result


## A window onto the Kettle: the far wall of the tunnel stacked with lit windows, and the
## rock vault above it.
static func tunnel_window() -> Node3D:
	var result := Node3D.new()
	var frame := Color(0.16, 0.12, 0.09)
	box(result, Vector3(2.2, 1.3, 0.02), Vector3.ZERO, Color(0.015, 0.02, 0.035))
	var lights := [Color(1, 0.75, 0.35), Color(0.3, 0.85, 1), Color(1, 0.35, 0.65), Color(1, 0.9, 0.7)]
	for column in 14:
		for row in 7:
			if (column * 5 + row * 3) % 4 == 0 or (column + row) % 7 == 0:
				continue
			box(result, Vector3(0.08, 0.09, 0.005), Vector3(-0.98 + column * 0.15, -0.54 + row * 0.13, 0.012),
					lights[(column / 3 + row) % lights.size()], 1.2)
	for i in 9:
		var drop: float = [0.3, 0.2, 0.34, 0.24, 0.16, 0.28, 0.22, 0.32, 0.2][i]
		box(result, Vector3(0.27, drop, 0.015), Vector3(-0.98 + i * 0.245, 0.65 - drop / 2.0, 0.02), Color(0.07, 0.055, 0.05))
	for x: float in [-1.12, 0.0, 1.12]:
		box(result, Vector3(0.06, 1.42, 0.08), Vector3(x, 0, 0.03), frame)
	for y: float in [-0.68, 0.68]:
		box(result, Vector3(2.3, 0.07, 0.1), Vector3(0, y, 0.04), frame)
	# Keeps the camera from backing into the window.
	add_solid(result, Vector3(2.3, 1.42, 0.12), Vector3(0, 0, 0.03))
	return result


## A screen playing the Crown's gardens in sunshine: sky, lawn, trees and one bird.
static func garden_screen() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(3.3, 1.65, 0.03), Vector3.ZERO, Color(0.06, 0.07, 0.09))
	box(result, Vector3(3.15, 1.5, 0.01), Vector3(0, 0, 0.02), Color(0.3, 0.6, 0.95), 0.7)
	box(result, Vector3(3.15, 0.45, 0.01), Vector3(0, -0.525, 0.03), Color(0.18, 0.5, 0.15), 0.6)
	var sun := PROPS.add_cylinder(result, 0.16, 0.01, Vector3(1.1, 0.45, 0.03), Color(1, 0.92, 0.5), 1.5, 24)
	sun.rotation.x = PI / 2
	for x: float in [-1.15, -0.5, 0.75]:
		box(result, Vector3(0.09, 0.45, 0.01), Vector3(x, -0.2, 0.04), Color(0.3, 0.18, 0.08), 0.4)
		for blob: Vector3 in [Vector3(0, 0.2, 0), Vector3(-0.17, 0.08, 0), Vector3(0.17, 0.08, 0)]:
			var leaves := PROPS.add_cylinder(result, 0.21, 0.01, Vector3(x, 0, 0.05) + blob, Color(0.1, 0.38, 0.12), 0.6, 12)
			leaves.rotation.x = PI / 2
	box(result, Vector3(0.6, 0.02, 0.01), Vector3(0.25, 0.05, 0.05), Color(0.3, 0.18, 0.08), 0.4)
	box(result, Vector3(0.14, 0.08, 0.01), Vector3(0.25, 0.1, 0.06), Color(0.9, 0.25, 0.15), 0.8)
	box(result, Vector3(0.07, 0.07, 0.01), Vector3(0.33, 0.15, 0.06), Color(0.9, 0.25, 0.15), 0.8)
	return result


## A bedside monitor on a pole, its screen drawing a heartbeat.
static func heart_monitor() -> Node3D:
	var result := Node3D.new()
	var shell := Color(0.55, 0.6, 0.68)
	var green := Color(0.2, 1, 0.45)
	box(result, Vector3(0.4, 0.04, 0.4), Vector3(0, -1.28, 0), shell)
	box(result, Vector3(0.06, 1.1, 0.06), Vector3(0, -0.72, 0), shell)
	box(result, Vector3(0.62, 0.45, 0.14), Vector3.ZERO, shell)
	box(result, Vector3(0.54, 0.37, 0.01), Vector3(0, 0, 0.075), Color(0.01, 0.04, 0.03))
	var beat := [Vector2(-0.25, 0), Vector2(-0.12, 0), Vector2(-0.08, 0.04), Vector2(-0.04, -0.06), Vector2(0, 0.13),
			Vector2(0.04, -0.09), Vector2(0.08, 0), Vector2(0.25, 0)]
	for i in beat.size() - 1:
		var from: Vector2 = beat[i]
		var to: Vector2 = beat[i + 1]
		var middle := (from + to) / 2.0
		box(result, Vector3(from.distance_to(to) + 0.008, 0.012, 0.005), Vector3(middle.x, middle.y, 0.084),
				green, 2.0, rad_to_deg((to - from).angle()))
	box(result, Vector3(0.04, 0.04, 0.005), Vector3(-0.22, 0.13, 0.084), Color(1, 0.2, 0.55), 2.0, 45.0)
	return result


## A Helix camera hanging from the ceiling, looking down and forward, with a white lens.
static func ceiling_camera() -> Node3D:
	var result := Node3D.new()
	var shell := Color(0.14, 0.15, 0.18)
	box(result, Vector3(0.08, 0.5, 0.08), Vector3(0, 0.3, 0), shell)
	var head := Node3D.new()
	head.rotation.x = deg_to_rad(25.0)
	result.add_child(head)
	box(head, Vector3(0.34, 0.24, 0.45), Vector3.ZERO, shell)
	box(head, Vector3(0.36, 0.04, 0.5), Vector3(0, 0.13, 0.02), Color(1, 0.2, 0.55), 1.0)
	var lens := PROPS.add_cylinder(head, 0.09, 0.08, Vector3(0, 0, 0.25), Color(0.02, 0.02, 0.03))
	lens.rotation.x = PI / 2
	var light := PROPS.add_cylinder(head, 0.045, 0.02, Vector3(0, 0, 0.3), Color(1, 1, 1), 3.0)
	light.rotation.x = PI / 2
	return result


## The circuit drawn on a lit board: the track, the start line and the boost pads.
static func track_map() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(1.6, 0.95, 0.04), Vector3.ZERO, Color(0.02, 0.05, 0.12))
	var loop := [Vector2(-0.6, -0.3), Vector2(0.45, -0.3), Vector2(0.64, -0.16), Vector2(0.62, 0.06), Vector2(0.3, 0.02),
			Vector2(0.14, 0.14), Vector2(0.28, 0.3), Vector2(-0.1, 0.32), Vector2(-0.3, 0.12), Vector2(-0.58, 0.26), Vector2(-0.68, -0.04)]
	for i in loop.size():
		var from: Vector2 = loop[i]
		var to: Vector2 = loop[(i + 1) % loop.size()]
		var middle := (from + to) / 2.0
		box(result, Vector3(from.distance_to(to) + 0.03, 0.035, 0.01), Vector3(middle.x, middle.y, 0.026),
				Color(0.9, 0.93, 1), 1.0, rad_to_deg((to - from).angle()))
	for x: float in [-0.25, -0.15, 0.2]:
		box(result, Vector3(0.05, 0.035, 0.01), Vector3(x, -0.3, 0.033), Color(0, 0.9, 1), 3.0)
	box(result, Vector3(0.025, 0.12, 0.01), Vector3(-0.45, -0.3, 0.035), Color(1, 0.2, 0.3), 3.0)
	var title := PROPS.floating_text("KETTLE CIRCUIT", Color(0.6, 0.9, 1), 0.0016)
	title.position = Vector3(0, 0.41, 0.03)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	result.add_child(title)
	return result


## The statue's stone. Kept for good: freed along with the statue, it went before the
## figure's meshes did, and the engine printed errors on leaving the cemetery.
static var stone: StandardMaterial3D


## A stone alchemist on a plinth, holding a crucible, with a sigil chalked on the base.
static func statue() -> Node3D:
	var result := Node3D.new()
	if not stone:
		stone = StandardMaterial3D.new()
		stone.albedo_color = Color(0.3, 0.33, 0.3)
		stone.roughness = 0.9
	var plinth := box(result, Vector3(1.0, 0.8, 1.0), Vector3(0, 0.4, 0), Color.WHITE)
	plinth.material_override = stone
	var figure: Person = PERSON.instantiate()
	figure.position.y = 0.8
	figure.rotation.y = PI
	figure.idle_animation = "Idle_Lantern"
	figure.ready.connect(func() -> void:
		for mesh: MeshInstance3D in figure.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = stone
			for surface in mesh.mesh.get_surface_count():
				mesh.set_surface_override_material(surface, stone)
		for player: AnimationPlayer in figure.find_children("*", "AnimationPlayer", true, false):
			player.speed_scale = 0.0)
	result.add_child(figure)
	var bowl := PROPS.add_cylinder(result, 0.11, 0.12, Vector3(-0.27, 2.24, 0.34), Color.WHITE)
	bowl.material_override = stone
	var chalk := PROPS.sigil(0.24, Color(0.9, 0.93, 0.9))
	chalk.position = Vector3(0, 0.42, 0.52)
	result.add_child(chalk)
	return result


## A service lift: a steel shaft with two closed doors, a floor light above and a keypad.
static func lift_door() -> Node3D:
	var result := Node3D.new()
	var shaft := Color(0.45, 0.47, 0.52)
	var steel := Color(0.6, 0.63, 0.68)
	var dark := Color(0.08, 0.09, 0.11)
	box(result, Vector3(2.8, 6.0, 0.5), Vector3(0, 3.0, -0.25), shaft)
	box(result, Vector3(2.0, 2.65, 0.04), Vector3(0, 1.32, 0.02), dark)
	for side: float in [-1.0, 1.0]:
		box(result, Vector3(0.9, 2.5, 0.04), Vector3(side * 0.46, 1.25, 0.04), steel)
		box(result, Vector3(0.03, 2.3, 0.01), Vector3(side * 0.12, 1.25, 0.065), dark)
	box(result, Vector3(0.7, 0.22, 0.04), Vector3(0, 2.88, 0.02), dark)
	for x: float in [-0.18, 0.0, 0.18]:
		box(result, Vector3(0.1, 0.1, 0.02), Vector3(x, 2.88, 0.045), Color(0, 0.9, 1), 2.0, 45.0)
	box(result, Vector3(0.18, 0.28, 0.04), Vector3(1.18, 1.3, 0.03), dark)
	box(result, Vector3(0.08, 0.05, 0.02), Vector3(1.18, 1.38, 0.06), Color(0.2, 1, 0.45), 2.0)
	return result


## An open cage lift, its front towards -Z: yellow posts, mesh sides, a lamp in the roof
## and the cables running up.
static func freight_lift() -> Node3D:
	var result := Node3D.new()
	var yellow := Color(0.85, 0.62, 0.1)
	var steel := Color(0.3, 0.31, 0.34)
	for x: float in [-1.5, 1.5]:
		for z: float in [-1.4, 1.4]:
			box(result, Vector3(0.14, 3.2, 0.14), Vector3(x, 1.6, z), yellow, 0.25)
		for y: float in [1.1, 2.1]:
			box(result, Vector3(0.06, 0.06, 2.8), Vector3(x, y, 0), steel)
		for i in 7:
			box(result, Vector3(0.03, 3.2, 0.03), Vector3(x, 1.6, -1.05 + i * 0.35), steel)
		box(result, Vector3(0.14, 0.18, 2.9), Vector3(x, 3.2, 0), yellow, 0.25)
		box(result, Vector3(0.04, 8.0, 0.04), Vector3(x * 0.6, 7.3, 0), steel)
	for z: float in [-1.4, 1.4]:
		box(result, Vector3(3.14, 0.18, 0.14), Vector3(0, 3.2, z), yellow, 0.25)
	for i in 8:
		box(result, Vector3(0.03, 3.2, 0.03), Vector3(-1.23 + i * 0.35, 1.6, 1.4), steel)
	# Black and yellow along the front edge.
	for i in 12:
		box(result, Vector3(0.25, 0.02, 0.2), Vector3(-1.375 + i * 0.25, 0.04, -1.4), yellow if i % 2 == 0 else Color(0.04, 0.04, 0.04))
	box(result, Vector3(0.5, 0.08, 0.5), Vector3(0, 3.18, 0), Color(1, 0.85, 0.55), 2.5)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 2.8, 0)
	lamp.light_color = Color(1, 0.85, 0.55)
	lamp.omni_range = 4.0
	result.add_child(lamp)
	return result


## The way up out of a drain, 3.6 high: rungs on two rails, and daylight through a barred
## grate in the roof.
static func drain_grate() -> Node3D:
	var result := Node3D.new()
	var iron := Color(0.12, 0.13, 0.15)
	box(result, Vector3(1.7, 0.04, 1.7), Vector3(0, 3.58, 0), Color(0.6, 0.85, 1), 2.5)
	for i in 6:
		box(result, Vector3(0.1, 0.1, 1.8), Vector3(-0.75 + i * 0.3, 3.52, 0), iron)
	for side: float in [-0.9, 0.9]:
		box(result, Vector3(0.16, 0.16, 1.96), Vector3(side, 3.5, 0), iron)
		box(result, Vector3(1.96, 0.16, 0.16), Vector3(0, 3.5, side), iron)
	for x: float in [-0.3, 0.3]:
		box(result, Vector3(0.07, 3.5, 0.07), Vector3(x, 1.75, -0.8), Color(0.55, 0.5, 0.42))
	for i in 9:
		box(result, Vector3(0.6, 0.05, 0.05), Vector3(0, 0.35 + i * 0.36, -0.8), Color(0.55, 0.5, 0.42))
	var daylight := OmniLight3D.new()
	daylight.position = Vector3(0, 2.8, 0)
	daylight.light_color = Color(0.75, 0.9, 1)
	daylight.light_energy = 3.0
	daylight.omni_range = 5.0
	result.add_child(daylight)
	return result


## The same grate seen from the street above: a dark shaft behind iron bars.
static func floor_grate() -> Node3D:
	var result := Node3D.new()
	var iron := Color(0.2, 0.22, 0.25)
	box(result, Vector3(2.4, 0.03, 2.4), Vector3(0, 0.015, 0), Color(0.02, 0.02, 0.03))
	for i in 7:
		box(result, Vector3(0.12, 0.05, 2.4), Vector3(-0.9 + i * 0.3, 0.035, 0), iron)
	for side: float in [-1.2, 1.2]:
		box(result, Vector3(0.2, 0.06, 2.6), Vector3(side, 0.04, 0), iron)
		box(result, Vector3(2.6, 0.06, 0.2), Vector3(0, 0.04, side), iron)
	return result


## A wall calendar with the Qualifier circled and the rent in red.
static func calendar() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(0.6, 0.7, 0.02), Vector3.ZERO, PAPER)
	box(result, Vector3(0.6, 0.14, 0.01), Vector3(0, 0.28, 0.012), Color(0.75, 0.1, 0.12))
	for column in 7:
		for row in 5:
			box(result, Vector3(0.055, 0.06, 0.004), Vector3(-0.23 + column * 0.077, 0.13 - row * 0.09, 0.012), Color(0.55, 0.55, 0.58))
	for i in 4:
		var circle := MeshInstance3D.new()
		circle.mesh = TorusMesh.new()
		circle.mesh.inner_radius = 0.032
		circle.mesh.outer_radius = 0.044
		circle.mesh.material = PROPS.material(Color(0.9, 0.05, 0.05), 0.4)
		circle.position = Vector3(-0.23 + [2, 3, 5, 6][i] * 0.077, -0.14 + (i % 2) * 0.012, 0.02)
		circle.rotation.x = PI / 2
		result.add_child(circle)
	return result


## The harbor fair photo in its frame: a tall figure, a taller one and a small one by a go-kart.
static func photo() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(0.42, 0.32, 0.02), Vector3.ZERO, Color(0.25, 0.15, 0.08))
	box(result, Vector3(0.36, 0.26, 0.01), Vector3(0, 0, 0.012), Color(0.55, 0.75, 0.95), 0.3)
	box(result, Vector3(0.36, 0.08, 0.004), Vector3(0, -0.09, 0.019), Color(0.45, 0.35, 0.25), 0.2)
	var people := [[-0.1, 0.13, Color(0.0, 0.7, 0.8)], [-0.02, 0.15, Color(0.3, 0.8, 0.15)], [0.08, 0.08, Color(1, 0.35, 0.6)]]
	for person: Array in people:
		var tall: float = person[1]
		box(result, Vector3(0.045, tall, 0.004), Vector3(person[0], -0.09 + tall / 2.0, 0.023), person[2], 0.2)
		box(result, Vector3(0.038, 0.038, 0.004), Vector3(person[0], -0.07 + tall, 0.023), Color(0.6, 0.42, 0.3), 0.2)
	box(result, Vector3(0.09, 0.035, 0.004), Vector3(0.1, -0.08, 0.028), Color(0.85, 0.15, 0.1), 0.3)
	return result


## Rook's broom on a drill motor, for the suit test. "Arm" is the part that swings.
static func broom_drill() -> Node3D:
	var result := Node3D.new()
	var iron := Color(0.2, 0.2, 0.23)
	box(result, Vector3(0.6, 0.08, 0.6), Vector3(0, 0.04, 0), iron)
	box(result, Vector3(0.1, 1.2, 0.1), Vector3(0, 0.66, 0), iron)
	box(result, Vector3(0.22, 0.2, 0.34), Vector3(0, 1.34, 0), Color(0.95, 0.65, 0.05))
	var arm := Node3D.new()
	arm.name = "Arm"
	arm.position.y = 1.5
	result.add_child(arm)
	box(arm, Vector3(0.05, 0.05, 1.5), Vector3(0, 0, 0.75), Color(0.6, 0.4, 0.2))
	box(arm, Vector3(0.55, 0.1, 0.14), Vector3(0, 0, 1.52), Color(0.75, 0.15, 0.1))
	box(arm, Vector3(0.52, 0.22, 0.1), Vector3(0, -0.15, 1.52), Color(0.85, 0.7, 0.35))
	return result


## A market trader's back shelves, full of parts in boxes.
static func shelves() -> Node3D:
	var result := Node3D.new()
	var wood := Color(0.36, 0.24, 0.14)
	for x: float in [-1.6, 0.0, 1.6]:
		box(result, Vector3(0.1, 2.6, 0.5), Vector3(x, 1.3, 0), wood)
	var goods := [Color(0.75, 0.55, 0.2), Color(0.5, 0.55, 0.62), Color(0.15, 0.55, 0.6), Color(0.65, 0.18, 0.2)]
	for row in 4:
		box(result, Vector3(3.3, 0.06, 0.55), Vector3(0, 0.25 + row * 0.72, 0), wood)
		for i in 7:
			var tall := 0.18 + ((i * 3 + row) % 4) * 0.09
			box(result, Vector3(0.3, tall, 0.3), Vector3(-1.35 + i * 0.45, 0.28 + row * 0.72 + tall / 2.0, 0.05), goods[(i + row * 2) % goods.size()], 0.1)
	return result


## Old Foundry brass pipes up the wall, their Guild sigils still glowing.
static func guild_pipes() -> Node3D:
	var result := Node3D.new()
	var brass := Color(0.72, 0.52, 0.2)
	for x: float in [-0.7, 0.0, 0.7]:
		PROPS.add_cylinder(result, 0.16, 3.6, Vector3(x, 1.8, 0), brass)
		for y: float in [0.5, 1.9, 3.2]:
			PROPS.add_cylinder(result, 0.21, 0.12, Vector3(x, y, 0), brass.darkened(0.35))
	var across := PROPS.add_cylinder(result, 0.11, 1.8, Vector3(0, 2.6, 0.12), brass)
	across.rotation.z = PI / 2
	for x: float in [-0.35, 0.35]:
		var sigil := PROPS.sigil(0.17, Color(1, 0.7, 0.2))
		sigil.position = Vector3(x, 1.4, 0.18)
		result.add_child(sigil)
	return result


## A bin of second-hand Helix arms, their red lights still blinking.
static func implant_bin() -> Node3D:
	var result := Node3D.new()
	var steel := Color(0.3, 0.32, 0.36)
	box(result, Vector3(0.9, 0.6, 0.6), Vector3(0, 0.3, 0), steel)
	box(result, Vector3(0.95, 0.08, 0.65), Vector3(0, 0.62, 0), steel.darkened(0.3))
	for i in 5:
		var arm := Node3D.new()
		arm.position = Vector3(-0.3 + i * 0.15, 0.7, (i % 2) * 0.2 - 0.1)
		arm.rotation = Vector3(0.3 * (i % 3) - 0.3, i * 0.7, 0.35 * (i - 2))
		result.add_child(arm)
		box(arm, Vector3(0.1, 0.4, 0.1), Vector3(0, 0.15, 0), Color(0.82, 0.84, 0.9))
		box(arm, Vector3(0.12, 0.05, 0.12), Vector3(0, 0.36, 0), Color(0.12, 0.12, 0.14))
		box(arm, Vector3(0.09, 0.18, 0.09), Vector3(0, 0.47, 0), Color(0.7, 0.72, 0.8))
		for finger: float in [-0.03, 0.0, 0.03]:
			box(arm, Vector3(0.018, 0.1, 0.02), Vector3(finger, 0.61, 0), Color(0.25, 0.26, 0.3))
		box(arm, Vector3(0.03, 0.03, 0.01), Vector3(0, 0.2, 0.056), Color(1, 0.05, 0.05), 4.0)
	var lamp := PROPS.point_light(Color(1, 0.85, 0.8), 0.8, 2.5)
	lamp.position = Vector3(0, 1.5, 0.5)
	result.add_child(lamp)
	return result


## An arrow chalked on the wall, with a skull someone added.
static func chalk_arrow() -> Node3D:
	var result := Node3D.new()
	var chalk := Color(0.92, 0.93, 0.88)
	box(result, Vector3(1.1, 0.06, 0.01), Vector3.ZERO, chalk, 0.5)
	box(result, Vector3(0.42, 0.06, 0.01), Vector3(0.43, 0.13, 0), chalk, 0.5, -40.0)
	box(result, Vector3(0.42, 0.06, 0.01), Vector3(0.43, -0.13, 0), chalk, 0.5, 40.0)
	box(result, Vector3(0.3, 0.26, 0.01), Vector3(-0.2, 0.42, 0), chalk, 0.5)
	box(result, Vector3(0.18, 0.1, 0.01), Vector3(-0.2, 0.25, 0), chalk, 0.5)
	for x: float in [-0.27, -0.13]:
		box(result, Vector3(0.08, 0.08, 0.01), Vector3(x, 0.43, 0.01), Color(0.08, 0.06, 0.05))
	for x: float in [-0.24, -0.2, -0.16]:
		box(result, Vector3(0.012, 0.08, 0.01), Vector3(x, 0.24, 0.01), Color(0.08, 0.06, 0.05))
	return result


## A noodle stall in a rowing boat, floating in a puddle.
static func noodle_boat() -> Node3D:
	var result := Node3D.new()
	var wood := Color(0.5, 0.3, 0.15)
	box(result, Vector3(7.0, 0.01, 4.0), Vector3(0, 0.01, 0), Color(0.05, 0.2, 0.28), 0.5)
	box(result, Vector3(2.6, 0.12, 1.1), Vector3(0, 0.1, 0), wood.darkened(0.3))
	for side: float in [-1.0, 1.0]:
		box(result, Vector3(2.6, 0.5, 0.1), Vector3(0, 0.38, side * 0.6), wood)
		box(result, Vector3(2.6, 0.08, 0.14), Vector3(0, 0.65, side * 0.6), Color(0.8, 0.25, 0.2))
		for end: float in [-1.0, 1.0]:
			var bow := box(result, Vector3(0.95, 0.55, 0.1), Vector3(end * 1.63, 0.42, side * 0.31), wood)
			bow.rotation.y = side * end * 0.68
	for x: float in [-1.1, 1.1]:
		box(result, Vector3(0.08, 1.8, 0.08), Vector3(x, 1.1, 0), wood)
	box(result, Vector3(2.7, 0.07, 1.5), Vector3(0, 2.0, 0), Color(0.75, 0.18, 0.18))
	var pot := Vector3(0.55, 0.75, 0.2)
	PROPS.add_cylinder(result, 0.28, 0.4, pot, Color(0.6, 0.62, 0.66))
	PROPS.add_puffs(result, pot + Vector3(0, 0.3, 0), Vector3(0.08, 0.02, 0.08), 6, PROPS.puff(Color(0.8, 0.8, 0.85), 0.0),
			0.14, 0.18, 2.0, Color(1, 1, 1, 0.3))
	for x: float in [-0.75, -0.4, -0.05]:
		PROPS.add_cylinder(result, 0.12, 0.09, Vector3(x, 0.74, 0.55), Color(0.92, 0.9, 0.82))
	for x: float in [-0.9, 0.9]:
		PROPS.add_cylinder(result, 0.13, 0.28, Vector3(x, 1.75, 0.7), Color(1, 0.35, 0.2), 3.0, 10)
	return result


## Kade's cash box, bolted to the furnace door, with a lock better than the garage's.
static func cash_box() -> Node3D:
	var result := Node3D.new()
	var steel := Color(0.32, 0.34, 0.4)
	box(result, Vector3(0.5, 0.3, 0.35), Vector3(0, 0.15, 0), steel)
	box(result, Vector3(0.52, 0.04, 0.37), Vector3(0, 0.27, 0), steel.lightened(0.3))
	for x: float in [-0.2, 0.2]:
		for y: float in [0.06, 0.22]:
			PROPS.add_cylinder(result, 0.022, 0.02, Vector3(x, y, 0.18), Color(0.8, 0.65, 0.3)).rotation.x = PI / 2
	PROPS.add_cylinder(result, 0.07, 0.05, Vector3(0, 0.14, 0.19), Color(0.85, 0.7, 0.3), 0.3).rotation.x = PI / 2
	box(result, Vector3(0.02, 0.05, 0.01), Vector3(0, 0.14, 0.22), Color(0.05, 0.05, 0.05))
	return result


## A flight of stairs going up and away towards -Z, with a lit rail.
static func stairs() -> Node3D:
	var result := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(2.4, 1.6, 2.4)
	shape.position = Vector3(0, 0.8, -1.05)
	result.add_child(shape)
	var stone := Color(0.45, 0.42, 0.4)
	for i in 8:
		box(result, Vector3(2.4, 0.22 * (i + 1), 0.3), Vector3(0, 0.11 * (i + 1), -i * 0.3), stone)
		box(result, Vector3(2.4, 0.03, 0.03), Vector3(0, 0.22 * (i + 1), 0.16 - i * 0.3), Color(1, 0.75, 0.3), 2.0)
	for x: float in [-1.25, 1.25]:
		var rail := box(result, Vector3(0.06, 0.06, 2.9), Vector3(x, 1.85, -1.05), Color(0, 0.85, 1), 2.0)
		rail.rotation.x = atan2(0.22, 0.3)
	return result


## Aegis's wanted board: rows of faces, each on its own sheet.
static func wanted_board() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(2.2, 1.35, 0.04), Vector3.ZERO, Color(0.3, 0.2, 0.12))
	var skins := [Color(0.85, 0.65, 0.5), Color(0.6, 0.42, 0.3), Color(0.4, 0.27, 0.2)]
	for i in 8:
		var at := Vector3(-0.78 + (i % 4) * 0.52, 0.24 - (i / 4) * 0.58, 0.03)
		box(result, Vector3(0.4, 0.5, 0.01), at, PAPER)
		box(result, Vector3(0.26, 0.11, 0.008), at + Vector3(0, -0.07, 0.01), Color(0.2, 0.22, 0.3))
		box(result, Vector3(0.14, 0.18, 0.008), at + Vector3(0, 0.07, 0.012), skins[i % 3])
		box(result, Vector3(0.16, 0.05, 0.008), at + Vector3(0, 0.17, 0.016), Color(0.08, 0.06, 0.05))
		for x: float in [-0.035, 0.035]:
			box(result, Vector3(0.022, 0.015, 0.004), at + Vector3(x, 0.09, 0.02), Color(0.05, 0.05, 0.05))
		box(result, Vector3(0.3, 0.035, 0.008), at + Vector3(0, -0.19, 0.012), Color(0.7, 0.08, 0.08))
	return result


## A Helix coffee machine on a cabinet, with a cup under the spout.
static func coffee_machine() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(0.7, 0.8, 0.55), Vector3(0, 0.4, 0), Color(0.3, 0.32, 0.36))
	box(result, Vector3(0.5, 0.62, 0.2), Vector3(0, 1.11, -0.14), Color(0.88, 0.89, 0.93))
	box(result, Vector3(0.5, 0.18, 0.42), Vector3(0, 1.33, -0.03), Color(0.88, 0.89, 0.93))
	box(result, Vector3(0.36, 0.03, 0.3), Vector3(0, 0.815, 0.06), Color(0.1, 0.1, 0.12))
	box(result, Vector3(0.06, 0.1, 0.06), Vector3(0, 1.2, 0.08), Color(0.12, 0.12, 0.14))
	PROPS.add_cylinder(result, 0.06, 0.12, Vector3(0, 0.89, 0.08), Color(0.95, 0.95, 0.95))
	box(result, Vector3(0.4, 0.09, 0.01), Vector3(0, 1.34, 0.185), Color(1, 0.16, 0.54), 1.5)
	var label := PROPS.floating_text("HELIX", Color.WHITE, 0.0012)
	label.position = Vector3(0, 1.34, 0.195)
	result.add_child(label)
	return result


## A see-through screen across a counter, "size" wide, high and thick.
static func glass(info: Dictionary) -> Node3D:
	var result := Node3D.new()
	var size := Vector3(info.size[0], info.size[1], info.size[2])
	var pane := StandardMaterial3D.new()
	pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pane.albedo_color = Color(0.6, 0.8, 1.0, 0.12)
	pane.roughness = 0.05
	PROPS.add_shape(result, size, Vector3.ZERO, pane)
	for y: float in [-0.5, 0.5]:
		box(result, Vector3(size.x, 0.05, 0.06), Vector3(0, y * size.y, 0), Color(0.3, 0.32, 0.36))
	for x: float in [-0.5, -0.17, 0.17, 0.5]:
		box(result, Vector3(0.05, size.y, 0.06), Vector3(x * size.x, 0, 0), Color(0.3, 0.32, 0.36))
	return result


## Two shelves of stoppered jars, each with a paper label, one scraped off.
static func jars() -> Node3D:
	var result := Node3D.new()
	var contents := [Color(1, 0.4, 0.1), Color(0.35, 0.75, 1), Color(1, 0.85, 0.2), Color(0.55, 0.55, 0.6)]
	for row in 2:
		box(result, Vector3(5.6, 0.05, 0.3), Vector3(0, row * 0.55 - 0.03, 0), Color(0.3, 0.2, 0.12))
		for i in 11:
			var at := Vector3(-2.5 + i * 0.5, row * 0.55, 0)
			PROPS.add_cylinder(result, 0.11, 0.25, at + Vector3(0, 0.125, 0), contents[(i + row) % 4], 0.7, 12)
			PROPS.add_cylinder(result, 0.07, 0.07, at + Vector3(0, 0.28, 0), Color(0.45, 0.3, 0.15), 0.0, 12)
			if not (row == 1 and i == 6):
				box(result, Vector3(0.14, 0.09, 0.01), at + Vector3(0, 0.12, 0.112), PAPER, 0.2)
	return result


## A sheet of sketched rings, one inside another, the outermost rubbed out until it tore.
static func ring_sketch() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(0.85, 0.006, 0.75), Vector3.ZERO, PAPER, 0.15)
	for i in 5:
		var ring := MeshInstance3D.new()
		ring.mesh = TorusMesh.new()
		ring.mesh.inner_radius = 0.05 + i * 0.06
		ring.mesh.outer_radius = ring.mesh.inner_radius + 0.009
		ring.mesh.material = PROPS.material(Color(0.2, 0.15, 0.12) if i < 4 else Color(0.62, 0.55, 0.48))
		ring.position.y = 0.006
		ring.scale.y = 0.3
		result.add_child(ring)
		for mark in i * 3:
			var angle := TAU * mark / maxf(i * 3.0, 1.0)
			if i < 4:
				box(result, Vector3(0.018, 0.004, 0.018), Vector3(cos(angle), 0, sin(angle)) * (0.08 + i * 0.06 - 0.03) + Vector3(0, 0.007, 0), Color(0.2, 0.15, 0.12))
	box(result, Vector3(0.2, 0.005, 0.12), Vector3(0.27, 0.006, 0.22), Color(0.32, 0.22, 0.14))
	return result


## A framed photo lying on its face: the backing board and its stand.
static func face_down_photo() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(0.3, 0.025, 0.24), Vector3.ZERO, Color(0.55, 0.38, 0.18))
	box(result, Vector3(0.24, 0.006, 0.18), Vector3(0, 0.016, 0), Color(0.16, 0.13, 0.1))
	box(result, Vector3(0.05, 0.012, 0.14), Vector3(0, 0.025, 0.02), Color(0.45, 0.32, 0.18))
	return result


## A pit workbench with tools on it, and a small scanner light blinking underneath.
static func workbench() -> Node3D:
	var result := Node3D.new()
	var steel := Color(0.45, 0.48, 0.55)
	box(result, Vector3(0.9, 0.08, 1.7), Vector3(0, 0.9, 0), steel)
	box(result, Vector3(0.7, 0.04, 1.5), Vector3(0, 0.3, 0), steel.darkened(0.4))
	for x: float in [-0.38, 0.38]:
		for z: float in [-0.78, 0.78]:
			box(result, Vector3(0.07, 0.9, 0.07), Vector3(x, 0.45, z), steel.darkened(0.25))
	box(result, Vector3(0.3, 0.16, 0.45), Vector3(-0.15, 1.02, -0.45), Color(0.75, 0.1, 0.1))
	for i in 4:
		box(result, Vector3(0.3, 0.035, 0.05), Vector3(0.1, 0.96, 0.05 + i * 0.16), Color(0.75, 0.78, 0.85), 0.2)
	PROPS.add_cylinder(result, 0.1, 0.22, Vector3(0.15, 1.05, -0.45), Color(0.95, 0.75, 0.1))
	PROPS.add_cylinder(result, 0.06, 0.03, Vector3(0.2, 0.86, 0.6), Color(0.1, 0.1, 0.12))
	box(result, Vector3(0.025, 0.025, 0.025), Vector3(0.45, 0.85, 0.6), Color(1, 0.05, 0.2), 5.0)
	var lamp := PROPS.point_light(Color(0.9, 0.95, 1), 1.2, 3.0)
	lamp.position = Vector3(0.6, 1.8, 0)
	result.add_child(lamp)
	return result


## The mag-rail's sliding doors, lit, with the line's name over them.
static func station_door() -> Node3D:
	# Solid, so the camera stays on the near side of it.
	var result := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(2.5, 2.9, 0.2)
	shape.position.y = 1.45
	result.add_child(shape)
	var steel := Color(0.3, 0.34, 0.42)
	var cyan := Color(0, 0.85, 1)
	for x: float in [-0.56, 0.56]:
		box(result, Vector3(1.1, 2.4, 0.1), Vector3(x, 1.2, 0), steel)
		box(result, Vector3(0.6, 0.9, 0.02), Vector3(x, 1.55, 0.06), Color(0.6, 0.85, 1), 0.8)
	box(result, Vector3(0.04, 2.4, 0.12), Vector3(0, 1.2, 0), cyan, 2.0)
	for x: float in [-1.18, 1.18]:
		box(result, Vector3(0.1, 2.5, 0.2), Vector3(x, 1.25, 0), cyan, 1.5)
	box(result, Vector3(2.46, 0.42, 0.14), Vector3(0, 2.66, 0), Color(0.03, 0.04, 0.08))
	var label := PROPS.floating_text("MAG-RAIL", Color(1, 0.8, 0.2), 0.004)
	label.position = Vector3(0, 2.66, 0.09)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	result.add_child(label)
	return result


## A solid block, so that the player cannot walk through a big model.
static func add_solid(parent: Node3D, size: Vector3, at: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	body.position = at
	parent.add_child(body)


## A brass bell as tall as Jax, sunk in rubble, with a crack down its side.
static func bell() -> Node3D:
	var result := Node3D.new()
	var brass := Color(0.75, 0.55, 0.2)
	PROPS.add_cone(result, 1.2, 0.75, 1.3, Vector3(0, 0.65, 0), brass, 0.0, 24)
	PROPS.add_cone(result, 0.75, 0.35, 0.45, Vector3(0, 1.52, 0), brass, 0.0, 24)
	PROPS.add_cylinder(result, 1.3, 0.14, Vector3(0, 0.22, 0), brass.darkened(0.25), 0.0, 24)
	PROPS.add_cylinder(result, 1.0, 0.08, Vector3(0, 0.75, 0), brass.darkened(0.3), 0.0, 24)
	PROPS.add_cylinder(result, 0.16, 0.4, Vector3(0, 1.9, 0), brass.darkened(0.35))
	for i in 5:
		box(result, Vector3(0.06, 0.3, 0.06), Vector3(0.08 if i % 2 else -0.08, 0.35 + i * 0.25, 1.17 - i * 0.09), Color(0.05, 0.03, 0.02), 0.0, -30.0 if i % 2 else 30.0)
	for i in 9:
		var angle := TAU * i / 9.0
		box(result, Vector3(0.45, 0.25, 0.4), Vector3(cos(angle) * 1.45, 0.1, sin(angle) * 1.45), Color(0.22, 0.17, 0.12), 0.0, i * 17.0)
	add_solid(result, Vector3(2.2, 2.0, 2.2), Vector3(0, 1.0, 0))
	return result


## A brass plate on the wall with handprints burned into it, some of them small.
static func handprints() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(5.0, 2.4, 0.04), Vector3.ZERO, Color(0.62, 0.45, 0.18))
	var soot := Color(0.08, 0.04, 0.02)
	for print_at: Array in [[-1.9, 0.3, 1.0, 14], [-1.2, -0.2, 0.6, -20], [-0.55, 0.45, 1.1, -8], [0.0, -0.45, 0.6, 25],
			[0.55, 0.15, 1.0, 10], [1.2, -0.35, 0.65, -15], [1.8, 0.35, 0.9, -25]]:
		var hand := Node3D.new()
		hand.position = Vector3(print_at[0], print_at[1], 0.03)
		hand.scale = Vector3.ONE * print_at[2] * 1.4
		hand.rotation.z = deg_to_rad(print_at[3])
		result.add_child(hand)
		box(hand, Vector3(0.17, 0.18, 0.01), Vector3.ZERO, soot)
		for finger in 4:
			box(hand, Vector3(0.036, 0.16 - absf(finger - 1.5) * 0.02, 0.01), Vector3((finger - 1.5) * 0.045, 0.17, 0), soot, 0.0, (1.5 - finger) * 7.0)
		box(hand, Vector3(0.045, 0.12, 0.01), Vector3(0.12, 0.01, 0), soot, 0.0, -50.0)
	var lamp := PROPS.point_light(Color(1, 0.8, 0.5), 0.8, 4.0)
	lamp.position = Vector3(0, 1.3, 1.4)
	result.add_child(lamp)
	return result


## A waist-high stone carrying a disc with a glowing Guild sigil: a ring, and strokes in it.
static func sigil_stone() -> Node3D:
	var result := Node3D.new()
	var stone := Color(0.16, 0.13, 0.11)
	box(result, Vector3(0.4, 0.9, 0.3), Vector3(0, 0.45, -0.1), stone)
	var disc := PROPS.add_cylinder(result, 0.55, 0.12, Vector3(0, 1.35, -0.08), stone, 0.0, 32)
	disc.rotation.x = PI / 2.0
	var gold := Color(1, 0.62, 0.15)
	for radius: float in [0.46, 0.22]:
		var ring := MeshInstance3D.new()
		ring.mesh = TorusMesh.new()
		ring.mesh.inner_radius = radius - 0.03
		ring.mesh.outer_radius = radius
		ring.mesh.material = PROPS.material(gold, 2.0)
		ring.rotation.x = PI / 2.0
		ring.position = Vector3(0, 1.35, 0)
		result.add_child(ring)
	for i in 3:
		box(result, Vector3(0.035, 0.9, 0.02), Vector3(0, 1.35, 0.0), gold, 2.0, i * 60.0)
	add_solid(result, Vector3(0.5, 1.8, 0.3), Vector3(0, 0.9, -0.1))
	return result


## Two shelves of beaten robots' heads, each with a pair of dead eyes. One still blinks.
static func robot_heads() -> Node3D:
	var result := Node3D.new()
	var paints := [Color(0.55, 0.58, 0.62), Color(0.7, 0.25, 0.15), Color(0.2, 0.45, 0.6), Color(0.75, 0.6, 0.15), Color(0.35, 0.5, 0.3)]
	for row in 2:
		box(result, Vector3(8.8, 0.08, 0.7), Vector3(0, row * 1.0 - 0.04, 0), Color(0.3, 0.2, 0.12))
		for i in 8:
			var paint: Color = paints[(i * 3 + row) % paints.size()]
			var at := Vector3(-3.85 + i * 1.1, row * 1.0, 0)
			var round := (i + row) % 3 == 0
			if round:
				PROPS.add_cylinder(result, 0.3, 0.55, at + Vector3(0, 0.28, 0), paint)
			else:
				box(result, Vector3(0.6, 0.5, 0.45), at + Vector3(0, 0.25, 0), paint)
			box(result, Vector3(0.44, 0.14, 0.02), at + Vector3(0, 0.3, 0.31 if round else 0.23), Color(0.03, 0.03, 0.04))
			for eye: float in [-0.1, 0.1]:
				var lit := row == 0 and i == 6
				var look := box(result, Vector3(0.08, 0.06, 0.02), at + Vector3(eye, 0.3, 0.33 if round else 0.25), Color(1, 0.1, 0.3) if lit else Color(0.3, 0.3, 0.32), 4.0 if lit else 0.0)
				if lit:
					var blink := Timer.new()
					blink.wait_time = 0.7
					blink.autostart = true
					blink.timeout.connect(func() -> void: look.visible = not look.visible)
					look.add_child(blink)
			PROPS.add_cylinder(result, 0.015, 0.2, at + Vector3(0.2, 0.62 if not round else 0.65, 0), Color(0.2, 0.2, 0.22))
	return result


## A builder's bench with a half-built fighting robot lying open on it.
static func robot_bench() -> Node3D:
	var result := Node3D.new()
	var steel := Color(0.55, 0.57, 0.62)
	box(result, Vector3(1.4, 0.95, 2.0), Vector3(0, 0.475, 0), Color(0.36, 0.26, 0.17))
	box(result, Vector3(0.6, 0.4, 0.7), Vector3(0, 1.17, -0.15), Color(0.7, 0.25, 0.15))
	box(result, Vector3(0.3, 0.12, 0.3), Vector3(0, 1.43, -0.15), Color(0.1, 0.9, 1), 1.5)
	box(result, Vector3(0.36, 0.34, 0.34), Vector3(0.05, 1.14, 0.55), steel)
	for eye: float in [-0.08, 0.08]:
		box(result, Vector3(0.02, 0.07, 0.07), Vector3(0.24, 1.18, 0.55 + eye), Color(1, 0.15, 0.3), 2.0)
	for side: float in [-0.45, 0.45]:
		PROPS.add_cylinder(result, 0.09, 0.55, Vector3(side, 1.05, -0.45), steel).rotation.x = PI / 2.0
		PROPS.add_cylinder(result, 0.12, 0.2, Vector3(side, 1.05, -0.8), Color(0.2, 0.2, 0.22)).rotation.x = PI / 2.0
	add_solid(result, Vector3(1.4, 1.4, 2.0), Vector3(0, 0.7, 0))
	return result


## Bunches of flowers, cards and candles left on the pavement.
static func flower_memorial() -> Node3D:
	var result := Node3D.new()
	var petals := [Color(1, 0.35, 0.5), Color(1, 0.85, 0.2), Color(0.97, 0.97, 0.97), Color(1, 0.5, 0.2), Color(0.75, 0.4, 1)]
	for i in 8:
		var at := Vector3(-1.4 + i * 0.4, 0, -0.35 + (i % 3) * 0.18)
		PROPS.add_cone(result, 0.04, 0.14, 0.3, at + Vector3(0, 0.15, 0), Color(0.2, 0.45, 0.2))
		for j in 5:
			var angle := TAU * j / 5.0
			var bloom := at + Vector3(cos(angle) * 0.1, 0.36 + (j % 2) * 0.05, sin(angle) * 0.1)
			PROPS.add_cylinder(result, 0.07, 0.05, bloom, petals[(i + j / 3) % petals.size()], 0.35, 8)
	for i in 7:
		var at := Vector3(-1.3 + i * 0.43, 0, -0.65)
		PROPS.add_cylinder(result, 0.04, 0.14, at + Vector3(0, 0.07, 0), Color(0.95, 0.92, 0.85))
		PROPS.add_cone(result, 0.025, 0.0, 0.08, at + Vector3(0, 0.19, 0), Color(1, 0.7, 0.2), 4.0, 8)
	for x: float in [-0.85, -0.25, 0.35, 0.95]:
		box(result, Vector3(0.35, 0.45, 0.02), Vector3(x, 0.55, 0.02), PAPER, 0.25, x * 6.0)
		for line in 3:
			box(result, Vector3(0.22, 0.025, 0.01), Vector3(x, 0.65 - line * 0.09, 0.035), Color(0.15, 0.2, 0.45))
	return result


## A Helix road crew's van, seen side on to the road: windows, stripe and wheels.
static func van() -> Node3D:
	var result := Node3D.new()
	var white := Color(0.9, 0.9, 0.93)
	box(result, Vector3(2.2, 1.9, 3.6), Vector3(0, 1.45, -0.8), white)
	box(result, Vector3(2.2, 1.0, 1.6), Vector3(0, 1.0, 1.8), white)
	box(result, Vector3(2.0, 0.8, 0.9), Vector3(0, 1.9, 1.45), Color(0.1, 0.18, 0.28))
	box(result, Vector3(2.25, 0.25, 5.25), Vector3(0, 1.2, 0), Color(1, 0.1, 0.55), 1.5)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.8, 1.8]:
			PROPS.add_cylinder(result, 0.45, 0.3, Vector3(x, 0.45, z), Color(0.04, 0.04, 0.05)).rotation.z = PI / 2.0
		box(result, Vector3(0.3, 0.2, 0.05), Vector3(x * 0.7, 1.0, 2.62), Color(1, 0.95, 0.8), 2.0)
	box(result, Vector3(0.6, 0.18, 0.3), Vector3(0, 2.5, 0.2), Color(1, 0.6, 0.1), 3.0)
	add_solid(result, Vector3(2.2, 2.4, 5.2), Vector3(0, 1.2, 0))
	return result


## An anvil and a hammer, for the top of the forge.
static func anvil() -> Node3D:
	var result := Node3D.new()
	var iron := Color(0.14, 0.14, 0.16)
	box(result, Vector3(0.6, 0.18, 0.4), Vector3(0, 0.09, 0), iron)
	box(result, Vector3(0.32, 0.3, 0.24), Vector3(0, 0.33, 0), iron)
	box(result, Vector3(0.85, 0.22, 0.38), Vector3(0, 0.59, 0), iron)
	PROPS.add_cone(result, 0.11, 0.0, 0.45, Vector3(0.65, 0.59, 0), iron).rotation.z = -PI / 2.0
	box(result, Vector3(0.45, 0.05, 0.05), Vector3(-0.05, 0.73, 0), Color(0.5, 0.3, 0.15))
	box(result, Vector3(0.14, 0.12, 0.22), Vector3(-0.3, 0.76, 0), Color(0.45, 0.45, 0.5))
	return result


## The Pit's chalked list of tonight's bouts.
static func fight_board() -> Node3D:
	var result := Node3D.new()
	box(result, Vector3(2.6, 1.7, 0.08), Vector3.ZERO, Color(0.35, 0.22, 0.12))
	box(result, Vector3(2.4, 1.5, 0.02), Vector3(0, 0, 0.05), Color(0.05, 0.1, 0.09))
	var chalk := Label3D.new()
	chalk.text = "TONIGHT\n\nSCRAPJAW  v  LADY RUST\nTIN SAINT  v  BOLT 9\nOLD KETTLE  v  THE DENTIST\n\nHOUSE TAKES 10%"
	chalk.font_size = 64
	chalk.pixel_size = 0.0022
	chalk.modulate = Color(0.93, 0.93, 0.88)
	chalk.outline_size = 0
	chalk.position.z = 0.07
	result.add_child(chalk)
	var lamp := PROPS.point_light(Color(1, 0.85, 0.6), 1.0, 3.0)
	lamp.position = Vector3(0, 1.1, 1.0)
	result.add_child(lamp)
	return result


## A wide doorway onto a lit lobby, both glass doors swung out and held open with wedges.
static func wedged_doors() -> Node3D:
	var result := Node3D.new()
	var steel := Color(0.3, 0.32, 0.36)
	box(result, Vector3(5.0, 3.0, 0.06), Vector3(0, 1.5, 0), Color(0.75, 0.85, 0.9), 0.35)
	box(result, Vector3(1.8, 1.0, 0.08), Vector3(-1.0, 0.5, 0.02), Color(0.45, 0.5, 0.58))
	for x: float in [-2.55, 2.55]:
		box(result, Vector3(0.14, 3.1, 0.3), Vector3(x, 1.55, 0.1), steel)
	box(result, Vector3(5.25, 0.14, 0.3), Vector3(0, 3.07, 0.1), steel)
	for side: float in [-1.0, 1.0]:
		var door := Node3D.new()
		door.position = Vector3(side * 2.45, 0, 0.15)
		door.rotation.y = deg_to_rad(side * 75.0)
		result.add_child(door)
		box(door, Vector3(2.2, 2.9, 0.03), Vector3(-side * 1.1, 1.45, 0), Color(0.55, 0.8, 0.95, 0.35))
		for y: float in [0.06, 1.1, 2.86]:
			box(door, Vector3(2.2, 0.1, 0.07), Vector3(-side * 1.1, y, 0), steel)
		for x: float in [0.05, 2.15]:
			box(door, Vector3(0.1, 2.9, 0.07), Vector3(-side * x, 1.45, 0), steel)
		box(door, Vector3(0.3, 0.12, 0.3), Vector3(-side * 2.0, 0.06, 0.18), Color(0.95, 0.7, 0.1))
	return result


## A canvas camp bed with a coat thrown over it for a blanket, and a cold cup beside it.
static func camp_bed() -> Node3D:
	var result := Node3D.new()
	var metal := Color(0.5, 0.52, 0.56)
	box(result, Vector3(0.85, 0.08, 1.95), Vector3(0, 0.38, 0), Color(0.3, 0.42, 0.3))
	for x: float in [-0.44, 0.44]:
		box(result, Vector3(0.05, 0.05, 2.0), Vector3(x, 0.4, 0), metal)
		for z: float in [-0.85, 0.85]:
			box(result, Vector3(0.04, 0.4, 0.04), Vector3(x, 0.2, z), metal)
	box(result, Vector3(0.6, 0.12, 0.35), Vector3(0, 0.47, -0.75), Color(0.8, 0.78, 0.7))
	var coat := Color(0.33, 0.14, 0.34)
	box(result, Vector3(0.92, 0.05, 0.95), Vector3(0, 0.45, 0.35), coat)
	box(result, Vector3(0.2, 0.05, 0.75), Vector3(0.52, 0.3, 0.3), coat, 0.0, -70.0)
	box(result, Vector3(0.4, 0.04, 0.2), Vector3(-0.15, 0.49, -0.1), coat.lightened(0.15))
	PROPS.add_cylinder(result, 0.07, 0.14, Vector3(-0.68, 0.07, -0.6), Color(0.9, 0.9, 0.92), 0.15)
	PROPS.add_cylinder(result, 0.055, 0.02, Vector3(-0.68, 0.145, -0.6), Color(0.25, 0.14, 0.06))
	add_solid(result, Vector3(0.9, 0.5, 2.0), Vector3(0, 0.25, 0))
	return result


## A Helix security drone hanging in the air, sweeping a red beam across the water.
static func security_drone() -> Node3D:
	var result := Node3D.new()
	var white := Color(0.75, 0.78, 0.84)
	box(result, Vector3(0.45, 0.16, 0.45), Vector3.ZERO, white)
	box(result, Vector3(0.12, 0.08, 0.05), Vector3(0, -0.02, 0.24), Color(1, 0.05, 0.1), 5.0)
	for x: float in [-0.36, 0.36]:
		box(result, Vector3(0.3, 0.03, 0.06), Vector3(x * 0.8, 0.05, 0), Color(0.15, 0.16, 0.2))
		PROPS.add_cylinder(result, 0.18, 0.015, Vector3(x, 0.09, 0), Color(0.4, 0.45, 0.5, 0.5))
	var beam := Node3D.new()
	result.add_child(beam)
	var light := PROPS.add_cone(beam, 0.55, 0.03, 2.6, Vector3(0, -1.35, 0), Color(1, 0.1, 0.15, 0.22), 2.0)
	light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.rotation.x = -0.35
	beam.ready.connect(func() -> void:
		var sweep := beam.create_tween().set_loops()
		sweep.tween_property(beam, "rotation:x", 0.35, 1.8).set_trans(Tween.TRANS_SINE)
		sweep.tween_property(beam, "rotation:x", -0.35, 1.8).set_trans(Tween.TRANS_SINE))
	return result


## Smoke standing up from a fire far off among the towers.
static func smoke_plume() -> Node3D:
	var result := Node3D.new()
	for i in 9:
		var puff := MeshInstance3D.new()
		puff.mesh = SphereMesh.new()
		puff.mesh.radius = 1.6 + i * 0.55
		puff.mesh.height = puff.mesh.radius * 2.0
		puff.mesh.material = PROPS.material(Color(0.2, 0.2, 0.23, 0.75 - i * 0.05))
		puff.position = Vector3(i * i * 0.12, i * 2.6, (i % 3) * 0.8)
		result.add_child(puff)
	box(result, Vector3(2.5, 1.2, 2.5), Vector3(0, -0.6, 0), Color(1, 0.45, 0.1), 3.0)
	return result


## An office desk left in a hurry: a screen still on, a full cup, and the chair swung
## round to face +X.
static func office_desk() -> Node3D:
	var result := Node3D.new()
	var white := Color(0.82, 0.84, 0.88)
	var dark := Color(0.14, 0.15, 0.18)
	box(result, Vector3(1.5, 0.06, 0.75), Vector3(0, 0.78, 0), white)
	for x: float in [-0.7, 0.7]:
		box(result, Vector3(0.06, 0.78, 0.7), Vector3(x, 0.39, 0), white.darkened(0.2))
	box(result, Vector3(0.6, 0.36, 0.03), Vector3(-0.15, 1.08, -0.2), dark)
	box(result, Vector3(0.55, 0.31, 0.01), Vector3(-0.15, 1.08, -0.18), Color(0.35, 0.7, 1), 1.2)
	box(result, Vector3(0.06, 0.12, 0.05), Vector3(-0.15, 0.86, -0.22), dark)
	PROPS.add_cylinder(result, 0.05, 0.12, Vector3(0.35, 0.87, 0.05), Color(1, 0.18, 0.55))
	PROPS.add_cylinder(result, 0.04, 0.01, Vector3(0.35, 0.93, 0.05), Color(0.2, 0.1, 0.05))
	var chair := Node3D.new()
	chair.position = Vector3(0.15, 0, 0.75)
	chair.rotation.y = PI / 2.0
	result.add_child(chair)
	box(chair, Vector3(0.5, 0.08, 0.5), Vector3(0, 0.48, 0), dark)
	box(chair, Vector3(0.48, 0.65, 0.08), Vector3(0, 0.85, -0.23), dark)
	PROPS.add_cylinder(chair, 0.04, 0.42, Vector3(0, 0.23, 0), white.darkened(0.4))
	box(chair, Vector3(0.55, 0.04, 0.08), Vector3(0, 0.04, 0), dark)
	box(chair, Vector3(0.08, 0.04, 0.55), Vector3(0, 0.04, 0), dark)
	add_solid(result, Vector3(1.5, 0.9, 0.75), Vector3(0, 0.45, 0))
	return result


## Jagged cracks running down through a wall of lettering, about eight metres wide.
static func cracks() -> Node3D:
	var result := Node3D.new()
	for i in 14:
		var at := Vector3(-3.9 + i * 0.6, 0.18 - (i % 3) * 0.09, 0)
		for part in 4:
			var lean := 32.0 if (part + i) % 2 else -32.0
			box(result, Vector3(0.022, 0.2, 0.004), at + Vector3(0.05 if part % 2 else -0.05, 0.28 - part * 0.17, 0), Color(0.45, 0.45, 0.5), 0.0, lean)
	return result


## A parked hover bike, floating just off the ground.
static func hover_bike() -> Node3D:
	var result := Node3D.new()
	var paint := Color(0.1, 0.45, 0.55)
	var neon := Color(0, 0.9, 1)
	var metal := Color(0.3, 0.32, 0.36)
	box(result, Vector3(0.42, 0.38, 1.9), Vector3(0, 0.72, 0), paint)
	box(result, Vector3(0.3, 0.26, 0.7), Vector3(0, 0.82, 1.2), paint.lightened(0.15))
	box(result, Vector3(0.34, 0.12, 0.8), Vector3(0, 0.95, -0.35), Color(0.05, 0.05, 0.06))
	box(result, Vector3(0.14, 0.4, 0.5), Vector3(0, 1.0, -1.15), paint)
	box(result, Vector3(0.44, 0.06, 1.95), Vector3(0, 0.6, 0), neon, 3.0)
	box(result, Vector3(0.08, 0.5, 0.08), Vector3(0, 1.0, 0.75), metal)
	box(result, Vector3(0.95, 0.07, 0.07), Vector3(0, 1.28, 0.72), metal)
	for z: float in [1.3, -1.1]:
		box(result, Vector3(0.8, 0.14, 0.5), Vector3(0, 0.46, z), Color(0.12, 0.13, 0.16))
		box(result, Vector3(0.6, 0.03, 0.34), Vector3(0, 0.37, z), neon, 4.0)
	add_solid(result, Vector3(0.8, 1.2, 2.6), Vector3(0, 0.7, 0))
	return result


## A full holdall, zipped, waiting by the door.
static func packed_bag() -> Node3D:
	var result := Node3D.new()
	var cloth := Color(0.25, 0.42, 0.2)
	box(result, Vector3(0.7, 0.32, 0.34), Vector3(0, 0.16, 0), cloth)
	box(result, Vector3(0.66, 0.02, 0.05), Vector3(0, 0.33, 0), Color(0.75, 0.78, 0.8))
	for x: float in [-0.14, 0.14]:
		box(result, Vector3(0.05, 0.18, 0.04), Vector3(x, 0.4, 0), Color(0.08, 0.08, 0.1))
	box(result, Vector3(0.33, 0.04, 0.04), Vector3(0, 0.49, 0), Color(0.08, 0.08, 0.1))
	return result


## An Aegis seal pasted across a door and then torn: two ends of tape with a gap between.
static func broken_seal() -> Node3D:
	var result := Node3D.new()
	for side: float in [-1.0, 1.0]:
		box(result, Vector3(0.42, 0.11, 0.01), Vector3(side * 0.32, side * 0.05, 0), Color(1, 0.8, 0.1), 0.6, side * 12.0)
		var word := PROPS.floating_text("AEGIS", Color(0.05, 0.05, 0.08), 0.0014)
		word.position = Vector3(side * 0.34, side * 0.055, -0.012)
		word.rotation.y = PI
		word.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		result.add_child(word)
	return result
