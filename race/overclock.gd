extends Node
## Overclock rigs the race. It boosts rivals, shifts barriers onto the track and
## hacks the player's car. Better shielding on the player's parts weakens the hacks.
## Only active when the story marks the race as rigged.

@export var race: Node
@export var enabled := false
@export var time_between_attacks := 13.0

const OVERCLOCK_COLOR := Color(1, 0.2, 0.5)
const BARRIER_SIZE := Vector3(7, 2.5, 1.5)

var time_to_next_attack := 8.0
var attacks_made := 0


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
	time_to_next_attack -= delta
	if time_to_next_attack <= 0.0:
		time_to_next_attack = time_between_attacks
		match attacks_made % 3:
			0:
				surge_rival()
			1:
				shift_barrier()
			2:
				hack_player()
		attacks_made += 1


func say(text: String) -> void:
	race.hud.show_message(text, 3.0, OVERCLOCK_COLOR)


## Gives the rival nearest to the player an impossible burst of speed.
func surge_rival() -> void:
	var standings: Array = race.get_standings()
	var player_place: int = standings.find(race.player_racer)
	var target_place := player_place - 1 if player_place > 0 else player_place + 1
	var car: Car = standings[target_place].car
	say("OVERCLOCK: %s deserves a little help." % car.name)

	var old_color: Color = car.neon_color
	car.set_neon_color(OVERCLOCK_COLOR)
	car.engine_power *= 1.8
	car.boost = 1.0
	await get_tree().create_timer(5.0).timeout
	car.engine_power /= 1.8
	car.set_neon_color(old_color)


## Slides a barrier across part of the track ahead of the player, then pulls it away.
func shift_barrier() -> void:
	say("OVERCLOCK: Track layout updated.")
	var race_line: Path3D = race.race_line
	var curve := race_line.curve
	var ahead := fposmod(race.player_racer.offset + 140.0, race.track_length)
	var point := curve.sample_baked_with_rotation(ahead)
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
	race_line.add_child(barrier)

	var hidden_spot := point.origin + point.basis.x * side * 14.0 + Vector3.UP * BARRIER_SIZE.y / 2
	var blocking_spot := point.origin + point.basis.x * side * 5.0 + Vector3.UP * BARRIER_SIZE.y / 2
	barrier.transform = Transform3D(point.basis, hidden_spot)

	var tween := create_tween()
	tween.tween_property(barrier, "position", blocking_spot, 1.5)
	tween.tween_interval(6.0)
	tween.tween_property(barrier, "position", hidden_spot, 1.5)
	tween.tween_callback(barrier.queue_free)


## Hijacks the player's Flux: less power and scrambled telemetry for a few seconds.
func hack_player() -> void:
	var car: Car = race.player_racer.car
	if car.shielding >= 0.95 or car.shield_time > 0.0:
		race.hud.show_message("FIREWALL HELD", 2.0, Color(0, 0.9, 1))
		return
	say("OVERCLOCK: Your telemetry looks... unreliable.")
	var duration := 4.0 * (1.0 - car.shielding)
	race.hud.glitch(duration)
	car.engine_power *= 0.5
	await get_tree().create_timer(duration).timeout
	car.engine_power /= 0.5
