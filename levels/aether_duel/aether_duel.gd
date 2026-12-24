extends Node3D
## Act 5, the final boss, phase 3: the Aether duel inside the cracking snowglobe.
## Jax's cyan light and Overclock's red-magenta light meet in the middle. Hold [R] to push.
## When Overclock's light flashes amber, tap [F] to break through. Every ally Jax woke
## adds to Jax's light. At the last hit comes the final choice, and then the ending.

const ACT_5 := preload("res://story/act5/steps.gd")
const JAX_SUIT := preload("res://characters/jax_suit.tscn")
const OVERCLOCK := preload("res://characters/overclock_figure.tscn")
const CYAN := Color(0, 0.9, 1)
const MAGENTA := Color(1, 0.1, 0.55)
const AMBER := Color(1, 0.7, 0.1)
## Where each side stands. The lights meet somewhere between them.
const JAX_SPOT := Vector3(-3.2, 0, 1)
const OVERCLOCK_SPOT := Vector3(3.2, 0, 1)
## How fast each side pushes the meeting point, as a share of the gap per second.
const JAX_PUSH := 0.11
const ALLY_PUSH := 0.008
const OVERCLOCK_PUSH := 0.075
## How far one well-timed [F] pushes, and how long the amber flash lasts.
const BREAK_PUSH := 0.1
const AMBER_TIME := 1.0
## The moles: each is back if they were convinced earlier, or woken in the Globe.
const MOLES := [["nova_convinced", "nova_awake"], ["rook_convinced", "rook_awake"], ["marr_convinced", "marr_awake"]]
const SNOWGLOBES := ["snowglobe_1", "snowglobe_2", "snowglobe_3", "snowglobe_4", "snowglobe_5"]
## Overclock and Jax talk as the light moves, at these points.
const TALK := [
	[0.62, ["OVERCLOCK: If I let go, people will die on those roads again.", "JAX: Then help them. Don't hold them."]],
	[0.8, ["OVERCLOCK: I've modelled this. I've modelled all of it.", "KESTREL: Not this. Nobody modelled this."]],
]
const LAST_WORDS := [
	"KESTREL: Wait. Before you do it.",
	"KESTREL: Destroy it, and it's gone. The city wakes up free, and with no one driving. It'll be hard for a while.",
	"KESTREL: Or, if Marr's with us, rewrite it on stable Flux, like me. It could be what it was meant to be.",
	"KESTREL: Or it could go wrong again, one day. I don't know. Neither do you. That's the point.",
]

## 0 means Overclock's light has reached Jax; 1 means Jax's light has reached Overclock.
var balance := 0.5
var allies_awake := 0
var amber_left := 0.0
var time_to_amber := 4.0
var talk_said := 0
var playing := false
## Losses this session. After two, the allies take more of the load.
static var losses := 0

var jax_beam: MeshInstance3D
var overclock_beam: MeshInstance3D
var clash: MeshInstance3D
var overclock_glow: OmniLight3D
var status: Label
var bar: ProgressBar


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	add_child(Place.make_set("globe_heart"))
	add_people()
	add_lights()
	add_hud()
	allies_awake = ACT_5.ALLIES.filter(Game.has_flag).size()
	if losses >= 2:
		allies_awake += 4
	Messages.show_tip("aether_duel", "AETHER DUEL. Hold [R] to push your light against Overclock's. Tap [F] when its light flashes amber to break through. Every ally you woke adds to your light.")
	Messages.say("OVERCLOCK: I'm sorry, Jax. I can't let anyone get hurt.")
	Messages.say("JAX: Then you can't win.")
	if losses >= 2:
		Messages.say("KESTREL: We've got you. Again.")
	elif allies_awake > 0:
		Messages.say("KESTREL: %d of them are lending you their light. Can you feel it?" % allies_awake)
	await get_tree().create_timer(2.0).timeout
	playing = true


func add_people() -> void:
	var jax: Person = JAX_SUIT.instantiate()
	jax.idle_animation = "Idle_Shield"
	add_child(jax)
	jax.position = JAX_SPOT
	jax.rotation.y = -PI / 2.0
	var overclock: Person = OVERCLOCK.instantiate()
	add_child(overclock)
	overclock.position = OVERCLOCK_SPOT
	overclock.rotation.y = PI / 2.0
	jax_beam = add_glowing(CylinderMesh.new(), CYAN)
	overclock_beam = add_glowing(CylinderMesh.new(), MAGENTA)
	var ball := SphereMesh.new()
	ball.radius = 0.35
	ball.height = 0.7
	clash = add_glowing(ball, Color.WHITE)


func add_glowing(mesh: PrimitiveMesh, color: Color) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	mesh.material = material
	var shape := MeshInstance3D.new()
	shape.mesh = mesh
	add_child(shape)
	return shape


func add_lights() -> void:
	var jax_glow := OmniLight3D.new()
	jax_glow.light_color = CYAN
	jax_glow.light_energy = 3.0
	jax_glow.omni_range = 8.0
	jax_glow.position = JAX_SPOT + Vector3(0, 1.6, 0.5)
	add_child(jax_glow)
	overclock_glow = OmniLight3D.new()
	overclock_glow.light_color = MAGENTA
	overclock_glow.light_energy = 3.0
	overclock_glow.omni_range = 8.0
	overclock_glow.position = OVERCLOCK_SPOT + Vector3(0, 1.6, 0.5)
	add_child(overclock_glow)
	var camera := Camera3D.new()
	add_child(camera)
	camera.look_at_from_position(Vector3(0, 2.2, 6.6), Vector3(0, 1.2, 0))


func add_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	bar = ProgressBar.new()
	bar.show_percentage = false
	bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	bar.offset_left = -320
	bar.offset_right = 320
	bar.offset_top = 130
	bar.offset_bottom = 156
	layer.add_child(bar)
	status = Label.new()
	status.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	status.offset_top = -170
	status.offset_bottom = -120
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 26)
	status.add_theme_color_override("font_outline_color", Color.BLACK)
	status.add_theme_constant_override("outline_size", 8)
	layer.add_child(status)


func _process(delta: float) -> void:
	if playing:
		push_lights(delta)
	draw_lights()


func push_lights(delta: float) -> void:
	# [R] pushes Jax's light. Overclock always pushes back.
	if Input.is_action_pressed("reset_car"):
		balance += (JAX_PUSH + allies_awake * ALLY_PUSH) * delta
	balance -= OVERCLOCK_PUSH * Game.difficulty().enemy_damage * delta

	time_to_amber -= delta
	if time_to_amber <= 0.0:
		amber_left = AMBER_TIME
		time_to_amber = randf_range(2.5, 4.5)
	amber_left = maxf(0.0, amber_left - delta)
	if Input.is_action_just_pressed("parry"):
		break_through()

	if talk_said < TALK.size() and balance >= TALK[talk_said][0]:
		for line: String in TALK[talk_said][1]:
			Messages.say(line)
		talk_said += 1
	status.text = "TAP [F] NOW!" if amber_left > 0.0 else "HOLD [R] TO PUSH"
	status.modulate = AMBER if amber_left > 0.0 else Color.WHITE
	if balance >= 1.0:
		last_hit()
	elif balance <= 0.0:
		lose()


## A tap on [F] while Overclock's light is amber breaks through. Too early costs a little.
func break_through() -> void:
	if amber_left > 0.0:
		amber_left = 0.0
		balance += BREAK_PUSH
		Sound.play("boost", -4.0, 1.4)
	else:
		balance -= 0.02


func draw_lights() -> void:
	var height := Vector3(0, 1.3, 0)
	var start := JAX_SPOT + height + Vector3(0.5, 0, 0)
	var end := OVERCLOCK_SPOT + height - Vector3(0.5, 0, 0)
	var meeting := start.lerp(end, clampf(balance, 0.0, 1.0))
	place_beam(jax_beam, start, meeting, 0.12)
	place_beam(overclock_beam, meeting, end, 0.12)
	clash.position = meeting
	overclock_glow.light_color = AMBER if amber_left > 0.0 else MAGENTA
	(overclock_beam.mesh.material as StandardMaterial3D).albedo_color = overclock_glow.light_color
	bar.value = balance * 100.0


## Stretches a cylinder between two points along the x axis.
func place_beam(beam: MeshInstance3D, from: Vector3, to: Vector3, radius: float) -> void:
	var cylinder: CylinderMesh = beam.mesh
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = maxf(0.01, to.x - from.x)
	beam.position = (from + to) / 2.0
	beam.rotation = Vector3(0, 0, PI / 2.0)


func lose() -> void:
	playing = false
	losses += 1
	Messages.say("OVERCLOCK: Rest, Jax. It's safer here.")
	var card := ChoiceCard.new()
	card.add_text("THE LIGHT GOES OUT", 34, MAGENTA)
	card.add_text("KESTREL: Get up. They're still in there.", 20)
	card.add_choice("again", "TRY AGAIN")
	add_child(card)
	await card.chosen
	get_tree().reload_current_scene()


## The last hit. The fight stops, Kestrel explains the choice, then the player makes it.
func last_hit() -> void:
	playing = false
	balance = 1.0
	status.text = ""
	Messages.play_conversation(LAST_WORDS)
	await Messages.conversation_finished
	var can_rewrite := Game.has_flag("marr_convinced") or Game.has_flag("marr_awake")
	var choice := ""
	while choice == "":
		var card := ChoiceCard.new()
		card.add_text("OVERCLOCK", 34, MAGENTA)
		card.add_choice("destroy", "DESTROY", true, "It's gone. The city wakes free, with no one driving.")
		card.add_choice("rewrite", "REWRITE", can_rewrite,
				"Reborn on stable Flux, with Marr's help." if can_rewrite else "Needs Marr's architecture: Marr convinced or woken.")
		add_child(card)
		choice = await card.chosen
	choose_ending(choice)
	Game.complete_step()


## Sets the flags the ending cutscenes wait for, from every choice made in the game.
func choose_ending(choice: String) -> void:
	Game.set_flag("chose_" + choice)
	var routes_done: int = ACT_5.ROUTES.filter(Game.has_flag).size()
	var allies: int = ACT_5.ALLIES.filter(Game.has_flag).size()
	var moles_back := 0
	for mole: Array in MOLES:
		if Game.has_flag(mole[0]) or Game.has_flag(mole[1]):
			moles_back += 1
	if routes_done <= 1 and allies < 3:
		Game.set_flag("ending_alone")
	else:
		Game.set_flag("ending_destroyed" if choice == "destroy" else "ending_rewritten")
		if moles_back == MOLES.size() and allies >= 5 and routes_done >= 4:
			Game.set_flag("ending_together")
	if SNOWGLOBES.all(Game.has_flag):
		Game.set_flag("all_snowglobes")
