extends PauseCard
## A map of Kettle Street, seen from above: the garage, the doors, the mag-rail station and
## the sealed ladders, with where Jax is and where to go next. Opened with [N] or MAP.

const DRESSING := preload("res://hub/kettle_dressing.gd")
const MAP_SIZE := Vector2(820, 420)
## The part of the world the map shows, in metres: [x, z] of one corner, then the size.
const WORLD := Rect2(-64, -32, 128, 90)
## The garage and the back room behind it.
const GARAGE := Rect2(-8, -18, 16, 14)
const BACK_ROOM := Rect2(-8, -29, 16, 11)
const BACK_COURT := Rect2(-12, 24, 16, 24)
const STREET := Rect2(-62, -4, 124, 24)
## Where each thing on the street is, by the names goals use for it.
const SPOTS := {
	"MagRailStation": Vector2(53, -3.2),
	"ManholeInspect": Vector2(10, 6),
	"Garage/CarOnLift": Vector2(-3, -8.2),
	"Garage/Board": Vector2(-7, -6.5),
	"Garage/RookTalk": Vector2(-0.5, -12),
	"Garage/Terminal": Vector2(-5.5, -16.2),
	"Garage/Crucible": Vector2(4.2, -7),
}
const ROOK_DOOR := Vector2(-27, -3.95)
const NOODLE_STALL := Vector2(-16, 17.5)

const ROUTE_NAMES := {"route_awakening": "Wake", "route_signal": "Signal", "route_build": "Build",
		"kernel_step_4": "Rewrite", "route_edge": "Edge", "route_pure_light": "Pure Light"}

const INK := Color(0.85, 0.9, 1)
const YOU := Color(0.2, 1, 0.5)
const GOAL := Color(1, 0.8, 0.2)

var font := THEME.default_font


static func open_over(parent: Node) -> Node:
	var map: Node = load("res://ui/kettle_map.gd").new()
	parent.add_child(map)
	return map


func _ready() -> void:
	super()
	add_text("KETTLE STREET", 30, Color(0.2, 0.9, 1))
	var drawing := Control.new()
	drawing.custom_minimum_size = MAP_SIZE
	drawing.draw.connect(draw_map.bind(drawing))
	rows.add_child(drawing)
	var routes: Array = Game.current_step().get("routes", [])
	if not routes.is_empty():
		add_route_map(routes)
	if Game.objective != "":
		add_text("NEXT:  " + Game.objective, 18, GOAL)
	add_continue_hint("Press N, E, Enter or click to close.")


## Kestrel's six marks, lighting up cyan as each way out of the Globe is finished.
func add_route_map(routes: Array) -> void:
	var marks: PackedStringArray = []
	for route: String in routes:
		marks.append(("◆ " if Game.has_flag(route) else "◇ ") + ROUTE_NAMES[route])
	add_text("WAYS OUT   " + "   ".join(marks), 16, Color(0, 0.9, 1))


func _input(event: InputEvent) -> void:
	if opened_time >= 0.6 and (event.is_action_pressed("map") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		dismiss()
		return
	super(event)


func draw_map(canvas: Control) -> void:
	canvas.draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color(0.05, 0.07, 0.12))
	area(canvas, STREET, Color(0.14, 0.17, 0.24), "")
	area(canvas, BACK_COURT, Color(0.12, 0.14, 0.2), "Back court")
	area(canvas, GARAGE, Color(0.1, 0.3, 0.38), "JAX'S GARAGE")
	area(canvas, BACK_ROOM, Color(0.16, 0.22, 0.3), "Back room")
	# The mag-rail line runs along the street to the station.
	canvas.draw_dashed_line(to_map(Vector2(-62, 2)), to_map(Vector2(62, 2)), Color(0.4, 0.6, 0.8, 0.6), 2.0, 8.0)

	for ladder: Array in DRESSING.LADDERS:
		var at := Vector2(ladder[0], ladder[1])
		# Ladders past the edge of the map are behind the buildings, out of reach.
		if WORLD.has_point(at):
			mark(canvas, at, "Sealed ladder", Color(0.9, 0.35, 0.3))
	mark(canvas, SPOTS.MagRailStation + Vector2(0, 7), "MAG-RAIL STATION\n" + open_stops(), Color(0.4, 0.8, 1))
	mark(canvas, SPOTS.ManholeInspect, "Guild manhole", INK)
	mark(canvas, ROOK_DOOR, "Rook's door", INK)
	mark(canvas, NOODLE_STALL, "Noodle stall", INK)
	var places := Place.load_places()
	for id: String in places:
		var door: Dictionary = places[id].get("door", {})
		# The stool at the stall and the ladder are already marked; hidden places stay hidden.
		if door.is_empty() or door.get("seat", false) or door.get("ladder", false) or id.begins_with("globe"):
			continue
		var at := Place.to_vector(door.at)
		# Neighbouring doors take turns above and below, so their names don't collide.
		mark(canvas, Vector2(at.x, at.z), String(places[id].name).capitalize(), INK, at.x > 30.0 and at.x < 45.0)

	var goal := goal_spot(places)
	if goal != Vector2.INF:
		canvas.draw_arc(to_map(goal), 13.0, 0, TAU, 32, GOAL, 3.0)
		canvas.draw_string(font, to_map(goal) + Vector2(-86, 5), "GO HERE", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, GOAL)
	var you := to_map(player_spot(places))
	canvas.draw_circle(you, 7.0, YOU)
	canvas.draw_string(font, you + Vector2(10, -6), "YOU ARE HERE", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, YOU)


func to_map(at: Vector2) -> Vector2:
	return (at - WORLD.position) * MAP_SIZE / WORLD.size


func area(canvas: Control, where: Rect2, color: Color, label: String) -> void:
	var box := Rect2(to_map(where.position), to_map(where.end) - to_map(where.position))
	canvas.draw_rect(box, color)
	canvas.draw_rect(box, Color(INK, 0.35), false, 1.0)
	canvas.draw_string(font, box.position + Vector2(5, 16), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, INK)


func mark(canvas: Control, at: Vector2, label: String, color: Color, above := false) -> void:
	var point := to_map(at)
	canvas.draw_rect(Rect2(point - Vector2(4, 4), Vector2(8, 8)), color)
	# Labels near the right edge are written to the left of their mark.
	var left := point.x > MAP_SIZE.x - 170.0
	var offset := Vector2(-176, 18) if left else Vector2(-10, 18)
	if above:
		offset.y = -9
	var align := HORIZONTAL_ALIGNMENT_RIGHT if left else HORIZONTAL_ALIGNMENT_LEFT
	canvas.draw_multiline_string(font, point + offset, label, align, 180, 13, -1, color)


## The mag-rail stops open at this point in the story.
func open_stops() -> String:
	var stops: PackedStringArray = []
	var places := Place.load_places()
	for id: String in places:
		if places[id].reach == "train" and Place.is_open(places[id], Game):
			stops.append("· " + places[id].stop.get_slice(" (", 0))
	return "\n".join(stops)


## Where the current goal is, or Vector2.INF with nothing to mark.
func goal_spot(places: Dictionary) -> Vector2:
	var goal := Game.current_goal()
	if goal.is_empty():
		return Vector2.INF
	var target: String = goal[1]
	if target.begins_with("door:"):
		var at := Place.to_vector(places[target.trim_prefix("door:")].door.at)
		return Vector2(at.x, at.z)
	return SPOTS.get(target, Vector2.INF)


## Where Jax is: on the street, or at the door or station of the place he's in.
func player_spot(places: Dictionary) -> Vector2:
	var scene := get_tree().current_scene
	if scene.scene_file_path == Game.HUB:
		var at: Vector3 = scene.player.global_position
		return Vector2(at.x, at.z)
	var door: Dictionary = places[Game.place_id].get("door", {})
	if door.is_empty():
		return SPOTS.MagRailStation
	return Vector2(door.at[0], door.at[2])
