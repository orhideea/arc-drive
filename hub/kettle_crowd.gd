extends Node3D
## The crowd on Kettle Street: people looking in at the shops and people walking the
## pavements, some under umbrellas. They are the same kind of Person as the cast, with no
## collision, and they keep off the road and away from every door.

const Townsfolk := preload("res://characters/townsfolk.gd")
const PersonScript := preload("res://characters/person.gd")
## People stopped at a shopfront: [x, on the north side, how many].
const GROUPS := [
	[-55.0, true, 1], [-41.0, true, 2], [-36.0, true, 1], [11.6, true, 2], [19.0, true, 1],
	[32.0, true, 2], [46.0, true, 2],
	[-50.0, false, 1], [-34.5, false, 2], [-18.5, false, 2], [0.5, false, 1],
	[18.0, false, 2], [35.5, false, 2], [51.0, false, 1],
]
## Stretches of pavement walked up and down: [west end, east end, z, how many]. They stop
## short of the garage and the noodle stall.
const LANES := [
	[-55.0, -10.0, -1.4, 4], [10.0, 55.0, -1.4, 3], [-55.0, -10.0, 0.3, 1], [10.0, 55.0, 0.3, 2],
	[-55.0, -18.0, 17.3, 2], [-10.0, 55.0, 17.3, 3], [-55.0, -18.0, 18.1, 1], [-10.0, 55.0, 18.1, 2],
]
const STANDING_POSES := ["Idle", "Idle_LookAround", "Idle_Talking", "Idle_FoldArms", "Idle_TalkingPhone"]
const PAVEMENT := 0.15
## People further from the camera than this aren't drawn.
const SEEN_UP_TO := 55.0
## People further than this only move every few frames, which is hard to see and much cheaper.
const SMOOTH_UP_TO := 18.0
const FAR_FRAMES := 4


class Walker:
	var person: PersonScript
	var west: float
	var east: float
	## 1 walking east, -1 walking west.
	var direction: float
	var speed: float


var random := RandomNumberGenerator.new()
var walkers: Array[Walker] = []
var people: Array[PersonScript] = []
var frame := 0


func _ready() -> void:
	random.seed = 41
	add_shoppers()
	add_walkers()


func add_shoppers() -> void:
	for group: Array in GROUPS:
		# Facing the shop, a step back from its counter. A Person faces -Z.
		var turn := 0.0 if group[1] else PI
		var z := -2.75 if group[1] else 18.8
		for i in int(group[2]):
			var person := Townsfolk.make(random)
			if random.randf() < 0.3:
				person.gear += PackedStringArray(["umbrella"])
				person.idle_animation = "Idle"
			else:
				person.idle_animation = STANDING_POSES[random.randi() % STANDING_POSES.size()]
			var x: float = group[0] + (i - (group[2] - 1) / 2.0) * 0.85 + random.randf_range(-0.15, 0.15)
			add_to_street(person, Vector3(x, PAVEMENT, z + random.randf_range(-0.25, 0.25)),
					turn + random.randf_range(-0.7, 0.7))


func add_walkers() -> void:
	for lane: Array in LANES:
		for i in int(lane[3]):
			var walker := Walker.new()
			walker.west = lane[0]
			walker.east = lane[1]
			walker.direction = 1.0 if random.randf() < 0.5 else -1.0
			walker.speed = random.randf_range(0.8, 1.4)
			walker.person = Townsfolk.make(random)
			if random.randf() < 0.4:
				walker.person.gear += PackedStringArray(["umbrella"])
			# Spread along the lane, so they don't set off in a bunch.
			var at := Vector3(lerpf(lane[0], lane[1], (i + random.randf()) / lane[3]), PAVEMENT, lane[2])
			add_to_street(walker.person, at, -walker.direction * PI / 2.0)
			walker.person.play_loop("Walk", 0.0, walker.speed / PersonScript.WALK_SPEED)
			walkers.append(walker)


func add_to_street(person: PersonScript, at: Vector3, turn: float) -> void:
	person.position = at
	person.rotation.y = turn
	add_child(person)
	person.scale = Vector3.ONE * random.randf_range(0.93, 1.05)
	for part: GeometryInstance3D in person.find_children("*", "GeometryInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.visibility_range_end = SEEN_UP_TO
	# Moved on by hand in _process, and not all in step.
	person.animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	person.animation_player.advance(random.randf() * 3.0)
	people.append(person)


func _process(delta: float) -> void:
	# A cutscene's street has no player. Only the people at the shops stay, so that no one
	# stands frozen in front of the camera.
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if not player and not walkers.is_empty():
		for walker in walkers:
			people.erase(walker.person)
			walker.person.queue_free()
		walkers.clear()
	for walker in walkers:
		walk(walker, player, delta)
	animate(delta)


func walk(walker: Walker, player: Node3D, delta: float) -> void:
	var person := walker.person
	# Stop and wait rather than walk into the player.
	var ahead := (player.global_position.x - person.position.x) * walker.direction
	if ahead > 0.0 and ahead < 1.4 and absf(player.global_position.z - person.position.z) < 0.9:
		person.play_loop("Idle")
		return
	person.play_loop("Walk", 0.2, walker.speed / PersonScript.WALK_SPEED)
	person.position.x += walker.direction * walker.speed * delta
	if person.position.x > walker.east:
		walker.direction = -1.0
	elif person.position.x < walker.west:
		walker.direction = 1.0
	person.rotation.y = -walker.direction * PI / 2.0


## Moves everyone's animation on: smoothly close to the camera, in fewer steps further off.
func animate(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	frame += 1
	for i in people.size():
		var away := people[i].global_position.distance_to(camera.global_position)
		if away < SMOOTH_UP_TO:
			people[i].animation_player.advance(delta)
		elif away < SEEN_UP_TO and (frame + i) % FAR_FRAMES == 0:
			people[i].animation_player.advance(delta * FAR_FRAMES)
