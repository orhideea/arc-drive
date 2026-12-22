extends Node
## Overclock rigs the race. It boosts rivals, raises barriers on the track and
## hacks the player's car. Better shielding on the player's parts weakens the hacks.
## Only active when the story marks the race as rigged.
## Every hack starts with the same warning, so the player learns the pattern.

@export var race: Node
@export var enabled := false
@export var time_between_attacks := 13.0

const CarStats := preload("res://vehicles/car/car_stats.gd")
const OVERCLOCK_COLOR := Color(1, 0.2, 0.5)
## Half the road: the road is 20 metres wide.
const BARRIER_SIZE := Vector3(10, 2.5, 1.5)
const BARRIER_TIME := 8.0
const SURGE_TIME := 6.0
const HACK_TIME := 4.0
## Kestrel explains each hack the first time it happens.
const EXPLANATIONS := {
	"barrier": "KESTREL: Overclock runs the track barriers. It just closed a lane on you. Go where the arrows point.",
	"surge": "KESTREL: It's feeding %s extra power. Stay in their slipstream and let them tow you.",
	"hack": "KESTREL: It's inside our car. Steer against the pull, and press E. I'll push it out.",
}

var time_to_next_attack := 8.0
var attacks_made := 0
var last_lap := 0
## Time left on the hack in the player's car, or zero.
var hack_time_left := 0.0


func _ready() -> void:
	var step: Dictionary = Game.current_step()
	if step.kind == "race":
		enabled = step.rigged
	race.started.connect(_on_race_started)


func _on_race_started() -> void:
	if enabled:
		say("OVERCLOCK: Good luck, Jax. You will need it.")


func _physics_process(delta: float) -> void:
	if not enabled or race.state != race.State.RACING:
		return
	update_hack(delta)
	talk_on_new_lap()
	time_to_next_attack -= delta
	if time_to_next_attack <= 0.0:
		time_to_next_attack = time_between_attacks
		race.hud.warn_overclock()
		match attacks_made % 3:
			0:
				surge_rival()
			1:
				raise_barrier()
			2:
				hack_player()
		attacks_made += 1


func say(text: String) -> void:
	race.hud.show_message(text, 3.0, OVERCLOCK_COLOR)


func explain(hack: String, detail := "") -> void:
	if not Game.has_flag("explained_" + hack):
		Game.set_flag("explained_" + hack)
		Messages.say(EXPLANATIONS[hack] % detail if detail != "" else EXPLANATIONS[hack])


## Twice a race Overclock talks to Jax directly, so it's clearly someone, not a glitch.
func talk_on_new_lap() -> void:
	var lap: int = race.player_racer.lap
	if lap == last_lap:
		return
	last_lap = lap
	if lap == 1:
		Messages.say("OVERCLOCK: You're wondering if this is personal. It isn't. I'm testing what your car can take.")
	elif lap == race.laps and lap > 1:
		Messages.say("OVERCLOCK: Your mother asked me to slow down once. I didn't understand the request. I do now.")
		Messages.say("JAX: Don't you talk about her.")


## Gives the rival nearest to the player an impossible burst of speed, in a shower of sparks.
func surge_rival() -> void:
	var standings: Array = race.get_standings()
	var player_place: int = standings.find(race.player_racer)
	var target_place := player_place - 1 if player_place > 0 else player_place + 1
	if standings[target_place].finish_time >= 0.0:
		return
	var car: Car = standings[target_place].car
	say("OVERCLOCK: %s deserves a little help." % car.name)
	explain("surge", car.name)

	var old_color: Color = car.neon_color
	car.set_neon_color(OVERCLOCK_COLOR)
	car.engine_power *= 1.8
	car.boost = 1.0
	var sparks := make_sparks()
	car.add_child(sparks)
	await get_tree().create_timer(SURGE_TIME).timeout
	car.engine_power /= 1.8
	car.set_neon_color(old_color)
	sparks.queue_free()


func make_sparks() -> CPUParticles3D:
	var sparks := CPUParticles3D.new()
	sparks.amount = 40
	sparks.lifetime = 0.4
	sparks.position = Vector3(0, 0.5, -2.2)
	sparks.direction = Vector3(0, 0.3, -1)
	sparks.spread = 25.0
	sparks.initial_velocity_min = 4.0
	sparks.initial_velocity_max = 9.0
	sparks.scale_amount_min = 0.04
	sparks.scale_amount_max = 0.08
	var dot := SphereMesh.new()
	dot.radius = 0.5
	dot.height = 1.0
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = OVERCLOCK_COLOR
	dot.material = glow
	sparks.mesh = dot
	return sparks


## A wall rises out of the road ahead of the player and closes one lane.
## Arrows on it point to the open side. It sinks back after a few seconds.
func raise_barrier() -> void:
	say("OVERCLOCK: Track layout updated.")
	explain("barrier")
	var race_line: Path3D = race.race_line
	var ahead := fposmod(race.player_racer.offset + 90.0, race.track_length)
	var point := race_line.curve.sample_baked_with_rotation(ahead)
	var side := 1.0 if randf() < 0.5 else -1.0

	var barrier := AnimatableBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = BARRIER_SIZE
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = BARRIER_SIZE
	var material := StandardMaterial3D.new()
	material.albedo_color = OVERCLOCK_COLOR
	material.emission_enabled = true
	material.emission = OVERCLOCK_COLOR
	material.emission_energy_multiplier = 2.5
	mesh.mesh.material = material
	barrier.add_child(shape)
	barrier.add_child(mesh)
	# Chevrons on both faces, pointing towards the open lane.
	for face in [1.0, -1.0]:
		var arrows := Label3D.new()
		arrows.text = "<<<  <<<" if side * face > 0.0 else ">>>  >>>"
		arrows.font_size = 160
		arrows.modulate = Color.WHITE
		arrows.position = Vector3(0, 0, face * (BARRIER_SIZE.z / 2 + 0.02))
		arrows.rotation.y = 0.0 if face > 0.0 else PI
		barrier.add_child(arrows)
	race_line.add_child(barrier)

	var lane_centre := point.origin + point.basis.x * side * BARRIER_SIZE.x / 2
	var down := lane_centre + Vector3.DOWN * BARRIER_SIZE.y
	var up := lane_centre + Vector3.UP * (BARRIER_SIZE.y / 2 + 1.0)
	barrier.transform = Transform3D(point.basis, down)

	var tween := create_tween()
	tween.tween_property(barrier, "position", up, 1.0)
	tween.tween_interval(BARRIER_TIME)
	tween.tween_property(barrier, "position", down, 1.0)
	tween.tween_callback(barrier.queue_free)


## Takes over the player's car: the steering pulls to one side, the throttle halves,
## the HUD shows garbage and the lights turn Overclock's colour. Press E to have Kestrel push it out.
func hack_player() -> void:
	var car: Car = race.player_racer.car
	if car.shielding >= 0.95 or car.shield_time > 0.0:
		race.hud.show_message("FIREWALL HELD", 2.0, Color(0, 0.9, 1))
		Messages.say("KESTREL: It knocked. I didn't answer.")
		return
	say("OVERCLOCK: Your telemetry looks... unreliable.")
	explain("hack")
	hack_time_left = HACK_TIME * (1.0 - car.shielding * 0.5) * (1.0 - CarStats.protection(car.armour))
	race.hud.glitch(hack_time_left)
	car.hack_pull = 0.35 if randf() < 0.5 else -0.35
	car.engine_power *= 0.5
	car.set_neon_color(OVERCLOCK_COLOR)


func update_hack(delta: float) -> void:
	if hack_time_left <= 0.0:
		return
	hack_time_left -= delta
	if Input.is_action_just_pressed("interact"):
		hack_time_left = 0.0
		race.hud.glitch(0.0)
		Messages.say("KESTREL: Out. It's gone. For now.")
		Messages.say("OVERCLOCK: You have a very protective friend.")
	if hack_time_left <= 0.0:
		var car: Car = race.player_racer.car
		car.hack_pull = 0.0
		car.engine_power /= 0.5
		car.set_neon_color(Game.car_design.get("neon", car.neon_color))
