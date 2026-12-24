extends Node
## Act 5's Build route: one drive in a car the Globe can't draw. GLOBE STABILITY drops as
## the player drives, and the circuit comes apart into wireframe: the grandstand first, then
## the trackside, then the sky. Added to the race when its step has "build".

## How far the car has to go to empty the bar, in metres.
const DISTANCE := 1200.0
## What breaks as the bar passes each level: [level, names in the circuit, what is said].
const BREAKS := [
	[0.7, "Stand,Spectators", "KESTREL: The grandstand is rendering as wireframe. It can't keep up with you."],
	[0.4, "Street,Neon,Pillar,Gantry,WallNeon,CenterLine,TrackLook", "KESTREL: There goes the pit wall. Don't slow down."],
	[0.0, "City", "KESTREL: And there goes the sky."],
]

var race: Node
var stability := 1.0
var broken := 0
var bar := ProgressBar.new()
var wire := ShaderMaterial.new()


func _ready() -> void:
	wire.shader = Shader.new()
	wire.shader.code = "shader_type spatial;\nrender_mode wireframe, unshaded, cull_disabled;\nvoid fragment() { ALBEDO = vec3(0.3, 1.0, 1.0); }"
	var layer := CanvasLayer.new()
	add_child(layer)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_CENTER_TOP)
	column.offset_left = -220.0
	column.offset_right = 220.0
	column.offset_top = 110.0
	layer.add_child(column)
	var title := Label.new()
	title.text = "GLOBE STABILITY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.3, 1, 1))
	column.add_child(title)
	bar.max_value = 1.0
	bar.step = 0.0
	bar.value = 1.0
	bar.custom_minimum_size = Vector2(440, 18)
	column.add_child(bar)


func _physics_process(delta: float) -> void:
	if race.state != race.State.RACING or broken == BREAKS.size():
		return
	stability = maxf(stability - race.player_racer.car.get_speed() * delta / DISTANCE, 0.0)
	bar.value = stability
	if stability <= BREAKS[broken][0]:
		break_up(BREAKS[broken])
		broken += 1
		if broken == BREAKS.size():
			finish()


func break_up(stage: Array) -> void:
	Sound.play("glitch", -4.0)
	Messages.say(stage[2])
	var circuit: Node = race.get_parent()
	# The sky goes last, with the city under it.
	if broken == BREAKS.size() - 1:
		var environment: Environment = circuit.get_node("WorldEnvironment").environment.duplicate()
		environment.background_mode = Environment.BG_COLOR
		environment.background_color = Color(0.01, 0.02, 0.04)
		environment.fog_enabled = false
		environment.volumetric_fog_enabled = false
		circuit.get_node("WorldEnvironment").environment = environment
	for part: String in stage[1].split(","):
		for node in circuit.find_children("*%s*" % part, "", true, false):
			for mesh in node.find_children("*", "GeometryInstance3D", true, false) + [node]:
				if mesh is GeometryInstance3D:
					mesh.material_override = wire


func finish() -> void:
	race.state = race.State.FINISHED
	var car: Car = race.player_racer.car
	car.player_controlled = false
	car.throttle = 0.0
	car.steer_input = 0.0
	car.wants_boost = false
	await get_tree().create_timer(3.0).timeout
	Messages.say("KESTREL: It can't keep up with you. That's a crack. A big one.")
	race.hud.show_results("GLOBE STABILITY: BROKEN", "A crack in the Globe.")
