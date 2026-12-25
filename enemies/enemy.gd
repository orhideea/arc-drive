class_name Enemy
extends CharacterBody3D
## A Helix Retrieval fighter in the garage ambush. One script for all three kinds:
## - "trooper": a Warden robot with a stun baton. Walks up, winds up, swings. A heavy hit staggers it.
## - "shock": a Warden with a shock rifle. Keeps its distance and fires a charged bolt after a glowing wind-up.
## - "vey": Corso Vey. Slow, heavy clamp swings. A parried swing locks his arm for two seconds.
## - "dummy": a crash test dummy for the suit test. Stands still and never attacks.
## - "broom": Rook's broom on a drill motor, for the suit test. Stands still and swings
##   every few seconds, glowing first, so the player can practise dodging and parrying.
## - "hex": Overclock's assassin in Act 2. Fast and can't be beaten; the player only has to survive.
## - "puppet": Act 4. A person whose Helix implant Overclock has taken over. Slow, weak swings.
## - "fused": Act 4. Machines Overclock has welded together. Big, slow and hits hard.

signal died(enemy: Enemy)

const MODELS := {
	"trooper": preload("res://characters/trooper.tscn"),
	"shock": preload("res://characters/trooper.tscn"),
	"vey": preload("res://characters/vey.tscn"),
	"dummy": preload("res://characters/warden_white.tscn"),
	"broom": preload("res://characters/warden_white.tscn"),
	"hex": preload("res://characters/hex.tscn"),
	"puppet": preload("res://characters/puppet.tscn"),
	"fused": preload("res://characters/trooper.tscn"),
}
const BOLT := preload("res://enemies/shock_bolt.gd")
const PROPS := preload("res://cutscene/cutscene_props.gd")
const PlaceProps := preload("res://places/place_props.gd")
const MAGENTA := Color(1, 0.1, 0.55)

@export_enum("trooper", "shock", "vey", "dummy", "broom", "hex", "puppet", "fused") var kind := "trooper"

var max_health := 40.0
var health := 40.0
var move_speed := 3.2
var attack_range := 1.8
var damage := 8.0
var windup_time := 0.7
var state := "chase"
var state_time := 0.0
## Set by the arena: only a few enemies may attack at once, so fights stay readable.
var has_attack_token := false
var arena: Node
var player: Player
var attacks_made := 0
var enraged := false
## What the suit test's targets look like, in place of a body.
var rig: Node3D

@onready var model: Person = $Model
@onready var glow: OmniLight3D = $Glow


## Builds an enemy of the given kind with its body, model and wind-up light.
static func create(enemy_kind: String) -> Enemy:
	var enemy := Enemy.new()
	enemy.kind = enemy_kind
	enemy.collision_layer = 2
	enemy.collision_mask = 3
	# Steep enough to walk up the curb and the garage step, like Jax.
	enemy.floor_max_angle = deg_to_rad(60)
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4 if enemy_kind == "vey" else 0.35
	capsule.height = 1.9
	shape.shape = capsule
	shape.position.y = 0.95
	enemy.add_child(shape)
	var body: Person = MODELS[enemy_kind].instantiate()
	body.name = "Model"
	if enemy_kind == "vey":
		body.scale = Vector3.ONE * 1.12
	if enemy_kind == "fused":
		body.scale = Vector3.ONE * 1.5
	enemy.add_child(body)
	var light := OmniLight3D.new()
	light.name = "Glow"
	light.light_color = MAGENTA
	light.light_energy = 0.0
	light.omni_range = 3.0
	light.position.y = 1.4
	enemy.add_child(light)
	return enemy


func _ready() -> void:
	add_to_group("enemies")
	match kind:
		"shock":
			max_health = 30.0
			move_speed = 3.6
			attack_range = 14.0
			damage = 10.0
			windup_time = 1.0
		"vey":
			max_health = 320.0
			move_speed = 2.6
			attack_range = 2.4
			damage = 20.0
			windup_time = 0.9
		"hex":
			max_health = 9999.0
			move_speed = 4.4
			attack_range = 2.0
			damage = 9.0
			windup_time = 0.55
		"puppet":
			max_health = 40.0
			move_speed = 1.8
			attack_range = 1.6
			damage = 4.0
			windup_time = 1.1
		"fused":
			max_health = 220.0
			move_speed = 2.2
			attack_range = 2.6
			damage = 16.0
			windup_time = 1.0
		"dummy", "broom":
			max_health = 9999.0
			move_speed = 0.0
			attack_range = 2.6
			damage = 0.0
			windup_time = 1.0
	health = max_health
	if kind in ["dummy", "broom"]:
		model.hide()
		rig = PROPS.dummy() if kind == "dummy" else PlaceProps.broom_drill()
		add_child(rig)
	model.idle_animation = "Pistol_Idle" if kind == "shock" else "Idle_Shield"


func _physics_process(delta: float) -> void:
	if state == "dead":
		return
	state_time += delta
	if rig:
		move_rig(delta)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0
	var to_player := player.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	var direction := to_player.normalized() if distance > 0.01 else Vector3.ZERO
	var move := Vector3.ZERO

	match state:
		"chase" when kind == "dummy":
			pass
		"chase" when kind == "broom":
			if state_time > 2.0 and distance <= attack_range:
				start("windup")
		"chase":
			# Close in only once it's this enemy's turn to attack.
			if kind != "shock" and distance < 3.5:
				request_token()
			move = get_chase_direction(direction, distance)
			if distance <= attack_range and can_see_player() and request_token():
				start("windup")
		"windup":
			glow.light_energy = 3.0 * minf(state_time / windup_time, 1.0)
			if state_time >= windup_time:
				strike(distance)
		"recover":
			# Shock troopers need longer to recharge their rifles.
			if state_time >= (1.8 if kind == "shock" else 0.9):
				release_token()
				start("chase")
		"stagger", "locked":
			if state_time >= (2.0 if state == "locked" else 1.6):
				start("chase")
		"wait":
			# Standing back on purpose, as Hex does when Jax is nearly down.
			if state_time >= 3.0:
				start("chase")

	face(direction, delta)
	velocity.x = move.x * move_speed
	velocity.z = move.z * move_speed
	move_and_slide()
	model.animate(Vector2(velocity.x, velocity.z).length(), true, delta)


## Troopers and Vey walk straight in. Shock troopers hold a distance of about nine metres.
## Anyone outside the garage heads for the shutter first if the player is inside.
func get_chase_direction(direction: Vector3, distance: float) -> Vector3:
	var player_inside := player.global_position.z < -4.0
	var outside := global_position.z > -3.5
	if player_inside and outside:
		var doorway := Vector3(clampf(global_position.x, -2.0, 2.0), global_position.y, -5.0)
		return global_position.direction_to(doorway) * Vector3(1, 0, 1)
	if kind == "shock":
		if distance < 7.0:
			return -direction
		if distance > 11.0:
			return direction
		return direction.cross(Vector3.UP) * 0.4
	# Waiting for a turn to attack: circle at a short distance instead of crowding in.
	if distance < 3.2 and not has_attack_token:
		return direction.cross(Vector3.UP) * 0.5
	return direction if distance > attack_range * 0.8 else Vector3.ZERO


## The dummy rocks back when staggered; the broom winds back, then swings through.
func move_rig(delta: float) -> void:
	# Props face +Z and people face -Z.
	rig.rotation.y = model.rotation.y + PI
	if kind == "dummy":
		rig.rotation.x = lerp_angle(rig.rotation.x, -0.35 if is_staggered() else 0.0, 10.0 * delta)
		return
	var swing := 0.0
	if state == "windup":
		swing = -2.0
	elif state == "recover":
		swing = 1.4
	var arm: Node3D = rig.get_node("Arm")
	arm.rotation.y = lerp_angle(arm.rotation.y, swing, (18.0 if state == "recover" else 5.0) * delta)


func can_see_player() -> bool:
	return kind != "shock" or absf(player.global_position.z - global_position.z) < 14.0


func request_token() -> bool:
	if not has_attack_token:
		has_attack_token = arena.take_attack_token()
	return has_attack_token


func release_token() -> void:
	if has_attack_token:
		has_attack_token = false
		arena.return_attack_token()


func start(new_state: String) -> void:
	state = new_state
	state_time = 0.0
	glow.light_energy = 0.0
	match new_state:
		"windup":
			model.play_action(windup_animation(), 0.1, 0.6 / windup_time)
			if kind == "shock":
				Sound.play_at("shock_charge", global_position, -6.0)
		"stagger":
			model.play_action("Hit_Knockback", 0.1)
		"locked":
			model.play_action("Idle_Shield_Break", 0.1)


func windup_animation() -> String:
	match kind:
		"shock":
			return "Pistol_Aim_Neutral"
		"vey":
			return "Sword_Heavy_A"
	return "Sword_Regular_A"


func strike(distance: float) -> void:
	attacks_made += 1
	start("recover")
	if kind == "shock":
		model.play_action("Pistol_Shoot", 0.05)
		Sound.play_at("shock_fire", global_position, -2.0)
		var bolt := BOLT.new()
		bolt.target = player
		bolt.damage = damage
		bolt.shooter = self
		get_parent().add_child(bolt)
		bolt.global_position = global_position + Vector3(0, 1.4, 0) + global_basis.z * -0.6
		bolt.direction = (player.global_position + Vector3(0, 1.0, 0) - bolt.global_position).normalized()
		return
	if distance <= attack_range + 0.4 and (facing_player() or kind == "broom"):
		player.get_node("Fighter").take_hit(damage, self)


func facing_player() -> bool:
	var to_player := (player.global_position - global_position) * Vector3(1, 0, 1)
	return (-model.global_basis.z).dot(to_player.normalized()) > 0.5


func face(direction: Vector3, delta: float) -> void:
	if direction == Vector3.ZERO or state in ["windup", "stagger", "locked"]:
		return
	var yaw := atan2(-direction.x, -direction.z)
	model.global_rotation.y = lerp_angle(model.global_rotation.y, yaw, minf(8.0 * delta, 1.0))


## Called when the player's parry catches this enemy's swing.
func parried() -> void:
	release_token()
	start("locked" if kind == "vey" else "stagger")


func is_staggered() -> bool:
	return state in ["stagger", "locked"]


func take_hit(amount: float, heavy: bool) -> void:
	if state == "dead":
		return
	# A locked arm takes double damage: that's the reward for a good parry.
	if state == "locked":
		amount *= 2.0
	health -= amount / Game.difficulty().enemy_toughness
	if kind != "vey" and kind != "hex":
		spark()
	if health <= 0.0:
		die()
		return
	if kind == "vey":
		if not enraged and health < max_health * 0.5:
			enrage()
		return
	if heavy:
		release_token()
		start("stagger")
	elif state == "chase" or state == "recover":
		model.play_action("Hit_Chest", 0.05)


## Wardens are machines: a hit throws sparks, not blood.
func spark() -> void:
	var sparks := CPUParticles3D.new()
	sparks.one_shot = true
	sparks.emitting = true
	sparks.amount = 24
	sparks.lifetime = 0.5
	sparks.explosiveness = 1.0
	sparks.direction = Vector3.UP
	sparks.spread = 70.0
	sparks.initial_velocity_min = 2.0
	sparks.initial_velocity_max = 5.0
	sparks.scale_amount_min = 0.03
	sparks.scale_amount_max = 0.06
	var dot := SphereMesh.new()
	dot.radius = 0.5
	dot.height = 1.0
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(1, 0.75, 0.3)
	dot.material = glow
	sparks.mesh = dot
	sparks.position.y = 1.3
	add_child(sparks)
	sparks.finished.connect(sparks.queue_free)


## Vey's second phase: the arm vents red-magenta and he speeds up.
func enrage() -> void:
	enraged = true
	move_speed = 3.6
	windup_time = 0.6
	damage = 26.0
	glow.light_energy = 2.0
	arena.vey_enraged()


func die() -> void:
	release_token()
	state = "dead"
	collision_layer = 0
	model.play_action("Death01", 0.1)
	Sound.play_at("enemy_down", global_position, -2.0, 0.8 if kind == "vey" else 1.0)
	died.emit(self)
	await get_tree().create_timer(4.0).timeout
	queue_free()
