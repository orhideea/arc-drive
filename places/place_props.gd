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
		"statue":
			result = statue()
		"station_door":
			result = station_door()
		"calendar":
			result = calendar()
		"photo":
			result = photo()
	result.position = Vector3(info.at[0], info.at[1], info.at[2])
	result.rotation.y = deg_to_rad(info.get("yaw", 0.0))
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


## A stone alchemist on a plinth, holding a crucible, with a sigil chalked on the base.
static func statue() -> Node3D:
	var result := Node3D.new()
	var stone := StandardMaterial3D.new()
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
		for player: AnimationPlayer in figure.find_children("*", "AnimationPlayer", true, false):
			player.speed_scale = 0.0)
	result.add_child(figure)
	var bowl := PROPS.add_cylinder(result, 0.2, 0.22, Vector3(0, 2.0, 0.45), Color.WHITE)
	bowl.material_override = stone
	var chalk := PROPS.sigil(0.24, Color(0.9, 0.93, 0.9))
	chalk.position = Vector3(0, 0.42, 0.52)
	result.add_child(chalk)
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
