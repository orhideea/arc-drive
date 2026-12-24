extends Node3D
## The championship's pit stop: on the step's "pit_stop" lap, the player slows into the
## green box beside the start line while the crew changes the tyres. Missing it costs time.

const PROPS := preload("res://cutscene/cutscene_props.gd")
## The box, in metres along the track from the start line and across from its centre.
const BOX_AT := 30.0
const BOX_SIDE := 5.0
const STOP_SPEED := 7.0
const STOP_TIME := 2.5
const PENALTY := 10.0

var race: Node
var box := Node3D.new()
var waiting := 0.0
var done := false


func _ready() -> void:
	var curve: Curve3D = race.race_line.curve
	var spot: Transform3D = race.race_line.transform * curve.sample_baked_with_rotation(BOX_AT)
	box.transform = spot.translated_local(Vector3(BOX_SIDE, 0, 0))
	for x: float in [-2.5, 2.5]:
		PROPS.add_box(box, Vector3(0.3, 0.06, 12), Vector3(x, 0.05, 0), Color(0.2, 1, 0.4), 3.0)
	for z: float in [-6.0, 6.0]:
		PROPS.add_box(box, Vector3(5.3, 0.06, 0.3), Vector3(0, 0.05, z), Color(0.2, 1, 0.4), 3.0)
	box.visible = false
	add_child(box)


func _physics_process(delta: float) -> void:
	var racer = race.player_racer
	if done or race.state != race.State.RACING or racer.lap < race.step.pit_stop:
		return
	box.visible = true
	var car: Car = racer.car
	var local := box.to_local(car.global_position)
	var inside := absf(local.x) < 3.0 and absf(local.z) < 7.0
	if inside and car.get_speed() < STOP_SPEED:
		waiting += delta
		car.can_drive = false
		race.hud.show_message("PIT STOP  %.1f" % maxf(STOP_TIME - waiting, 0.0), 0.2, Color(0.2, 1, 0.4))
		if waiting >= STOP_TIME:
			car.can_drive = true
			car.boost = 1.0
			finish("ROOK: Go go go!")
	elif waiting == 0.0:
		race.hud.show_message("PIT THIS LAP  ·  slow into the green box", 0.2, Color(0.2, 1, 0.4))
	# Driving past it without stopping.
	if not done and racer.offset > BOX_AT + 20.0 and racer.offset < race.track_length * 0.5:
		race.race_time += PENALTY
		race.hud.show_message("MISSED THE PIT BOX  ·  +%d seconds" % PENALTY, 2.5)
		finish("KESTREL: You missed the pit box. The stewards noticed.")


func finish(line: String) -> void:
	done = true
	box.visible = false
	Messages.say(line)
