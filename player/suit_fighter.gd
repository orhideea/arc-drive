extends Node
## Jax in the Mark One suit: light and heavy attacks, parry, grab, health and heat.
## Added as a child named "Fighter" of the Player in the garage fight.
## Movement, jumping and dodging come from the Player itself.

signal health_changed(health: float, max_health: float)
signal heat_changed(heat: float, overheated: bool)
signal defeated
signal finisher_done

const MAX_HEALTH := 100.0
const MAX_HEAT := 100.0
const LIGHT_DAMAGE := 9.0
const HEAVY_DAMAGE := 22.0
const LIGHT_HEAT := 4.0
const HEAVY_HEAT := 18.0
const GRAB_DAMAGE := 60.0
## How long after pressing parry a hit counts as parried.
const PARRY_WINDOW := 0.3
const OVERHEAT_STALL := 2.5

var health := MAX_HEALTH
var heat := 0.0
var overheated_time := 0.0
var attack_cooldown := 0.0
var parry_time := 0.0
var time_since_attack := 0.0
var light_hits := 0
var light_combo := 0
var alive := true

@onready var player: Player = get_parent()


func _physics_process(delta: float) -> void:
	attack_cooldown -= delta
	parry_time -= delta
	time_since_attack += delta
	if overheated_time > 0.0:
		overheated_time -= delta
		player.can_move = overheated_time <= 0.0
	# The heat sinks cool the suit once Jax stops attacking for a moment.
	if time_since_attack > 0.8 and heat > 0.0:
		heat = maxf(0.0, heat - 20.0 * delta)
		heat_changed.emit(heat, overheated_time > 0.0)

	if not alive or overheated_time > 0.0 or Messages.is_busy() or get_tree().paused:
		return
	if Input.is_action_just_pressed("attack_light"):
		attack(false)
	elif Input.is_action_just_pressed("attack_heavy"):
		attack(true)
	elif Input.is_action_just_pressed("parry"):
		parry_time = PARRY_WINDOW
		player.model.play_action("Sword_Block", 0.05, 1.6)
	elif Input.is_action_just_pressed("grab"):
		grab()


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
		if hit_in_front(HEAVY_DAMAGE, true, 2.4):
			Sound.play_at("heavy_hit", player.global_position, 0.0, randf_range(0.9, 1.1))
	else:
		attack_cooldown = 0.32
		light_combo += 1
		player.model.play_action("Punch_Jab" if light_combo % 2 else "Punch_Cross", 0.05, 1.6)
		add_heat(LIGHT_HEAT)
		if hit_in_front(LIGHT_DAMAGE, false, 2.0):
			Sound.play_at("punch", player.global_position, -2.0, randf_range(0.9, 1.2))
			light_hits += 1
			if light_hits == 3:
				Messages.show_tip("fight_heavy", "[Right mouse] or [K] for a heavy attack. Heavies stagger troopers.")


## Damages every enemy in front of Jax within reach. Returns true if anything was hit.
func hit_in_front(amount: float, heavy: bool, reach: float) -> bool:
	var hit_any := false
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.state == "dead":
			continue
		var offset := (enemy.global_position - player.global_position) * Vector3(1, 0, 1)
		if offset.length() <= reach and player.get_facing().dot(offset.normalized()) > 0.3:
			enemy.take_hit(amount, heavy)
			hit_any = true
			if enemy.is_staggered() and enemy.kind != "vey":
				Messages.show_tip("fight_grab", "Press [F] to grab a staggered enemy.")
	return hit_any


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
	health = minf(MAX_HEALTH, health + amount)
	health_changed.emit(health, MAX_HEALTH)


func add_heat(amount: float) -> void:
	heat = minf(MAX_HEAT, heat + amount)
	if heat >= 75.0:
		Messages.show_tip("fight_heat", "Heavy moves build heat. Overheat and the suit stalls. Back off to cool.")
	if heat >= MAX_HEAT:
		overheated_time = OVERHEAT_STALL
		heat = MAX_HEAT * 0.6
		player.can_move = false
		player.model.play_action("Idle_Tired", 0.1)
		Sound.play("overheat", -4.0)
		Messages.say("KESTREL: Heat's critical. Back off. Let the sinks breathe.")
	heat_changed.emit(heat, overheated_time > 0.0)


## Called by an enemy whose attack reaches Jax.
func take_hit(amount: float, attacker: Node3D) -> void:
	if not alive or player.is_dodging():
		return
	var close := attacker.global_position.distance_to(player.global_position) < 3.5
	if parry_time > 0.0 and close and attacker is Enemy:
		attacker.parried()
		Sound.play_at("parry", player.global_position, 0.0)
		player.model.play_action("Sword_Block", 0.02, 2.0)
		Messages.show_tip("fight_parried", "Parried! A parried enemy is open. Hit it, or [F] to grab a trooper.")
		return
	health = maxf(0.0, health - amount)
	Sound.play_at("punch", player.global_position, 0.0, 0.7)
	player.model.play_action("Hit_Chest", 0.05, 1.4)
	health_changed.emit(health, MAX_HEALTH)
	if health <= 0.0:
		alive = false
		player.can_move = false
		player.model.play_action("Death01", 0.1)
		defeated.emit()
	elif health < 30.0:
		Messages.show_tip("fight_low", "KESTREL: Jax, the suit is bleeding. So are you.")
