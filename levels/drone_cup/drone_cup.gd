extends Node3D
## Act 3, "Wings": Kestrel's first body, a small combat drone, in Moxie's Underground Drone
## Cup in the Pit. The player flies Kestrel: [W A S D] to fly, [Space] up, [Ctrl] down,
## [Shift] to dash, dragging with the right mouse button to aim and the left mouse button to fire.
## Three rounds, each with one more of the league's drones, which circle the ring and fire slow red bolts.
## If Kestrel is knocked out twice, Kestrel asks for more armour and gets it.
## The drone flies and fights with the parts and paint chosen in the garage.
## A bout from the fight board (Game.side_bout) is a single round against that opponent.

const PROPS := preload("res://cutscene/cutscene_props.gd")
const RigStats := preload("res://garage/rig_stats.gd")
const MAGENTA := Color(1, 0.1, 0.55)
const CYAN := Color(0, 0.9, 1)
## The middle of the ring in the Pit, at flying height.
const RING := Vector3(0, 2.5, 4)
const BOLT_SPEED := 30.0
const ENEMY_BOLT_SPEED := 9.0
const ENEMY_BOLT_DAMAGE := 15.0
const ENEMY_HEALTH := 3
## A shield starts to refill this long after the last hit.
const SHIELD_DELAY := 3.0
const SHIELD_PER_SECOND := 10.0
const ROUNDS := [2, 3, 4]
## A drone this close to the crosshair is what Kestrel shoots at, in radians.
const AIM_HELP := 0.12

static var knockouts := 0

var drone: CharacterBody3D
var camera: Camera3D
var aim_yaw := PI
var aim_pitch := -0.15
## The figures for the drone as built in the garage (see rig_stats.gd).
var stats := RigStats.of("drone", Game.rig)
var max_health: float = stats.health
var health := max_health
var shield: float = stats.shield
var time_since_hit := 0.0
var fire_cooldown := 0.0
var dash_time := 0.0
var round_number := 0
## Each league drone: its body, health, angle around the ring and time until it fires.
var enemies: Array[Dictionary] = []
## Each bolt in the air: its body, direction, and whether Kestrel fired it.
var bolts: Array[Dictionary] = []
var said_first_hit := false
var said_ow := false
var playing := false
## The fight board bout, or {} in the story.
var side: Dictionary = Game.side_bout

@onready var hud: CanvasLayer = $FightHud


func _ready() -> void:
	add_child(Place.make_set("the_pit"))
	add_ring_lights()
	add_crosshair()
	var frame := RigStats.fitted("frame", Game.rig)
	drone = make_drone(Game.drone_design.paint, Game.drone_design.neon, frame.get("size", 1.0))
	add_child(drone)
	drone.position = RING + Vector3(0, 0, -4)
	camera = Camera3D.new()
	camera.fov = 70.0
	add_child(camera)
	camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.retry_pressed.connect(get_tree().reload_current_scene)
	hud.continue_pressed.connect(Game.complete_step if side.is_empty() else Game.leave_side_bout)
	if side.is_empty() and knockouts >= 2:
		max_health *= 1.5
		Messages.say("KESTREL: Can I have a little more armour? I'll be careful with it. ...Thank you.")
	health = max_health
	hud.show_health(health, max_health)
	hud.show_heat(0.0, false)
	hud.show_fighter(fighter_name(), "FLY  W A S D     UP  Space     DOWN  Ctrl     AIM  drag right mouse     FIRE  Left mouse     DASH  Shift")
	show_shield()

	var card := ControlsCard.show_once(self, "controls_drone", "DRONE FLYING", ["drone"])
	if card:
		await card.closed
	if not side.is_empty():
		hud.show_message("UNDERGROUND DRONE CUP\n%s" % side.name, 3.0)
		await get_tree().create_timer(3.0).timeout
		start_round()
		return
	hud.show_message("UNDERGROUND DRONE CUP\nThree rounds. Kestrel flies.", 4.0)
	Messages.show_tip("combat_drone", "[W] [A] [S] [D] to fly, [Space] up, [Ctrl] down, hold the right mouse button and drag to aim, [Left mouse] to fire, [Shift] to dash.")
	Messages.say("KESTREL: Oh. Oh, Jax. Up is so much bigger than I thought.")
	Messages.say("KESTREL: Up. Down. Up. I could do this all day.")
	Messages.say("MOXIE: First AI in the league! Somebody check the rulebook. No, don't. I don't care.")
	await get_tree().create_timer(5.0).timeout
	start_round()


## The story's drone is Kestrel's; a fight board bout is just the one built in the garage.
func fighter_name() -> String:
	return "KESTREL" if side.is_empty() else "YOUR DRONE"


## The league lights the ring so the drones can be seen.
func add_ring_lights() -> void:
	for x: float in [-6.0, 6.0]:
		PROPS.add_light(self, RING + Vector3(x, 4.0, 0), Color(1, 0.92, 0.8), 5.0, 18.0)


## A small drone: a body to fly or shoot at, with the drone's shape on it.
func make_drone(paint: Color, neon: Color, size := 1.0) -> CharacterBody3D:
	var body := CharacterBody3D.new()
	body.collision_layer = 2
	body.collision_mask = 1
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = 0.4
	body.add_child(shape)
	RigStats.build_drone(body, paint, neon, size)
	return body


func start_round() -> void:
	round_number += 1
	var count: int = ROUNDS[round_number - 1] if side.is_empty() else side.drones
	for i in count:
		var enemy := make_drone(RigStats.DEFAULT_DRONE.paint, MAGENTA)
		add_child(enemy)
		var angle := TAU * i / count
		enemy.position = RING + Vector3(cos(angle) * 5.0, 0.5, sin(angle) * 5.0)
		enemies.append({"body": enemy, "health": roundi(side.get("hull", ENEMY_HEALTH) * Game.difficulty().enemy_toughness), "angle": angle, "reload": 2.0 + i})
	if side.is_empty():
		hud.show_message("ROUND %d" % round_number, 2.0)
		Messages.say("MOXIE: Round %d! %d drones in the ring, and one very excited bird!" % [round_number, count])
	else:
		Messages.say("MOXIE: %s in the ring! Money's down, no refunds!" % side.name)
	playing = true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		var sensitivity: float = Game.settings.mouse_sensitivity * 0.001
		var invert := -1.0 if Game.settings.invert_mouse_y else 1.0
		aim_yaw -= event.relative.x * sensitivity
		aim_pitch = clampf(aim_pitch - event.relative.y * sensitivity * invert, -1.2, 1.0)


func _physics_process(delta: float) -> void:
	fly(delta)
	camera.global_position = drone.global_position + aim_basis() * Vector3(0, 0.6, 3.0)
	camera.look_at(drone.global_position + aim_basis() * Vector3(0, 0.3, -6.0))
	if not playing:
		return
	fire_cooldown -= delta
	refill_shield(delta)
	if Input.is_action_pressed("attack_light") and fire_cooldown <= 0.0:
		fire_cooldown = 1.0 / stats.fire_rate
		fire(drone.global_position, drone.global_position.direction_to(aim_point()), true)
	move_enemies(delta)
	move_bolts(delta)


## What the crosshair is on: a league drone close to the middle of the screen, or a point
## far down the middle of it.
func aim_point() -> Vector3:
	var forward := -camera.global_basis.z
	for enemy in enemies:
		var at: Vector3 = enemy.body.global_position
		if camera.global_position.direction_to(at).angle_to(forward) < AIM_HELP:
			return at
	return camera.global_position + forward * 14.0


func add_crosshair() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.add_theme_font_size_override("font_size", 36)
	crosshair.add_theme_color_override("font_color", CYAN)
	crosshair.add_theme_color_override("font_outline_color", Color.BLACK)
	crosshair.add_theme_constant_override("outline_size", 6)
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.grow_horizontal = Control.GROW_DIRECTION_BOTH
	crosshair.grow_vertical = Control.GROW_DIRECTION_BOTH
	layer.add_child(crosshair)


func aim_basis() -> Basis:
	return Basis.from_euler(Vector3(aim_pitch, aim_yaw, 0))


## Flying is relative to where Kestrel is aiming, kept level.
func fly(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var flat := Basis(Vector3.UP, aim_yaw)
	var direction := flat * Vector3(input.x, 0, input.y)
	if Input.is_action_pressed("jump"):
		direction.y += 1.0
	if Input.is_physical_key_pressed(KEY_CTRL):
		direction.y -= 1.0
	if Messages.is_busy():
		direction = Vector3.ZERO
	dash_time -= delta
	if Input.is_action_just_pressed("dodge") and direction != Vector3.ZERO:
		dash_time = 0.2
	var speed: float = stats.dash if dash_time > 0.0 else stats.speed
	drone.velocity = drone.velocity.lerp(direction.normalized() * speed, minf(8.0 * delta, 1.0))
	drone.move_and_slide()
	drone.position.y = clampf(drone.position.y, 0.6, 7.0)
	drone.rotation.y = aim_yaw


func fire(from: Vector3, direction: Vector3, from_kestrel: bool) -> void:
	var bolt := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 0.1 if from_kestrel else 0.18
	ball.height = ball.radius * 2.0
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = CYAN if from_kestrel else MAGENTA
	ball.material = glow
	bolt.mesh = ball
	add_child(bolt)
	bolt.global_position = from + direction * 0.6
	bolts.append({"body": bolt, "direction": direction, "from_kestrel": from_kestrel, "life": 3.0})
	if from_kestrel:
		Sound.play("item_use", -14.0, 1.6)


## The league's drones circle the ring, bobbing, and fire at Kestrel now and then.
func move_enemies(delta: float) -> void:
	for enemy in enemies:
		enemy.angle += delta * 0.5
		var body: Node3D = enemy.body
		var target := RING + Vector3(cos(enemy.angle) * 5.0, sin(enemy.angle * 3.0) * 1.2, sin(enemy.angle) * 5.0)
		body.position = body.position.lerp(target, minf(2.0 * delta, 1.0))
		if body.position.distance_to(drone.position) > 0.5:
			body.look_at(drone.global_position)
		enemy.reload -= delta
		if enemy.reload <= 0.0:
			var reload: float = side.get("reload", 3.0)
			enemy.reload = randf_range(reload - 0.5, reload + 1.0)
			fire(body.global_position, body.global_position.direction_to(drone.global_position), false)


func move_bolts(delta: float) -> void:
	for bolt in bolts.duplicate():
		var body: Node3D = bolt.body
		body.global_position += bolt.direction * (BOLT_SPEED if bolt.from_kestrel else ENEMY_BOLT_SPEED) * delta
		bolt.life -= delta
		var hit := false
		if bolt.from_kestrel:
			for enemy in enemies:
				if body.global_position.distance_to(enemy.body.global_position) < 0.6:
					hit_enemy(enemy)
					hit = true
					break
		elif body.global_position.distance_to(drone.global_position) < 0.5:
			hit_kestrel()
			hit = true
		if hit or bolt.life <= 0.0:
			bolts.erase(bolt)
			body.queue_free()


func hit_enemy(enemy: Dictionary) -> void:
	enemy.health -= int(stats.damage)
	Sound.play("punch", -8.0, 1.4)
	if enemy.health > 0:
		return
	enemies.erase(enemy)
	enemy.body.queue_free()
	Sound.play("enemy_down", -4.0)
	if not said_first_hit and side.is_empty():
		said_first_hit = true
		Messages.say("KESTREL: I did that. I want that written down somewhere permanent.")
	if enemies.is_empty():
		round_won()


func hit_kestrel() -> void:
	time_since_hit = 0.0
	var damage: float = side.get("bolt", ENEMY_BOLT_DAMAGE) * Game.difficulty().enemy_damage * (1.0 - stats.armour)
	var blocked := minf(shield, damage)
	shield -= blocked
	health -= damage - blocked
	hud.show_health(health, max_health)
	show_shield()
	Sound.play("glitch", -8.0)
	if not said_ow and side.is_empty():
		said_ow = true
		Messages.say("KESTREL: Ow. Is that what that is? Ow.")
	if health <= 0.0:
		knocked_out()


func refill_shield(delta: float) -> void:
	time_since_hit += delta
	if time_since_hit > SHIELD_DELAY and shield < stats.shield:
		shield = minf(stats.shield, shield + SHIELD_PER_SECOND * delta)
		show_shield()


## The shield's charge is shown beside Kestrel's name, if a shield is fitted.
func show_shield() -> void:
	if stats.shield > 0.0:
		hud.show_fighter("%s   SHIELD %d" % [fighter_name(), shield])


func round_won() -> void:
	playing = false
	clear_bolts()
	if not side.is_empty():
		finish_side(true)
		return
	if round_number >= ROUNDS.size():
		win()
		return
	Messages.say("MOXIE: The bird wins the round! Reload the ring!")
	await get_tree().create_timer(3.0).timeout
	start_round()


func clear_bolts() -> void:
	for bolt in bolts:
		bolt.body.queue_free()
	bolts.clear()


func win() -> void:
	knockouts = 0
	var prize: int = Game.fight_won()
	Messages.say("KESTREL: Jax. Can I have more of me? Not more of me. More bodies. Small ones. A team.")
	Messages.say("JAX: ...Let me think about it.")
	Messages.say("KESTREL: You're already thinking about it. Your pupils did the thing.")
	await get_tree().create_timer(6.0).timeout
	hud.show_results("DRONE CUP CHAMPIONS", "Three rounds, and the first AI in the league won all of them. Kestrel would like this written down somewhere permanent.",
			"+%d credits" % prize, true)


func finish_side(won: bool) -> void:
	playing = false
	clear_bolts()
	var reward := Game.finish_side_bout(won)
	await get_tree().create_timer(2.0).timeout
	var text := "%s is down. Moxie counts out your winnings." % side.name if won else "%s wins. Moxie keeps the entry fee." % side.name
	hud.show_results("YOU WIN" if won else "KNOCKED OUT", text, reward, won, true)


func knocked_out() -> void:
	if not side.is_empty():
		finish_side(false)
		return
	playing = false
	knockouts += 1
	clear_bolts()
	hud.show_results("KNOCKED OUT", "Kestrel's drone is down. Kestrel is fine. Kestrel would like to go again.", "", false)
