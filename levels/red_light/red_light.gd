extends Node3D
## Act 3, "Red Light": a hijacked Helix delivery truck drives itself down Kettle Street
## towards a bus stop. Jax, in the suit, has to get alongside and hit it with Volt [V]
## three times. There's no losing: if Jax is too slow, the truck swerves into a parked
## car short of the bus stop instead.

const ARENA := preload("res://levels/arena/arena.gd")
const PROPS := preload("res://cutscene/cutscene_props.gd")
const TRUCK_START := Vector3(-60, 0, 9)
const TRUCK_SPEED := 5.0
## Past this point on the street the truck swerves into the parked car, if it's still going.
const SWERVE_AT := 30.0
const PARKED_CAR := Vector3(34, 0, 13.6)
const VOLT_RANGE := 4.5
const VOLT_COOLDOWN := 0.6
const HITS_NEEDED := 3

var truck: Node3D
var speed := 0.0
var hits := 0
var over := false
var volt_cooldown := 0.0
var said_miss := false
var said_bus_stop := false
var player: Player

@onready var hud: CanvasLayer = $FightHud


func _ready() -> void:
	player = ARENA.set_up_suit_fight(self, Vector3(-52, 0.4, 12), -PI / 2.0)
	hud.continue_pressed.connect(Game.complete_step)
	hud.show_health(100.0, 100.0)
	add_truck()
	add_bus_stop()

	hud.show_message("RED LIGHT\nStop the truck.", 4.0)
	Messages.say("KESTREL: It's doing ninety through a school zone. Get alongside.")
	Messages.say("KESTREL: The truck runs on a Helix cell. Volt scrambles Helix cells. Get alongside and press [V].")
	Messages.show_tip("volt_suit", "[W A S D] Move  ·  [Shift] Dodge  ·  [Space] Jump  ·  [V] Volt blast (get close). It stalls hijacked machines.")
	await get_tree().create_timer(2.0).timeout
	speed = TRUCK_SPEED


## A white Helix delivery truck with a red-magenta dashboard, driving itself.
func add_truck() -> void:
	truck = PROPS.car({"paint": "#e8e8ec", "neon": "#ff1a8c"})
	truck.scale = Vector3.ONE * 1.3
	truck.position = TRUCK_START
	truck.rotation.y = PI / 2.0
	add_child(truck)
	var sign_label := PROPS.floating_text("HELIX DELIVERY", Color(1, 0.1, 0.55), 0.006)
	sign_label.position = Vector3(0, 1.9, 0)
	truck.add_child(sign_label)
	truck.add_child(PROPS.point_light(Color(1, 0.1, 0.55), 2.0, 5.0))


## Eleven people waiting under a glass shelter at the far end of the street.
func add_bus_stop() -> void:
	var stop := Node3D.new()
	stop.position = Vector3(46, 0.15, 17)
	add_child(stop)
	PROPS.add_box(stop, Vector3(5, 2.4, 0.05), Vector3(0, 1.2, 1.2), Color(0.55, 0.75, 0.85))
	PROPS.add_box(stop, Vector3(5.2, 0.1, 2.6), Vector3(0, 2.45, 0), Color(0.3, 0.32, 0.36))
	var sign_label := PROPS.floating_text("BUS  ·  KETTLE & 9TH", Color(1, 0.8, 0.35), 0.006)
	sign_label.position = Vector3(0, 2.8, -1.2)
	stop.add_child(sign_label)


func _process(delta: float) -> void:
	volt_cooldown -= delta
	if over:
		return
	truck.position.x += speed * delta
	var distance := flat_distance()
	if hits == 0 and distance > 8.0:
		hud.show_objective("CATCH THE TRUCK")
	else:
		hud.show_objective("HIT IT WITH VOLT [V]  %d / %d" % [hits, HITS_NEEDED])
	if truck.position.x > 15.0 and not said_bus_stop:
		said_bus_stop = true
		Messages.say("KESTREL: Bus stop, 300 metres. Eleven people. Jax.")
	if truck.position.x >= SWERVE_AT:
		swerve()


func flat_distance() -> float:
	return Vector2(truck.position.x - player.position.x, truck.position.z - player.position.z).length()


# V fires Volt here, instead of changing the camera.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("camera_view"):
		get_viewport().set_input_as_handled()
		fire_volt()


func fire_volt() -> void:
	if over or volt_cooldown > 0.0:
		return
	volt_cooldown = VOLT_COOLDOWN
	Sound.play_at("shock_fire", player.global_position, -2.0)
	flash(player, Color(0, 0.9, 1))
	if flat_distance() > VOLT_RANGE:
		if not said_miss:
			said_miss = true
			Messages.say("KESTREL: Closer. Volt only reaches a few metres. You have to be right next to it.")
		return
	hits += 1
	speed *= 0.65
	flash(truck, Color(0, 0.9, 1))
	Sound.play("glitch", -4.0)
	match hits:
		1:
			Messages.say("KESTREL: Its engine flickered. Two more.")
		2:
			Messages.say("DRIVER: Help me! I can't stop it! I can't-")
		_:
			stop_truck()


## A short burst of light, for a Volt blast going off or landing.
func flash(on: Node3D, color: Color) -> void:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 6.0
	light.omni_range = 5.0
	light.position.y = 1.2
	on.add_child(light)
	var fade := create_tween()
	fade.tween_property(light, "light_energy", 0.0, 0.4)
	fade.tween_callback(light.queue_free)


func stop_truck() -> void:
	over = true
	hud.show_objective("")
	Messages.say("The truck stalls short of the bus stop. The driver falls out, sobbing.")
	Messages.say("DRIVER: It wasn't me. Tell them it wasn't me.")
	Messages.say("JAX: I know. I saw.")
	await get_tree().create_timer(6.0).timeout
	hud.show_results("TRUCK STOPPED", "It stalled short of the bus stop. Six people were hurt at the crossing. Nobody died.", "", true)


## Too slow: the truck swerves into a parked car, and the bus stop is spared.
func swerve() -> void:
	over = true
	hud.show_objective("")
	var crash := create_tween()
	crash.tween_property(truck, "position", Vector3(PARKED_CAR.x - 4.0, 0, PARKED_CAR.z - 0.6), 0.8)
	crash.parallel().tween_property(truck, "rotation:y", PI / 2.0 - 0.5, 0.8)
	await crash.finished
	Sound.play_at("heavy_hit", truck.global_position, 0.0)
	Messages.say("KESTREL: Six hurt. Nobody dead. It could've been worse.")
	Messages.say("JAX: Don't.")
	await get_tree().create_timer(5.0).timeout
	hud.show_results("TRUCK STOPPED", "It hit a parked car short of the bus stop. Six people were hurt at the crossing. Nobody died.", "", true)
