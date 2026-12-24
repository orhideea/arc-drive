extends Node
## Runs a race: the countdown, lap counting, positions and results.
## Every car under `cars` takes part. The player's car is the one with player_controlled on.
## The story step can change the race: which rivals take part ("rivals"), whether they ram
## ("ramming"), a scripted crash the player can stop for ("crash"), and what the crew
## says at the start, on each lap and at the end ("talk"). "look" re-dresses the track (see TrackLook).

signal started

const CarStats := preload("res://vehicles/car/car_stats.gd")
const BikeLook := preload("res://vehicles/bike/bike_look.gd")
const RailLesson := preload("res://vehicles/bike/rail_lesson.gd")
const GlobeDrive := preload("res://race/globe_drive.gd")
const PitStop := preload("res://race/pit_stop.gd")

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
## How long the player's car has been flipped, stopped or off the road.
var stuck_time := 0.0
## How long the player has been driving against the track's direction.
var wrong_way_time := 0.0
## How long the player has to decide whether to stop for a crashed rival.
const CRASH_DECISION_TIME := 10.0

var step: Dictionary = {}
var talk: Dictionary = {}
## The crashed rival's car while the player can still stop for it.
var crashed_car: Car
var crash_time_left := 0.0
## Rivals Overclock has taken over in this race (see update_hijacks).
var taken_over: Array[Car] = []
## Time trials: the lap being driven, when it began, and the times of the ones done.
var timed_lap := 1
var lap_started := 0.0
var lap_times: Array[float] = []


func _ready() -> void:
	step = Game.race_step()
	if step.kind == "race":
		TrackLook.apply(get_parent(), step.get("look", ""))
		laps = step.laps
		rival_skill = step.rival_skill
		talk = step.get("talk", {})
		if step.has("rivals"):
			for car in cars.get_children():
				if not car.player_controlled and not step.rivals.has(str(car.name)):
					car.free()

	track_length = race_line.curve.get_baked_length()
	for car in cars.get_children():
		var racer := Racer.new()
		racer.car = car
		racer.offset = get_track_offset(car)
		racers.append(racer)
		car.race_line = race_line
		car.can_drive = false
		car.item_used.connect(_on_item_used)
		car.item_picked.connect(_on_item_picked)
		car.boosted.connect(_on_boosted)
		car.start_engine_sound()
		if car.player_controlled:
			player_racer = racer
			car.apply_parts(Game.equipped_parts(step.get("bike", false)))
			car.apply_design(Game.car_design)
		else:
			car.engine_power *= rival_skill * Game.difficulty().rival_power
		# After the garage design, which would show the car's wing again.
		if step.get("bike", false):
			car.add_child(BikeLook.new())
	if step.get("ramming", false):
		for racer in racers:
			if racer != player_racer:
				racer.car.get_node("RivalDriver").ram_target = player_racer.car

	if step.has("pit_stop"):
		var pit := PitStop.new()
		pit.race = self
		add_child(pit)
	if step.has("practice"):
		var lesson := RailLesson.new()
		lesson.race = self
		add_child(lesson)
	if step.has("build"):
		var drive := GlobeDrive.new()
		drive.race = self
		add_child(drive)
	hud.continue_pressed.connect(_on_continue_pressed)
	hud.retry_pressed.connect(get_tree().reload_current_scene)
	hud.get_node("TrackMap").setup.call_deferred(self)
	ControlsCard.show_once(self, "controls_driving", "DRIVING", ["driving", "general"])
	if step.get("bike", false):
		Messages.show_tip("hover_bike", "Bikes lean into corners. [A] [D] to lean, [Space] to hop across to the next rail.")


func _physics_process(delta: float) -> void:
	if state == State.COUNTDOWN:
		var shown_number := ceili(countdown)
		countdown -= delta
		if ceili(countdown) != shown_number:
			hud.show_message(str(ceili(countdown)))
			Sound.play("countdown", -4.0)
		if countdown <= 0.0:
			start_race()
		return

	race_time += delta
	if state == State.RACING:
		update_stuck(delta)
		update_wrong_way(delta)
		update_crash(delta)
		update_hijacks()
		warn_of_rams()
	for racer in racers:
		update_racer(racer)
		racer.car.in_slipstream = is_in_slipstream(racer.car)

	var standings := get_standings()
	var player_car := player_racer.car
	hud.show_status(standings.find(player_racer) + 1, racers.size(), player_racer.lap, laps, race_time)
	if step.has("trial"):
		hud.show_best_lap(Game.best_laps.get(step.id, 0.0))
	hud.show_speed(player_car.get_speed() * 3.6, player_car.boost)
	hud.show_item(player_car)
	var distance_done := (player_racer.lap - 1) * track_length + player_racer.offset
	hud.show_progress(clampf(distance_done / (laps * track_length), 0.0, 1.0))


func start_race() -> void:
	state = State.RACING
	for racer in racers:
		racer.car.can_drive = true
	hud.show_message("GO!", 1.0)
	Sound.play("countdown_go", -4.0)
	started.emit()
	say_lines(talk.get("start", []))


func update_racer(racer: Racer) -> void:
	var new_offset := get_track_offset(racer.car)
	# Crossing the start line forwards adds a lap, crossing it backwards takes one away.
	if racer.offset > track_length * 0.75 and new_offset < track_length * 0.25:
		racer.lap += 1
		if racer == player_racer and racer.lap == laps:
			hud.show_message("FINAL LAP", 2.0)
		if racer == player_racer and racer.lap > 1:
			say_lines(talk.get("lap_%d" % racer.lap, []))
	elif racer.offset < track_length * 0.25 and new_offset > track_length * 0.75:
		racer.lap -= 1
	racer.offset = new_offset
	if step.has("trial") and racer.lap > timed_lap:
		time_lap()
		timed_lap = racer.lap

	if racer.lap > laps and racer.finish_time < 0.0:
		racer.finish_time = race_time
		if racer == player_racer:
			finish_race()
		else:
			# The first to finish parks furthest on, so the next ones don't run into it.
			var parked := racers.filter(func(other: Racer) -> bool: return other != racer and other != player_racer and other.finish_time >= 0.0).size()
			racer.car.get_node("RivalDriver").finish(170.0 - parked * 20.0)


## Puts the player's car back on the road once it has been stopped, upside down
## or off the road for 3 seconds. R does it straight away.
func update_stuck(delta: float) -> void:
	var car := player_racer.car
	if car.can_drive and (car.get_speed() * 3.6 < 3.0 or not car.is_on_road()):
		stuck_time += delta
	else:
		stuck_time = 0.0
	hud.show_stuck(stuck_time > 1.0)
	if stuck_time > 1.0 and not Game.has_flag("tip_race_stuck"):
		Game.set_flag("tip_race_stuck")
		Messages.say("KESTREL: Hold on, I'll put you back on the road. R does it any time.")
	if Input.is_action_just_pressed("reset_car"):
		stuck_time = 0.0
		said_reset_line()
	elif stuck_time > 3.0:
		stuck_time = 0.0
		car.reset()
		said_reset_line()


func update_wrong_way(delta: float) -> void:
	var point := race_line.curve.sample_baked_with_rotation(player_racer.offset)
	var forward := race_line.global_basis * -point.basis.z
	if player_racer.car.linear_velocity.dot(forward) < -2.0:
		wrong_way_time += delta
	else:
		wrong_way_time = 0.0
	hud.show_wrong_way(wrong_way_time > 1.0)


func said_reset_line() -> void:
	if not Game.has_flag("tip_race_reset"):
		Game.set_flag("tip_race_reset")
		Messages.say("ROOK: That's fine! That's fine. Nobody saw that. Twelve million people saw that.")


func say_lines(lines: Array) -> void:
	for line: String in lines:
		Messages.say(line)


## Flashes a warning when a rival that rams is close behind the player and closing.
func warn_of_rams() -> void:
	if not step.get("ramming", false):
		return
	var car := player_racer.car
	for racer in racers:
		var to_rival := racer.car.global_position - car.global_position
		var closing := (racer.car.linear_velocity - car.linear_velocity).dot(-to_rival.normalized())
		if racer != player_racer and to_rival.length() < 9.0 and car.global_basis.z.dot(to_rival) < 0.0 and closing > 3.0:
			hud.show_message("RAM INCOMING  -  swerve!", 0.4, Color(1, 0.25, 0.3))
			return


## The scripted crash: on the crash lap, Overclock puts a rival into the wall just ahead
## of the player. The player can stop and help, which ends the race, or keep going.
func update_crash(delta: float) -> void:
	var crash: Dictionary = step.get("crash", {})
	if crash.is_empty() or Game.has_flag(crash.flag) or Game.has_flag("kept_going_" + crash.flag):
		return
	if crashed_car == null:
		if player_racer.lap < crash.lap or not cars.has_node(crash.car):
			return
		var rival: Car = cars.get_node(crash.car)
		var to_rival := rival.global_position - player_racer.car.global_position
		if to_rival.length() < 70.0 and player_racer.car.global_basis.z.dot(to_rival) > 0.0:
			crash_rival(rival)
		return
	crash_time_left -= delta
	hud.show_message("[E] STOP AND HELP  ·  or keep racing  (%d)" % ceili(crash_time_left), 0.2, Color(1, 0.75, 0.2))
	if Input.is_action_just_pressed("interact"):
		stop_and_help(crash)
	elif crash_time_left <= 0.0 or player_racer.car.global_position.distance_to(crashed_car.global_position) > 120.0:
		Game.set_flag("kept_going_" + crash.flag)
		say_lines(talk.get("kept_going", []))
		crashed_car = null


func crash_rival(rival: Car) -> void:
	crashed_car = rival
	crash_time_left = CRASH_DECISION_TIME
	rival.get_node("RivalDriver").process_mode = Node.PROCESS_MODE_DISABLED
	rival.can_drive = false
	rival.throttle = 0.0
	rival.set_neon_color(Color(1, 0.2, 0.5))
	rival.apply_central_impulse(Vector3.UP * rival.mass * 6.0)
	rival.apply_torque_impulse(rival.global_basis.z * rival.mass * 8.0)
	var fire: Node3D = preload("res://cutscene/cutscene_props.gd").fire()
	rival.add_child(fire)
	hud.warn_overclock()
	Sound.play("glitch", -2.0)
	say_lines(talk.get("crash", []))


func stop_and_help(crash: Dictionary) -> void:
	Game.set_flag(crash.flag)
	crashed_car = null
	say_lines(talk.get("helped", []))
	# Stopping costs the race: everyone still driving finishes ahead.
	for racer in racers:
		if racer != player_racer and racer.car.can_drive and racer.finish_time < 0.0:
			racer.finish_time = race_time
	player_racer.finish_time = race_time + 1.0
	finish_race()


## Act 3's hijacks. On the step's "hijack" lap a rival turns red-magenta and hunts the
## player; on the "fused" lap another rival's core fuses with its frame. Either one stops
## when the player pulls alongside and presses [E]: Volt stalls a hijacked car, and a purge
## pulse lets the fused car's driver out alive. Stopping one sets its "flag".
func update_hijacks() -> void:
	for kind: String in ["hijack", "fused"]:
		var info: Dictionary = step.get(kind, {})
		if info.is_empty() or Game.has_flag(info.flag) or not cars.has_node(info.car):
			continue
		var rival: Car = cars.get_node(info.car)
		if not taken_over.has(rival):
			if player_racer.lap >= info.lap:
				take_over(rival, kind)
		elif rival.global_position.distance_to(player_racer.car.global_position) < 10.0:
			hud.show_message(info.prompt, 0.2, Color(1, 0.75, 0.2))
			if Input.is_action_just_pressed("interact"):
				stop_hijacked(rival, kind)


func take_over(rival: Car, kind: String) -> void:
	taken_over.append(rival)
	rival.set_neon_color(Color(1, 0.1, 0.55))
	rival.get_node("RivalDriver").ram_target = player_racer.car
	if kind == "fused":
		rival.add_child(preload("res://cutscene/cutscene_props.gd").fire())
		rival.engine_power *= 1.2
	hud.warn_overclock()
	Sound.play("glitch", -2.0)
	say_lines(talk.get(kind, []))


func stop_hijacked(rival: Car, kind: String) -> void:
	Game.set_flag(step[kind].flag)
	rival.set_neon_color(Color(0.9, 0.9, 1))
	rival.get_node("RivalDriver").ram_target = null
	hud.show_message("VOLT!" if kind == "hijack" else "PURGED", 1.5, Color(0.3, 0.9, 1))
	Sound.play("item_use", -2.0)
	if kind == "hijack":
		rival.stun_time = 4.0
	else:
		# The driver climbs out: this car is out of the race.
		rival.get_node("RivalDriver").process_mode = Node.PROCESS_MODE_DISABLED
		rival.can_drive = false
		rival.throttle = 0.0
	say_lines(talk.get(kind + "_stopped", []))


## True when the car is tucked in close behind another car, out of the wind.
func is_in_slipstream(car: Car) -> bool:
	if car.get_speed() < 15.0:
		return false
	for other in racers:
		var to_other := other.car.global_position - car.global_position
		var distance := to_other.length()
		if other.car != car and distance > 3.0 and distance < 18.0:
			if car.global_basis.z.dot(to_other / distance) > 0.97:
				return true
	return false


const ITEM_HELP := {
	"NITRO": "NITRO  -  press F for a burst of speed",
	"SHIELD": "SHIELD  -  press F to block hacks and EMPs",
	"EMP": "EMP  -  press F to knock out the car ahead",
}


func _on_item_picked(car: Car, item: String) -> void:
	if car == player_racer.car:
		hud.show_message(ITEM_HELP[item], 2.0, Color(1, 0.75, 0.2))
		Sound.play("pickup", -4.0)


func _on_boosted(car: Car) -> void:
	if car == player_racer.car:
		hud.show_message("BOOST", 0.6, Color(0.3, 0.9, 1))
		Sound.play("boost", -4.0, 1.2)


## Pickups that reach other cars. Nitro and shield work on the car itself.
func _on_item_used(car: Car, item: String) -> void:
	if car == player_racer.car and item != "EMP":
		hud.show_message("%s!" % item, 1.0, Color(1, 0.75, 0.2))
		Sound.play("item_use", -4.0)
	if item != "EMP":
		return
	# The EMP knocks out the engine of the nearest car ahead, within 60 metres.
	var target: Car = null
	var nearest := 60.0
	for other in racers:
		var to_other := other.car.global_position - car.global_position
		if other.car != car and to_other.length() < nearest and car.global_basis.z.dot(to_other) > 0.0:
			target = other.car
			nearest = to_other.length()
	if target == null:
		return
	if target.shield_time > 0.0:
		if target == player_racer.car:
			hud.show_message("SHIELD BLOCKED THE EMP", 1.5)
		return
	target.stun_time = 1.5 * (1.0 - CarStats.protection(target.armour))
	if target == player_racer.car:
		hud.show_message("EMP HIT", 1.5, Color(1, 0.3, 0.3))
		Sound.play("glitch", -2.0)
	elif car == player_racer.car:
		hud.show_message("EMP HIT %s" % target.name.to_upper(), 1.5)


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
	hud.show_stuck(false)
	hud.show_wrong_way(false)
	if step.has("trial"):
		finish_trial()
		return
	if step.has("practice"):
		Game.set_flag("rail_practice_done")
		say_lines(["DEX: Not bad, Kettle Street. The dinner bet's still on. Loser pays, winner picks.",
				"JAX: You're going to pick something expensive.", "DEX: Oh, I'm going to pick something so expensive."])
		hud.show_results("PRACTICE RAIL DONE", "")
		return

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
	var won: bool = place <= step.get("win_place", 1)
	if won and step.has("win_prize"):
		Game.credits += step.win_prize - prize
		prize = step.win_prize
	var reward := "+%d credits" % prize
	if won and step.has("prize_part"):
		Game.give_part(step.prize_part)
		reward += "   +%s" % Game.get_part(step.prize_part).display_name
	# Stopping to help a crashed rival costs the race, not the reputation.
	if won or not Game.has_flag(step.get("crash", {}).get("flag", "")):
		Game.change_reputation(won)
	var average := laps * track_length / player_racer.finish_time
	var medal: String = Game.award_medal("race:" + step.get("id", ""), step.get("title", ""), Game.race_medal(place, average))
	if medal != "":
		reward += "\n" + medal
	hud.show_results("\n".join(lines), reward)
	say_lines(talk.get("won" if won else "lost", []))
	say_result(place)


func time_lap() -> void:
	var lap_time := race_time - lap_started
	lap_started = race_time
	lap_times.append(lap_time)
	if Game.save_lap(step.id, lap_time):
		hud.show_message("BEST LAP  %s" % hud.format_time(lap_time), 2.0, Color(1, 0.8, 0.25))


func finish_trial() -> void:
	hud.show_message("FINISHED", 2.0)
	await get_tree().create_timer(2.0).timeout
	var lines := []
	for i in lap_times.size():
		lines.append("LAP %d    %s" % [i + 1, hud.format_time(lap_times[i])])
	var best: float = lap_times.min()
	var level := Game.trial_medal(best, track_length)
	var medal: String = Game.award_medal("trial:" + step.id, Game.TRACKS[step.id], level)
	lines.append("")
	lines.append("BEST LAP EVER    %s" % hud.format_time(Game.best_laps[step.id]))
	if level < Game.TRIAL_SPEEDS.size():
		lines.append("%s LAP    %s" % [Game.MEDAL_NAMES[level + 1], hud.format_time(track_length / Game.TRIAL_SPEEDS[level])])
	hud.show_results("\n".join(lines), medal if medal != "" else "No medal this time.")


## What the crew says about Act 1's results. Every place leads on in the story.
func say_result(place: int) -> void:
	match [Game.current_step().get("id", ""), place <= 3]:
		["qualifier", true]:
			Messages.say("ROOK: We're in. We are IN. Pip is going to scream.")
		["qualifier", false]:
			Messages.say("MARSHAL: Varela. Fourth. One of the top three just failed scrutineering. Illegal Helix cell, would you believe it. You're in.")
			Messages.say("KESTREL: That was convenient. I don't like convenient.")


func _on_continue_pressed() -> void:
	if step.has("practice"):
		Game.end_practice()
	elif step.has("build"):
		Game.end_build_drive()
	elif step.has("trial"):
		Loading.go_to(Game.MAIN_MENU)
	elif step.kind == "race":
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
