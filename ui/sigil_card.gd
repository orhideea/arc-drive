extends PauseCard
## Sigil tracing, taught by Brother Aurel in the Foundry ruins. A ghost hand traces the
## sigil once. Then the player holds the left mouse button on the first point and follows
## the glowing line to the end without letting go; going off the line starts it again.
## After two misses the line gets thicker and the ghost traces it again. After three, the
## helper steadies the player's hand, and holding the button is enough.

signal finished(traced: bool)

## Each sigil's line, as points in a square from (0, 0) to (1, 1).
const SHAPES := {
	"door_1": [Vector2(0.2, 0.2), Vector2(0.8, 0.2), Vector2(0.8, 0.8), Vector2(0.4, 0.8), Vector2(0.4, 0.5)],
	"door_2": [Vector2(0.15, 0.8), Vector2(0.32, 0.2), Vector2(0.5, 0.8), Vector2(0.68, 0.2), Vector2(0.85, 0.8)],
	"door_3": [Vector2(0.5, 0.5), Vector2(0.65, 0.5), Vector2(0.65, 0.35), Vector2(0.35, 0.35), Vector2(0.35, 0.7),
			Vector2(0.8, 0.7), Vector2(0.8, 0.2), Vector2(0.2, 0.2)],
	# The purge mark from the Guild journal: a closed eye.
	"purge": [Vector2(0.1, 0.5), Vector2(0.3, 0.38), Vector2(0.5, 0.34), Vector2(0.7, 0.38), Vector2(0.9, 0.5),
			Vector2(0.7, 0.6), Vector2(0.5, 0.64), Vector2(0.3, 0.6), Vector2(0.12, 0.52)],
}
## What the helper says after the first, second and third miss.
const HELP_LINES := {
	"AUREL": ["AUREL: No. Slower. It isn't a password. It's a sentence.", "AUREL: Again. Watch my hand first.", "AUREL: Here. Give me your hand."],
	"KESTREL": ["KESTREL: Off the line. Start again from the first point, slower.", "KESTREL: Watch it once more.", "KESTREL: I'll steady your hand."],
}
const PAD_SIZE := 420.0
const GHOST_SECONDS := 2.5
const AMBER := Color(1, 0.7, 0.25)
const CYAN := Color(0, 0.9, 1)

var points: Array[Vector2] = []
var helper := "AUREL"
var misses := 0
var tracing := false
## The last point of the line the player has reached.
var reached := 0
var traced_to := Vector2.ZERO
## How far the ghost hand has got along the line, from 0 to 1. Below 0 when it isn't showing.
var ghost := -1.0
## How far the steadied trace has got, from 0 to 1, after three misses.
var assisted := 0.0
var pad: Control
var status: Label


## Opens the card over a scene for one of the SHAPES, with Aurel or Kestrel helping.
static func open_over(parent: Node, shape: String, helper_name: String) -> Node:
	var card: Node = load("res://ui/sigil_card.gd").new()
	card.helper = helper_name
	for point: Vector2 in SHAPES[shape]:
		card.points.append(point * PAD_SIZE * 0.8 + Vector2.ONE * PAD_SIZE * 0.1)
	parent.add_child(card)
	return card


func _ready() -> void:
	super()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	add_text("TRACE THE SIGIL", 34, AMBER)
	pad = Control.new()
	pad.custom_minimum_size = Vector2(PAD_SIZE, PAD_SIZE)
	pad.draw.connect(draw_pad)
	pad.gui_input.connect(_on_pad_input)
	rows.add_child(pad)
	status = add_text("Hold the left mouse button on the bright point, then follow the line. Don't let go until the end.", 18)
	status.custom_minimum_size.x = PAD_SIZE
	add_text("Esc to step back.", 16, Color(1, 1, 1, 0.55))
	ghost = 0.0


func _process(delta: float) -> void:
	super(delta)
	if ghost >= 0.0:
		ghost += delta / GHOST_SECONDS
		if ghost > 1.0:
			ghost = -1.0
	if tracing and misses >= 3:
		assisted += delta / GHOST_SECONDS
		if assisted >= 1.0:
			succeed()
	pad.queue_redraw()


func line_width() -> float:
	return 22.0 if misses >= 2 else 10.0


## How far from the line, in pixels, the mouse can stray.
func tolerance() -> float:
	return 44.0 if misses >= 2 else 28.0


func draw_pad() -> void:
	pad.draw_rect(Rect2(Vector2.ZERO, pad.size), Color(0.08, 0.06, 0.04))
	pad.draw_polyline(PackedVector2Array(points), AMBER.darkened(0.5), line_width(), true)
	pad.draw_circle(points[0], line_width(), AMBER)
	var done := PackedVector2Array(points.slice(0, reached + 1))
	if misses >= 3:
		done = PackedVector2Array([points[0], point_along(assisted)])
	elif tracing:
		done.append(traced_to)
	if tracing and done.size() > 1:
		pad.draw_polyline(done, CYAN, line_width() * 0.6, true)
	if ghost >= 0.0:
		pad.draw_circle(point_along(ghost), 14.0, Color(1, 1, 1, 0.6))


## The point a share of the way along the whole line.
func point_along(fraction: float) -> Vector2:
	var total := 0.0
	for i in points.size() - 1:
		total += points[i].distance_to(points[i + 1])
	var left := clampf(fraction, 0.0, 1.0) * total
	for i in points.size() - 1:
		var segment := points[i].distance_to(points[i + 1])
		if left <= segment:
			return points[i].lerp(points[i + 1], left / segment)
		left -= segment
	return points[-1]


func _on_pad_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			press_at(event.position)
		else:
			release()
	elif event is InputEventMouseMotion:
		move_to(event.position)


func press_at(at: Vector2) -> void:
	if misses >= 3 or at.distance_to(points[0]) < tolerance():
		tracing = true
		reached = 0
		traced_to = at
		status.text = "Keep going. Follow the line."


func move_to(at: Vector2) -> void:
	if not tracing or misses >= 3:
		return
	traced_to = at
	if at.distance_to(Geometry2D.get_closest_point_to_segment(at, points[reached], points[reached + 1])) > tolerance():
		miss()
	elif at.distance_to(points[reached + 1]) < tolerance():
		reached += 1
		if reached == points.size() - 1:
			succeed()


func release() -> void:
	if tracing and misses < 3:
		miss()
	tracing = false


## Off the line or let go too early: start again, with more help each time.
func miss() -> void:
	tracing = false
	reached = 0
	misses += 1
	status.text = HELP_LINES[helper][mini(misses, 3) - 1]
	if misses == 2:
		ghost = 0.0
	if misses >= 3:
		status.text += "\nHold the left mouse button."
	Sound.play("glitch", -10.0)


func succeed() -> void:
	tracing = false
	Sound.play("parry", -4.0)
	close(true)


func close(traced: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false
	finished.emit(traced)
	closed.emit()
	queue_free()


# Clicks trace on the pad instead of closing the card, as on other cards. Esc steps back.
func _input(event: InputEvent) -> void:
	if opened_time > 0.3 and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close(false)
