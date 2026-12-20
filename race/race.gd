extends Node
## Runs a race: the countdown, lap counting, positions and results.
## Every car under `cars` takes part. The player's car is the one with player_controlled on.

signal started

@export var race_line: Path3D
@export var cars: Node3D
@export var hud: CanvasLayer
@export var laps := 3
## Multiplies every rival's engine power. Set per event by the story.
@export var rival_skill := 1.0

enum State { COUNTDOWN, RACING, FINISHED }


class Racer:
	var car: Car
	var lap := 0
	var offset := 0.0
	var finish_time := -1.0


var state := State.COUNTDOWN
var countdown := 3.5
var race_time := 0.0
var racers: Array[Racer] = []
var player_racer: Racer
var track_length := 0.0


func _ready() -> void:
	var step: Dictionary = Game.current_step()
	if step.kind == "race":
		laps = step.laps
		rival_skill = step.rival_skill

	track_length = race_line.curve.get_baked_length()
	for car in cars.get_children():
		var racer := Racer.new()
		racer.car = car
		racer.offset = get_track_offset(car)
		racers.append(racer)
		car.race_line = race_line
		car.can_drive = false
		if car.player_controlled:
			player_racer = racer
			car.apply_parts(Game.equipped_parts())
		else:
			car.engine_power *= rival_skill

	hud.continue_pressed.connect(_on_continue_pressed)


func _physics_process(delta: float) -> void:
	if state == State.COUNTDOWN:
		var shown_number := ceili(countdown)
		countdown -= delta
		if ceili(countdown) != shown_number:
			hud.show_message(str(ceili(countdown)))
		if countdown <= 0.0:
			start_race()
		return

	race_time += delta
	for racer in racers:
		update_racer(racer)

	var standings := get_standings()
	var player_car := player_racer.car
	hud.show_status(standings.find(player_racer) + 1, racers.size(), player_racer.lap, laps, race_time)
	hud.show_speed(player_car.get_speed() * 3.6, player_car.boost)


func start_race() -> void:
	state = State.RACING
	for racer in racers:
		racer.car.can_drive = true
	hud.show_message("GO!", 1.0)
	started.emit()


func update_racer(racer: Racer) -> void:
	var new_offset := get_track_offset(racer.car)
	# Crossing the start line forwards adds a lap, crossing it backwards takes one away.
	if racer.offset > track_length * 0.75 and new_offset < track_length * 0.25:
		racer.lap += 1
		if racer == player_racer and racer.lap == laps:
			hud.show_message("FINAL LAP", 2.0)
	elif racer.offset < track_length * 0.25 and new_offset > track_length * 0.75:
		racer.lap -= 1
	racer.offset = new_offset

	if racer.lap > laps and racer.finish_time < 0.0:
		racer.finish_time = race_time
		if racer == player_racer:
			finish_race()


func get_track_offset(car: Node3D) -> float:
	return race_line.curve.get_closest_offset(race_line.to_local(car.global_position))


## Finished cars by time, then the rest by how far round the track they are.
func get_standings() -> Array[Racer]:
	var standings := racers.duplicate()
	standings.sort_custom(is_ahead)
	return standings


func is_ahead(a: Racer, b: Racer) -> bool:
	if a.finish_time >= 0.0 and b.finish_time >= 0.0:
		return a.finish_time < b.finish_time
	if a.finish_time >= 0.0 or b.finish_time >= 0.0:
		return a.finish_time >= 0.0
	return a.lap * track_length + a.offset > b.lap * track_length + b.offset


func finish_race() -> void:
	state = State.FINISHED
	var car := player_racer.car
	car.player_controlled = false
	car.throttle = 0.0
	car.steer_input = 0.0
	car.wants_boost = false

	var standings := get_standings()
	var place := standings.find(player_racer) + 1
	hud.show_message("FINISHED  %s" % ordinal(place), 2.5)
	await get_tree().create_timer(2.5).timeout

	var lines := []
	for i in standings.size():
		var racer: Racer = standings[i]
		var time: String = hud.format_time(racer.finish_time) if racer.finish_time >= 0.0 else "--:--"
		lines.append("%d.  %-10s %s" % [i + 1, racer.car.name, time])
	var prize: int = Game.race_finished(place)
	hud.show_results("\n".join(lines), "+%d credits" % prize)


func _on_continue_pressed() -> void:
	if Game.current_step().kind == "race":
		Game.complete_step()
	else:
		get_tree().reload_current_scene()


static func ordinal(place: int) -> String:
	match place:
		1:
			return "1ST"
		2:
			return "2ND"
		3:
			return "3RD"
	return "%dTH" % place
