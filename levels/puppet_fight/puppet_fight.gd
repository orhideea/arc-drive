extends Node3D
## Act 4's fights against puppets: people whose Helix implants Overclock has taken over.
## Jax fights in the suit as usual, but [V] fires a purge pulse that freezes the implants
## of puppets nearby for a few seconds, and holding [E] by a frozen puppet cures them.
## A cured puppet is an ally saved; one knocked out is an ally lost.
## Kestrel's squad can be ordered about with [1] follow, [2] hold here and [3] attack.
##
## Mercy, Lights Out, the Siege and the roof extend this script. Used as it is, it plays
## the "waves" listed in the story step, such as fighting up the Helix Tower atrium.

const ARENA := preload("res://levels/arena/arena.gd")
const PLAYER := preload("res://player/player.tscn")
const CHASE_CAMERA := preload("res://camera/chase_camera.tscn")
const SUIT := preload("res://characters/jax_suit.tscn")
const FIGHTER := preload("res://player/suit_fighter.gd")
const PURGE_RADIUS := 4.5
const PURGE_COOLDOWN := 0.8
const FROZEN_TIME := 5.0
const CURE_TIME := 1.5
const CURE_REACH := 2.4
const ATTACK_TOKENS := 2
const SQUAD_INTERVAL := 4.0
const SQUAD_REACH := 9.0
const CYAN := Color(0, 0.9, 1)
const MAGENTA := Color(1, 0.1, 0.55)

var player: Player
var fighter: Node
var free_tokens := ATTACK_TOKENS
## Puppets whose implants are frozen, and how many seconds they stay frozen.
var frozen := {}
var cure_progress := 0.0
var purge_cooldown := 0.0
var last_health := 100.0
var allies_saved := 0
var allies_lost := 0
var enemies_left := 0
var wave := -1
var over := false
var squad_on := false
## "follow", "hold" or "attack".
var squad_mode := "follow"
var squad_hold_point := Vector3.ZERO
var squad_time := 0.0
var squad_drones: Array[Node3D] = []

@onready var hud: CanvasLayer = $FightHud


## Used as it is: the story step gives the stage, where Jax starts, and the waves.
func _ready() -> void:
	var step: Dictionary = Game.current_step()
	set_up(step.stage, Place.to_vector(step.start), deg_to_rad(step.get("facing", 0.0)))
	hud.show_message(step.get("title", ""), 4.0)
	await get_tree().create_timer(3.0).timeout
	next_wave()


## Puts Jax in the suit on a stage: "street" for Kettle Street, or a place from places.json.
func set_up(stage: String, start: Vector3, facing: float) -> void:
	if stage == "street":
		player = ARENA.set_up_suit_fight(self, start, facing)
	else:
		add_child(Place.make_set(stage))
		player = PLAYER.instantiate()
		player.get_node("Model").free()
		var suit: Node3D = SUIT.instantiate()
		suit.name = "Model"
		player.add_child(suit)
		var suit_fighter: Node = FIGHTER.new()
		suit_fighter.name = "Fighter"
		player.add_child(suit_fighter)
		player.position = start
		player.rotation.y = facing
		player.space_dodges = true
		add_child(player)
		player.get_node("Reach").collision_mask = 0
		var camera: Node3D = CHASE_CAMERA.instantiate()
		camera.target = player
		camera.follow_facing_always = true
		camera.recenter_delay = 0.6
		add_child(camera)
	fighter = player.get_node("Fighter")
	fighter.health_changed.connect(_on_health_changed)
	fighter.heat_changed.connect(hud.show_heat)
	fighter.defeated.connect(lose)
	hud.retry_pressed.connect(get_tree().reload_current_scene)
	hud.continue_pressed.connect(_on_continue_pressed)
	if squad_on:
		add_squad()


func _on_continue_pressed() -> void:
	Game.complete_step()


## The next of the step's waves, or the end of the fight.
func next_wave() -> void:
	var waves: Array = Game.current_step().waves
	wave += 1
	if wave >= waves.size():
		win(Game.current_step().get("done_title", "CLEARED"), Game.current_step().get("done_text", ""))
		return
	start_wave(waves[wave])


## Each wave lists its enemies as [kind, x, z], with an objective and lines for the radio.
func start_wave(info: Dictionary) -> void:
	hud.show_objective(info.objective)
	for line: String in info.get("lines", []):
		Messages.say(line)
	for spot: Array in info.enemies:
		spawn(spot[0], Vector3(spot[1], 0.3, spot[2]))


## Adds an enemy. A puppet can be given its own clothes (colours by property name),
## or someone else's body entirely, such as Pip's.
func spawn(kind: String, at: Vector3, outfit := {}, body: PackedScene = null) -> Enemy:
	var enemy := Enemy.create(kind)
	if body:
		enemy.get_node("Model").free()
		var model: Node3D = body.instantiate()
		model.name = "Model"
		enemy.add_child(model)
	for property: String in outfit:
		enemy.get_node("Model").set(property, Color.html(outfit[property]))
	enemy.arena = self
	enemy.player = player
	enemy.died.connect(_on_enemy_died)
	add_child(enemy)
	enemy.global_position = at
	enemies_left += 1
	return enemy


## Called once every enemy in a wave is cured or down.
func wave_cleared() -> void:
	await get_tree().create_timer(2.0).timeout
	if not over:
		fighter.heal(fighter.MAX_HEALTH / 3.0)
		next_wave()


func _on_enemy_died(enemy: Enemy) -> void:
	frozen.erase(enemy)
	if enemy.kind == "puppet":
		allies_lost += 1
		hud.show_message("ALLY LOST", 2.0)
	enemies_left -= 1
	if enemies_left <= 0:
		wave_cleared()


# [V] is the purge pulse in these fights, not the camera view, so it's caught here first.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("camera_view"):
		get_viewport().set_input_as_handled()
		if not over and fighter and fighter.alive:
			purge()


func _unhandled_input(event: InputEvent) -> void:
	if not squad_on or player == null or not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.physical_keycode:
		KEY_1:
			order_squad("follow", "KESTREL: Squad, form on Jax.")
		KEY_2:
			squad_hold_point = player.global_position
			order_squad("hold", "KESTREL: Squad, hold here. Please.")
		KEY_3:
			order_squad("attack", "KESTREL: Squad, Jax's target. Now.")


## Freezes the implant of every puppet close by. Machines just stagger.
func purge() -> void:
	if purge_cooldown > 0.0:
		return
	purge_cooldown = PURGE_COOLDOWN
	player.model.play_action("Interact", 0.05, 2.0)
	Sound.play_at("parry", player.global_position, -4.0, 1.4)
	show_pulse(player.global_position, PURGE_RADIUS)
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.global_position.distance_to(player.global_position) <= PURGE_RADIUS:
			purge_enemy(enemy)


func purge_enemy(enemy: Enemy) -> void:
	if enemy.kind == "puppet":
		freeze(enemy)
	elif enemy.state == "chase" or enemy.state == "windup":
		enemy.release_token()
		enemy.start("stagger")


func freeze(puppet: Enemy) -> void:
	puppet.release_token()
	puppet.start("frozen")
	puppet.glow.light_color = CYAN
	puppet.glow.light_energy = 2.0
	frozen[puppet] = FROZEN_TIME
	Messages.show_tip("cure", "Frozen! Hold [E] next to a frozen puppet to cure them. If you're hit, the cure stops.")


func unfreeze(puppet: Enemy) -> void:
	frozen.erase(puppet)
	puppet.glow.light_color = MAGENTA
	puppet.start("chase")


## A cyan ring that grows from Jax and fades: the purge pulse.
func show_pulse(at: Vector3, radius: float) -> void:
	var ring := MeshInstance3D.new()
	var shape := TorusMesh.new()
	shape.inner_radius = 0.9
	shape.outer_radius = 1.0
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = CYAN
	shape.material = glow
	ring.mesh = shape
	add_child(ring)
	ring.global_position = at + Vector3(0, 0.3, 0)
	var grow := create_tween().set_parallel()
	grow.tween_property(ring, "scale", Vector3.ONE * radius, 0.35)
	grow.tween_property(glow, "albedo_color:a", 0.0, 0.35)
	grow.chain().tween_callback(ring.queue_free)


func _process(delta: float) -> void:
	purge_cooldown -= delta
	for puppet: Enemy in frozen.keys():
		frozen[puppet] -= delta
		if frozen[puppet] <= 0.0:
			unfreeze(puppet)
	update_cure(delta)
	if squad_on:
		update_squad(delta)


## Holding [E] by a frozen puppet fills the cure ring. Letting go starts it again.
func update_cure(delta: float) -> void:
	var target := nearest_frozen()
	if target == null or over or not Input.is_action_pressed("interact"):
		if cure_progress > 0.0:
			cure_progress = 0.0
			hud.show_message("", 0.0)
		return
	cure_progress += delta / CURE_TIME
	frozen[target] = maxf(frozen[target], 0.5)
	var filled := mini(roundi(cure_progress * 10.0), 10)
	hud.show_message("CURING  " + "■".repeat(filled) + "□".repeat(10 - filled), 0.3)
	if cure_progress >= 1.0:
		cure_progress = 0.0
		cure(target)


func nearest_frozen() -> Enemy:
	var best: Enemy = null
	var best_distance := CURE_REACH
	for puppet: Enemy in frozen:
		var distance := puppet.global_position.distance_to(player.global_position)
		if distance < best_distance:
			best = puppet
			best_distance = distance
	return best


## The puppet sits down, themselves again. Subclasses can do more, such as Pip's three cures.
func cure(puppet: Enemy) -> void:
	frozen.erase(puppet)
	puppet.remove_from_group("enemies")
	puppet.state = "dead"
	puppet.collision_layer = 0
	puppet.glow.light_energy = 0.0
	puppet.model.set_pose("GroundSit_Idle")
	allies_saved += 1
	hud.show_message("ALLY SAVED", 2.0)
	Sound.play_at("pickup", puppet.global_position, -4.0)
	enemies_left -= 1
	if enemies_left <= 0:
		wave_cleared()


func _on_health_changed(health: float, max_health: float) -> void:
	hud.show_health(health, max_health)
	# A hit stops the cure.
	if health < last_health:
		cure_progress = 0.0
	last_health = health


## Three small cyan drones that stay with Jax, a spot, or Jax's target, and every few
## seconds freeze a puppet or stagger a machine near where they are.
func add_squad() -> void:
	squad_on = true
	for i in 3:
		var drone := MeshInstance3D.new()
		var body := SphereMesh.new()
		body.radius = 0.12
		body.height = 0.24
		var glow := StandardMaterial3D.new()
		glow.emission_enabled = true
		glow.emission = CYAN
		glow.emission_energy_multiplier = 3.0
		body.material = glow
		drone.mesh = body
		add_child(drone)
		drone.global_position = player.global_position + Vector3(0, 2.2, 0)
		squad_drones.append(drone)


func order_squad(mode: String, line: String) -> void:
	squad_mode = mode
	Messages.say(line)


func squad_focus() -> Vector3:
	match squad_mode:
		"hold":
			return squad_hold_point
		"attack":
			var target: Enemy = fighter.nearest_enemy(SQUAD_REACH)
			if target:
				return target.global_position
	return player.global_position


func update_squad(delta: float) -> void:
	var focus := squad_focus()
	var time := Time.get_ticks_msec() / 1000.0
	for i in squad_drones.size():
		var angle := time * 1.5 + i * TAU / squad_drones.size()
		var spot := focus + Vector3(cos(angle) * 1.6, 2.2 + sin(time * 3.0 + i) * 0.2, sin(angle) * 1.6)
		squad_drones[i].global_position = squad_drones[i].global_position.lerp(spot, minf(4.0 * delta, 1.0))
	squad_time += delta
	if squad_time < SQUAD_INTERVAL:
		return
	squad_time = 0.0
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.global_position.distance_to(focus) <= SQUAD_REACH * 0.6 and not frozen.has(enemy) and enemy.state != "dead":
			show_pulse(enemy.global_position, 1.2)
			purge_enemy(enemy)
			return


## Only a couple of enemies may be mid-attack at once, so the fight stays readable.
func take_attack_token() -> bool:
	if free_tokens <= 0:
		return false
	free_tokens -= 1
	return true


func return_attack_token() -> void:
	free_tokens = mini(free_tokens + 1, ATTACK_TOKENS)


func win(title: String, text: String, reward := "") -> void:
	if over:
		return
	over = true
	hud.hide_boss()
	hud.show_objective("")
	if allies_lost == 0:
		Game.set_flag("saved_everyone_" + Game.current_step().id)
	var counts := "Allies saved: %d    Allies lost: %d" % [allies_saved, allies_lost]
	await get_tree().create_timer(1.5).timeout
	hud.show_results(title, text + "\n\n" + counts, reward, true)


func lose() -> void:
	if over:
		return
	over = true
	await get_tree().create_timer(2.5).timeout
	hud.show_results("SUIT DOWN", "KESTREL: I've patched what I can. Again?", "", false)
