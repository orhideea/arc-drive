extends Node3D
## Act 2's Wave 1, "Glitch", on Kettle Street: each time Jax walks the street, one thing
## misbehaves and somebody says something about it, so it isn't mistaken for a bug.

const PROPS := preload("res://cutscene/cutscene_props.gd")
const JAX := preload("res://characters/jax.tscn")
const MAGENTA := Color(1, 0.1, 0.55)
## How far Jax has to walk before the glitch starts.
const WALK_BEFORE := 7.0
const BILLBOARD := Vector3(24, 4, 19.05)
const CROSSING_LIGHT := Vector3(12, 0.15, -1.3)
const LINES := [
	["DELIVERY RIDER: That's the third time today. It's like the whole street takes a breath and holds it."],
	["KID: Mum, the sign turned into the racer!", "MOTHER: Signs don't do that, love. Come on."],
	["AUNTIE SHU: Forty years I've crossed this street whenever I liked. Now the lights decide when I get my lunch."],
	["KESTREL: That parked car is looking at you. I'm sorry, there isn't a better way to put it."],
]

## Kept between visits, so each walk down the street shows the next glitch.
static var next_glitch := randi()

var player: Player
var start: Vector3
var started := false


func _ready() -> void:
	player = get_parent().get_node("Player")
	start = player.position


func _process(_delta: float) -> void:
	if started or not player.can_move or Messages.is_busy():
		return
	if player.position.distance_to(start) > WALK_BEFORE:
		play(next_glitch % LINES.size())
		next_glitch += 1


func play(which: int) -> void:
	started = true
	Sound.play("glitch", -8.0)
	match which:
		0:
			wave_the_lights()
		1:
			show_face()
		2:
			hold_red_light()
		3:
			wake_parked_car()
	for line: String in LINES[which]:
		Messages.say(line)


## The street lights go out and come back in a slow wave from one end to the other.
func wave_the_lights() -> void:
	for light: OmniLight3D in get_parent().find_children("*", "OmniLight3D", true, false):
		if str(get_parent().get_path_to(light)).begins_with("Garage"):
			continue
		var energy := light.light_energy
		var tween := light.create_tween()
		tween.tween_interval((light.global_position.x + 60.0) / 60.0)
		for breath in 3:
			tween.tween_property(light, "light_energy", 0.0, 0.5)
			tween.tween_property(light, "light_energy", energy, 0.5)
			tween.tween_interval(0.8)


## Jax's face fills the Helix billboard in red-magenta, twice, for half a second.
func show_face() -> void:
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.size = Vector2i(640, 360)
	add_child(viewport)
	var face: Node3D = JAX.instantiate()
	viewport.add_child(face)
	var camera := Camera3D.new()
	camera.fov = 22.0
	viewport.add_child(camera)
	# People face -Z, so the camera stands in front of them on that side.
	camera.look_at_from_position(Vector3(0, 1.66, -1.9), Vector3(0, 1.62, 0))
	var light := OmniLight3D.new()
	light.position = Vector3(0.6, 1.9, -0.9)
	light.light_color = MAGENTA
	light.light_energy = 3.0
	viewport.add_child(light)

	var screen := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(9.6, 5.4)
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_color = Color(1.6, 0.45, 0.9)
	look.albedo_texture = viewport.get_texture()
	quad.material = look
	screen.mesh = quad
	screen.position = BILLBOARD
	screen.rotation.y = PI
	screen.visible = false
	add_child(screen)

	var tween := create_tween()
	tween.tween_interval(0.3)
	for flash in 2:
		tween.tween_callback(screen.show)
		tween.tween_callback(Sound.play.bind("glitch", -10.0))
		tween.tween_interval(0.5)
		tween.tween_callback(screen.hide)
		tween.tween_interval(1.6)


## A crossing light that stays red for a minute with nothing coming.
func hold_red_light() -> void:
	var pole := Node3D.new()
	pole.position = CROSSING_LIGHT
	add_child(pole)
	PROPS.add_box(pole, Vector3(0.14, 3.0, 0.14), Vector3(0, 1.5, 0), Color(0.2, 0.22, 0.26))
	PROPS.add_box(pole, Vector3(0.45, 1.1, 0.35), Vector3(0, 3.3, 0), Color(0.12, 0.12, 0.14))
	var red := PROPS.add_box(pole, Vector3(0.28, 0.28, 0.06), Vector3(-0.2, 3.62, 0), Color(1, 0.05, 0.05), 4.0)
	red.rotation.y = PI / 2.0
	var glow := PROPS.add_light(pole, Vector3(-0.6, 3.5, 0), Color(1, 0.1, 0.1), 3.0, 7.0)
	var tween := create_tween()
	tween.tween_interval(60.0)
	tween.tween_callback(red.hide)
	tween.tween_callback(glow.hide)


## A parked car's alarm goes off, then its headlights turn slowly to follow Jax.
func wake_parked_car() -> void:
	var car: Node3D = get_parent().get_node("ParkedCars/Parked2")
	var eyes := SpotLight3D.new()
	eyes.light_color = Color(1, 0.95, 0.9)
	eyes.light_energy = 12.0
	eyes.spot_range = 30.0
	eyes.spot_angle = 16.0
	add_child(eyes)
	eyes.global_position = car.global_position + Vector3(0, 1.3, 0)
	for side: float in [-0.6, 0.6]:
		PROPS.add_box(eyes, Vector3(0.3, 0.12, 0.08), Vector3(side, -0.55, -2.2), Color(1, 0.95, 0.85), 5.0)
	var alarm := create_tween().set_loops(8)
	alarm.tween_callback(Sound.play_at.bind("countdown", car.global_position, -4.0, 1.6))
	alarm.tween_property(eyes, "light_energy", 2.0, 0.25)
	alarm.tween_property(eyes, "light_energy", 12.0, 0.25)
	var follow := create_tween()
	follow.tween_method(func(_time: float) -> void:
		var there := eyes.global_position.direction_to(player.global_position + Vector3.UP)
		var turned := eyes.quaternion.slerp(Basis.looking_at(there).get_rotation_quaternion(), 0.04)
		eyes.quaternion = turned, 0.0, 1.0, 30.0)
	follow.tween_callback(eyes.queue_free)
