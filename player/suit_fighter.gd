extends Node
## Jax in the Mark One suit: light and heavy attacks, parry, grab, health and heat.
## Added as a child named "Fighter" of the Player in the garage fight.
## Movement, jumping and dodging come from the Player itself.

signal health_changed(health: float, max_health: float)
signal heat_changed(heat: float, overheated: bool)
signal defeated
signal finisher_done
## For the suit test, which counts good dodges and parries.
signal dodged_hit
signal parried_hit

const RigStats := preload("res://garage/rig_stats.gd")
const LIGHT_HEAT := 4.0
const HEAVY_HEAT := 18.0
const GRAB_DAMAGE := 60.0
## How long after pressing parry a hit counts as parried.
const PARRY_WINDOW := 0.3
const OVERHEAT_STALL := 2.5
## The suit patches itself once Jax hasn't been hit for a few seconds.
const REGEN_DELAY := 3.0
const REGEN_PER_SECOND := 4.0
## How far away the suit looks for an enemy to turn towards.
const LOCK_ON_RANGE := 9.0

## The figures for the suit as built in the garage (see rig_stats.gd).
var stats := RigStats.of("suit", Game.rig)
var max_health: float = stats.health
var health := max_health
var heat := 0.0
var overheated_time := 0.0
var attack_cooldown := 0.0
var parry_time := 0.0
var time_since_attack := 0.0
var light_hits := 0
var light_combo := 0
var alive := true
var time_since_hit := 0.0
## Damage taken is multiplied by this. Lowered if the player keeps losing.
var damage_taken_scale := 1.0
var lock_on_marker: MeshInstance3D
## Marr's augments fitted to Jax (never to the Pit robot), from rig_stats.gd.
var augments: Array[String] = []
var double_jumped := false
var was_airborne := false
var was_dodging := false
## The Weakness Lens's [Tab] view: a mark on every enemy showing where to hit them.
var weak_points_shown := false

@onready var player: Player = get_parent()


func _ready() -> void:
	# A small cyan ring under the enemy the suit is facing.
	lock_on_marker = MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.55
	ring.outer_radius = 0.65
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(0, 0.9, 1)
	ring.material = glow
	lock_on_marker.mesh = ring
	lock_on_marker.top_level = true
	lock_on_marker.hide()
	add_child(lock_on_marker)
	player.run_speed = stats.speed
	player.dodge_speed = stats.dodge / player.dodge_duration
	player.dodge_cooldown = stats.dodge_wait
	RigStats.paint_suit(player.get_node("Model"), Game.suit_design, Game.rig)
	if player.get_node("Model").scene_file_path.ends_with("jax_suit.tscn"):
		for slot: String in ["aug_arm", "aug_legs", "aug_spine", "aug_eyes"]:
			augments.append(Game.rig.get(slot, RigStats.standard(slot)))
	# A bruise lasts one fight. The Pit robot uses this script too, but can't be bruised.
	if Game.bruised and player.get_node("Model").scene_file_path.ends_with("jax_suit.tscn"):
		max_health *= Game.BRUISED_HEALTH
		health = max_health
		Game.rest()
		Messages.say("KESTREL: You're still bruised from the last one. Careful.")


func _physics_process(delta: float) -> void:
	attack_cooldown -= delta
	parry_time -= delta
	time_since_attack += delta
	time_since_hit += delta
	if alive and time_since_hit > REGEN_DELAY and health < max_health:
		heal(REGEN_PER_SECOND * delta)
	update_lock_on(delta)
	update_augments()
	update_weak_points()
	if overheated_time > 0.0:
		overheated_time -= delta
		player.can_move = overheated_time <= 0.0
	# The heat sinks cool the suit once Jax stops attacking for a moment.
	if time_since_attack > 0.8 and heat > 0.0:
		heat = maxf(0.0, heat - stats.cooling * delta)
		heat_changed.emit(heat_percent(), overheated_time > 0.0)

	if not alive or overheated_time > 0.0 or Messages.is_busy() or get_tree().paused:
		return
	if Input.is_action_just_pressed("attack_light"):
		attack(false)
	elif Input.is_action_just_pressed("attack_heavy"):
		attack(true)
	elif Input.is_action_just_pressed("parry"):
		parry_time = PARRY_WINDOW * (1.5 if "weakness_lens" in augments else 1.0)
		player.model.play_action("Sword_Block", 0.05, 1.6)
	elif Input.is_action_just_pressed("grab"):
		grab()


## Spring Servos' second jump, and the Frost Spine shedding heat on a dodge.
func update_augments() -> void:
	if player.is_on_floor():
		double_jumped = false
	# Only in the air already, so the press that leaves the ground isn't counted twice.
	elif was_airborne and "spring_servos" in augments and not double_jumped and player.can_move and Input.is_action_just_pressed("jump"):
		double_jumped = true
		player.velocity.y = player.jump_velocity
		player.model.play_action("DoubleJump", 0.05, 1.5)
	was_airborne = not player.is_on_floor()
	if "frost_spine" in augments and player.is_dodging() and not was_dodging and heat > 0.0:
		heat = maxf(0.0, heat - 25.0)
		heat_changed.emit(heat_percent(), overheated_time > 0.0)
	was_dodging = player.is_dodging()


## [Tab] shows each enemy's seam: what will hurt it most right now.
func update_weak_points() -> void:
	if "weakness_lens" not in augments:
		return
	Messages.show_tip("weak_points", "Press [Tab] to see the weak points. Everything has a seam.")
	if Input.is_action_just_pressed("codex"):
		weak_points_shown = not weak_points_shown
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		var mark: Label3D = enemy.get_node_or_null("WeakPoint")
		if not mark:
			mark = Label3D.new()
			mark.name = "WeakPoint"
			mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			mark.no_depth_test = true
			mark.font_size = 64
			mark.pixel_size = 0.004
			mark.outline_size = 16
			enemy.add_child(mark)
		mark.visible = weak_points_shown and enemy.state != "dead"
		var seam := weak_point(enemy.state)
		mark.text = seam[0]
		mark.modulate = seam[1]
		mark.position.y = seam[2]


## What to do to an enemy in this state, as [words, colour, height of the mark].
static func weak_point(state: String) -> Array:
	match state:
		"windup":
			return ["◇ PARRY", Color(1, 0.7, 0.1), 1.45]
		"locked":
			return ["◆ ARM  ×2", Color(1, 0.3, 0.3), 1.45]
		"stagger":
			return ["◆ GRAB [E]", Color(0.4, 1, 0.5), 1.2]
	return ["◆ SEAM: HEAVY", Color(0, 0.9, 1), 1.2]


## Turns the suit towards the nearest enemy while Jax isn't walking somewhere,
## so the player never has to aim.
func update_lock_on(delta: float) -> void:
	var target := nearest_enemy(LOCK_ON_RANGE)
	lock_on_marker.visible = target != null and alive
	if not target:
		return
	lock_on_marker.global_position = target.global_position + Vector3(0, 0.05, 0)
	var swinging := "weakness_lens" in augments and target.state == "windup"
	(lock_on_marker.mesh as TorusMesh).material.albedo_color = Color(1, 0.7, 0.1) if swinging else Color(0, 0.9, 1)
	var walking := Input.get_vector("move_left", "move_right", "move_forward", "move_back") != Vector2.ZERO
	if alive and not walking and not player.is_dodging():
		player.face_towards(target.global_position - player.global_position, delta)


func attack(heavy: bool) -> void:
	if attack_cooldown > 0.0 or player.is_dodging():
		return
	var target := nearest_enemy(4.0)
	if target:
		player.face_towards(target.global_position - player.global_position, 1.0)
	time_since_attack = 0.0
	if heavy:
		attack_cooldown = 0.8
		player.model.play_action(["Melee_Hook", "Melee_Uppercut"].pick_random(), 0.05, 1.3)
		add_heat(HEAVY_HEAT)
		# The heavy blow lands partway through the swing.
		await get_tree().create_timer(0.3).timeout
		if hit_in_front(stats.heavy, true, 2.4):
			Sound.play_at("heavy_hit", player.global_position, 0.0, randf_range(0.9, 1.1))
	else:
		attack_cooldown = 0.32
		light_combo += 1
		player.model.play_action("Punch_Jab" if light_combo % 2 else "Punch_Cross", 0.05, 1.6)
		add_heat(LIGHT_HEAT)
		if hit_in_front(stats.light, false, 2.0):
			Sound.play_at("punch", player.global_position, -2.0, randf_range(0.9, 1.2))
			light_hits += 1
			if light_hits == 3:
				Messages.show_tip("fight_heavy", "[Right mouse] or [K] for a heavy attack. Heavies stagger Wardens.")


## Damages every enemy in front of Jax within reach. Returns true if anything was hit.
func hit_in_front(amount: float, heavy: bool, reach: float) -> bool:
	var hit_any := false
	# The Purge Sigil etched on the armour.
	if Game.has_flag("etch_purge") and not augments.is_empty():
		amount *= 1.2
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.state == "dead":
			continue
		var offset := (enemy.global_position - player.global_position) * Vector3(1, 0, 1)
		if offset.length() <= reach and player.get_facing().dot(offset.normalized()) > 0.3:
			enemy.take_hit(amount, heavy)
			hit_any = true
			if heavy and "volt_fist" in augments:
				chain_lightning(enemy, amount * 0.5)
			if enemy.is_staggered() and enemy.kind != "vey":
				Messages.show_tip("fight_grab", "Press [E] to grab a staggered enemy.")
	return hit_any


## The Volt Fist: a heavy blow jumps on to anyone standing near the one it hit.
func chain_lightning(from: Enemy, amount: float) -> void:
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy != from and enemy.state != "dead" and enemy.global_position.distance_to(from.global_position) < 4.0:
			enemy.take_hit(amount, false)


func grab() -> void:
	var target := nearest_enemy(2.2)
	if not target or not target.is_staggered():
		return
	player.face_towards(target.global_position - player.global_position, 1.0)
	player.model.play_action("Melee_Knee", 0.05, 1.2)
	time_since_attack = 0.0
	attack_cooldown = 0.9
	target.take_hit(GRAB_DAMAGE, true)
	Sound.play_at("heavy_hit", player.global_position, 2.0, 0.8)
	finisher_done.emit()


func nearest_enemy(within: float) -> Enemy:
	var best: Enemy = null
	var best_distance := within
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		var distance := enemy.global_position.distance_to(player.global_position)
		if enemy.state != "dead" and distance < best_distance:
			best = enemy
			best_distance = distance
	return best


## Kestrel patches the suit between waves.
func heal(amount: float) -> void:
	health = minf(max_health, health + amount)
	health_changed.emit(health, max_health)


func add_heat(amount: float) -> void:
	heat = minf(stats.heat_limit, heat + amount * Game.difficulty().heat)
	if heat_percent() >= 75.0:
		Messages.show_tip("fight_heat", "Heavy moves build heat. Overheat and the suit stalls. Back off to cool.")
	if heat >= stats.heat_limit:
		overheated_time = OVERHEAT_STALL
		heat = stats.heat_limit * 0.6
		player.can_move = false
		player.model.play_action("Idle_Tired", 0.1)
		Sound.play("overheat", -4.0)
		Messages.say("KESTREL: Heat's critical. Back off. Let the sinks breathe.")
	heat_changed.emit(heat_percent(), overheated_time > 0.0)


## How full the heat bar is, from 0 to 100. A bigger heat limit fills more slowly.
func heat_percent() -> float:
	return heat / stats.heat_limit * 100.0


## Called by an enemy whose attack reaches Jax.
func take_hit(amount: float, attacker: Node3D) -> void:
	var close := attacker.global_position.distance_to(player.global_position) < 3.5
	if alive and player.is_dodging():
		dodged_hit.emit()
		return
	if not alive:
		return
	if parry_time > 0.0 and close and attacker is Enemy:
		attacker.parried()
		Sound.play_at("parry", player.global_position, 0.0)
		player.model.play_action("Sword_Block", 0.02, 2.0)
		Messages.show_tip("fight_parried", "Parried! A parried enemy is open. Hit it, or [E] to grab a Warden.")
		parried_hit.emit()
		return
	time_since_hit = 0.0
	health = maxf(0.0, health - amount * Game.difficulty().enemy_damage * damage_taken_scale * (1.0 - stats.armour))
	Sound.play_at("punch", player.global_position, 0.0, 0.7)
	player.model.play_action("Hit_Chest", 0.05, 1.4)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		alive = false
		player.can_move = false
		player.model.play_action("Death01", 0.1)
		defeated.emit()
	elif health < max_health * 0.3:
		Messages.show_tip("fight_low", "KESTREL: Jax, the suit is bleeding. So are you.")
