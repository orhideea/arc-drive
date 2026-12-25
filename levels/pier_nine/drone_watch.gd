extends Node3D
## Act 2, Kade's side job: Helix drones patrol Pier Nine at night. Each shines a red beam on
## the ground showing exactly what it sees; containers block it. While Jax stands in the red
## the ALERT meter fills, and out of it the meter drains. A full meter means starting again.
## Take the crate and get back to the fence to be paid. [V] jams the nearest drone, once.
## Added to the place with a "stealth" entry in story/places.json.

const PROPS := preload("res://cutscene/cutscene_props.gd")
const RigStats := preload("res://garage/rig_stats.gd")
const RED := Color(1, 0.08, 0.1)
## How far a drone sees, and how wide each side of its cone is, in radians.
const SIGHT_RANGE := 9.0
const SIGHT_HALF_ANGLE := 0.55
## The height sight is checked at: a container hides Jax, a kerb doesn't.
const SIGHT_HEIGHT := 1.0
const BEAM_RAYS := 24
const ALERT_PER_SECOND := 0.8
const CALM_PER_SECOND := 0.35
const JAM_TIME := 5.0
const SLOWED := 0.7

## Kept between tries, so the offer of an easier patrol comes after two of them.
static var fails := 0

var place: Node3D
var info: Dictionary
var drones: Array[Dictionary] = []
var alert := 0.0
var carrying := false
var jam_used := false
var speed_scale := 1.0
var crate: Node3D
var crate_spot: Interactable
var meter: ProgressBar
var meter_label: Label


func _ready() -> void:
	name = "DroneWatch"
	place = get_parent()
	info = place.data.stealth
	for patrol: Dictionary in info.drones:
		drones.append(make_drone(patrol))
	add_crate()
	add_meter()
	reset()
	Messages.show_tip("sightlines", "The red beams are what the drones can see. Stay out of them, or the alert level rises.")
	if fails >= 2:
		offer_slower_patrol()


func make_drone(patrol: Dictionary) -> Dictionary:
	var body := Node3D.new()
	add_child(body)
	RigStats.build_drone(body, Color(0.82, 0.84, 0.88), RED, 1.8)
	var cone := MeshInstance3D.new()
	cone.mesh = ImmediateMesh.new()
	# Light, not a solid shape: it adds its red to whatever is behind it, and each corner
	# says how strong it is there.
	var red := StandardMaterial3D.new()
	red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	red.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	red.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	red.vertex_color_use_as_albedo = true
	red.cull_mode = BaseMaterial3D.CULL_DISABLED
	cone.material_override = red
	add_child(cone)
	var lens := OmniLight3D.new()
	lens.light_color = RED
	lens.light_energy = 1.5
	lens.omni_range = 3.0
	lens.position.y = -0.3
	body.add_child(lens)
	var points: Array = patrol.path.map(func(point: Array) -> Vector3: return Vector3(point[0], 0, point[1]))
	return {"body": body, "cone": cone, "path": points, "speed": float(patrol.speed), "at": Vector3.ZERO,
			"next": 1, "yaw": 0.0, "jammed": 0.0}


func add_crate() -> void:
	crate = Node3D.new()
	add_child(crate)
	crate.position = place.to_vector(info.crate)
	PROPS.add_box(crate, Vector3(0.9, 0.6, 0.6), Vector3(0, 0.3, 0), Color(0.82, 0.84, 0.88))
	PROPS.add_box(crate, Vector3(0.92, 0.08, 0.62), Vector3(0, 0.4, 0), Color(1, 0.15, 0.55), 2.0)
	var label := PROPS.floating_text("HELIX CELLS", Color(1, 0.3, 0.6), 0.004)
	label.position = Vector3(0, 0.95, 0)
	crate.add_child(label)
	crate_spot = place.add_spot(info.crate, "Take the crate")
	crate_spot.position.y = 1.0
	crate_spot.interacted.connect(take_crate)


## The ALERT meter at the top of the screen, shown only while there is something to worry about.
func add_meter() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_CENTER_TOP)
	column.offset_left = -220.0
	column.offset_right = 220.0
	column.offset_top = 215.0
	layer.add_child(column)
	meter_label = Label.new()
	meter_label.text = "ALERT"
	meter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	meter_label.add_theme_font_size_override("font_size", 26)
	meter_label.add_theme_color_override("font_color", RED)
	column.add_child(meter_label)
	meter = ProgressBar.new()
	meter.max_value = 1.0
	meter.step = 0.0
	meter.show_percentage = false
	meter.custom_minimum_size = Vector2(440, 16)
	var fill := StyleBoxFlat.new()
	fill.bg_color = RED
	meter.add_theme_stylebox_override("fill", fill)
	column.add_child(meter)


## Back to the start of the job: Jax at the fence, the crate where it was, the drones at theirs.
func reset() -> void:
	alert = 0.0
	carrying = false
	jam_used = false
	crate.show()
	crate_spot.show()
	for drone in drones:
		drone.at = drone.path[0]
		drone.next = 1
		drone.jammed = 0.0
		var to_next: Vector3 = drone.path[1] - drone.path[0]
		drone.yaw = atan2(to_next.x, to_next.z)
	var player: Player = place.player
	player.global_position = place.to_vector(place.data.spawn)
	player.velocity = Vector3.ZERO


func _physics_process(delta: float) -> void:
	var seen := false
	var player: Player = place.player
	for drone in drones:
		move(drone, delta)
		draw_beam(drone)
		seen = seen or sees(drone, player.global_position)
	if not player.can_move or Messages.in_conversation:
		seen = false
	# With the Ward Sigil etched on, drones lose track of Jax faster.
	var calm := CALM_PER_SECOND * (1.6 if Game.has_flag("etch_ward") else 1.0)
	alert = clampf(alert + (ALERT_PER_SECOND if seen else -calm) * delta, 0.0, 1.0)
	meter.value = alert
	meter.visible = alert > 0.0
	meter_label.visible = alert > 0.0
	if carrying:
		crate.global_position = player.global_position + Vector3(0, 1.9, 0)
	if alert >= 1.0:
		spotted()


## Flies the patrol, turning smoothly to look where it is going.
func move(drone: Dictionary, delta: float) -> void:
	if drone.jammed > 0.0:
		drone.jammed -= delta
	else:
		var target: Vector3 = drone.path[drone.next]
		var to_target: Vector3 = target - drone.at
		drone.at = drone.at.move_toward(target, drone.speed * speed_scale * delta)
		if to_target.length() < 0.1:
			drone.next = (drone.next + 1) % drone.path.size()
		else:
			drone.yaw = rotate_toward(drone.yaw, atan2(to_target.x, to_target.z), 1.6 * speed_scale * delta)
	drone.body.position = drone.at + Vector3(0, 3.6 + sin(Time.get_ticks_msec() / 300.0) * 0.08, 0)
	# The drone model faces -Z.
	drone.body.rotation.y = drone.yaw + PI
	drone.cone.visible = drone.jammed <= 0.0


## How far a drone can see along a direction before a container is in the way.
func sight_length(from: Vector3, direction: Vector3) -> float:
	var start := Vector3(from.x, SIGHT_HEIGHT, from.z)
	var query := PhysicsRayQueryParameters3D.create(start, start + direction * SIGHT_RANGE, 1, [place.player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return SIGHT_RANGE if hit.is_empty() else start.distance_to(hit.position)


func sees(drone: Dictionary, point: Vector3) -> bool:
	if drone.jammed > 0.0:
		return false
	var offset: Vector3 = (point - drone.at) * Vector3(1, 0, 1)
	var forward := Vector3(sin(drone.yaw), 0, cos(drone.yaw))
	if offset.length() > SIGHT_RANGE or offset.length() < 0.01 or forward.angle_to(offset) > SIGHT_HALF_ANGLE:
		return false
	return sight_length(drone.at, offset.normalized()) >= offset.length()


## A beam from the drone's eye down to the ground, with a bright rim where it lands. The red
## on the ground stops at whatever stops the drone's sight, so it never lies.
func draw_beam(drone: Dictionary) -> void:
	var mesh: ImmediateMesh = drone.cone.mesh
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var eye: Vector3 = drone.body.position + Vector3(0, -0.15, 0)
	var ground: Vector3 = drone.at + Vector3(0, 0.05, 0)
	var edge: Array[Vector3] = []
	for i in BEAM_RAYS + 1:
		var angle: float = drone.yaw + lerpf(-SIGHT_HALF_ANGLE, SIGHT_HALF_ANGLE, float(i) / BEAM_RAYS)
		var direction := Vector3(sin(angle), 0, cos(angle))
		edge.append(ground + direction * sight_length(drone.at, direction))
	for i in BEAM_RAYS:
		# The lit patch on the ground, its rim, and the far side of the beam.
		add_triangle(mesh, [ground, edge[i], edge[i + 1]], [0.14, 0.22, 0.22])
		var inner := edge[i].move_toward(ground, 0.18)
		var next_inner := edge[i + 1].move_toward(ground, 0.18)
		add_triangle(mesh, [inner, edge[i], edge[i + 1]], [0.8, 0.8, 0.8])
		add_triangle(mesh, [inner, edge[i + 1], next_inner], [0.8, 0.8, 0.8])
		add_triangle(mesh, [eye, edge[i], edge[i + 1]], [0.16, 0.02, 0.02])
	# Its two sides.
	for end: Vector3 in [edge[0], edge[BEAM_RAYS]]:
		add_triangle(mesh, [eye, ground, end], [0.22, 0.04, 0.06])
	mesh.surface_end()


## One triangle of the beam, with how strong the red is at each corner.
func add_triangle(mesh: ImmediateMesh, corners: Array, strengths: Array) -> void:
	for i in 3:
		mesh.surface_set_color(Color(RED, strengths[i]))
		mesh.surface_add_vertex(corners[i])


func take_crate() -> void:
	if carrying or not crate_spot.visible:
		return
	carrying = true
	crate_spot.hide()
	Sound.play("pickup", -4.0)
	Messages.say("KESTREL: Got it. Heavy. Now back to the fence, and stay out of the red.")


## Where the marker points and what the HUD says.
func next_step() -> Array:
	if carrying:
		return [place.to_vector(place.data.exit.at), "Get the crate back to the fence without being seen."]
	return [crate.position, "Take the Helix crate at the end of the pier.\nStay out of the red.  [V] jams a drone, once."]


## A full meter: the Wardens are called, and Jax slips away to try again.
func spotted() -> void:
	fails += 1
	Sound.play("glitch", -2.0)
	reset()
	Messages.play_conversation([
		"MOTH: It's seen you! Wardens! Run!",
		"KESTREL: We lost them. The crate's still there, and the drone's forgotten you. Again, slower.",
	])
	if fails >= 2:
		await Messages.conversation_finished
		offer_slower_patrol()


func offer_slower_patrol() -> void:
	if speed_scale < 1.0:
		return
	var card := ChoiceCard.new()
	card.add_text("KESTREL", 34, Color(0.2, 0.9, 1))
	card.add_text("Want me to slow its patrol down?", 22)
	card.add_choice("yes", "YES")
	card.add_choice("no", "NO")
	place.player.can_move = false
	add_child(card)
	if await card.chosen == "yes":
		speed_scale = SLOWED
		Messages.say("KESTREL: Done. It thinks it's running low on charge.")
	place.player.can_move = true


# V jams the nearest drone here, instead of changing the camera.
func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("camera_view"):
		return
	get_viewport().set_input_as_handled()
	if jam_used or not place.player.can_move:
		Messages.say("KESTREL: That was the one Volt charge." if jam_used else "KESTREL: Not now.")
		return
	jam_used = true
	var at: Vector3 = place.player.global_position
	var nearest := drones[0]
	for drone in drones:
		if drone.at.distance_to(at) < nearest.at.distance_to(at):
			nearest = drone
	nearest.jammed = JAM_TIME
	Sound.play("shock_fire", -4.0)
	Messages.say("KESTREL: Jammed. Five seconds. Move.")


## Leaving with the crate is what pays.
func pay_out() -> void:
	if not carrying:
		return
	place.player.can_move = false
	Game.credits += int(info.pay)
	Game.give_part(info.part)
	Game.set_flag(info.flag)
	fails = 0
	Sound.play("pickup", -2.0)
	Messages.play_conversation(info.done_lines)
	await Messages.conversation_finished
