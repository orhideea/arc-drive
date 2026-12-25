extends Node3D
## Act 5, inside the Globe: the things it got wrong. Jax's spine glows near a seam,
## [Q] looks closer, and [H] asks Kestrel for a hint. After five minutes without progress
## Kestrel offers one unasked.

## The story steps spent inside the Globe.
const STEPS := ["race_day", "globe_routes", "globe_routes_more"]
## The seams in the Globe's garage and on its Kettle Street. The other places list theirs
## as looks marked "seam" in places.json.
const STREET_SEAMS := [
	{"at": [-7, 1, -11], "lines": [
		"The tool wall has no dent.", "JAX: Rook put their head through that when we were fourteen. It should be right there."]},
	{"at": [6.5, 1, -9], "lines": [
		"The calendar shows the same date on every page.", "KESTREL: It isn't counting days. It doesn't want you to."]},
	{"at": [-7, 1, -15], "lines": [
		"The photo of you and Mum at the Kettle Circuit. The real one is burned at one corner. This one isn't.", "JAX: It even fixed this."]},
	{"at": [-12, 1, -2], "lines": [
		"The snow is falling up.", "KESTREL: That's my favourite mistake."]},
	{"at": [-16, 1, 16], "lines": [
		"AUNTIE SHU: Two for the racer! Everything's free today!",
		"JAX: You've never given anyone anything free in your life.",
		"AUNTIE SHU: Two for the racer! Everything's free today!"]},
	{"at": [20, 1, 8], "lines": [
		"The same couple walks past, laughing at the same joke. A minute later they do it again.", "JAX: Nobody's that happy twice."]},
]
## What Kestrel suggests for each way out not yet taken, nearest first.
const HINTS := {
	"route_awakening": "Wake someone you love. Find them, show them what's real.",
	"route_signal": "Follow my voice. There's a cyan weak spot at the circuit, the first of them.",
	"route_build": "Build something it can't draw. The garage at Kettle Circuit, a sigil on every part.",
	"kernel_step_4": "Change its rules. The terminal here in your garage.",
	"route_edge": "Drive off the edge of the map, at the Sky Lanes. Keep your speed up.",
	"route_pure_light": "Make pure Flux, at the forge under the Guild manhole.",
}
## The name of each way out, for when Kestrel speaks up on their own.
const ROUTE_NAMES := {
	"route_awakening": "The Awakening", "route_signal": "The Signal", "route_build": "The Build",
	"kernel_step_4": "The Rewrite", "route_edge": "The Edge", "route_pure_light": "Pure Light",
}
const STUCK_SECONDS := 300.0
const SEE_FROM := 7.0
const REACH := 3.0

var player: Node3D
var seams: Array = []
var glow: Node3D
var prompt := Label.new()

## Kept between places, so walking about doesn't start the five minutes again.
static var stuck_time := 0.0
static var progress_seen := 0


func _ready() -> void:
	glow = Node3D.new()
	var spine := MeshInstance3D.new()
	var bar := BoxMesh.new()
	bar.size = Vector3(0.05, 0.45, 0.04)
	spine.mesh = bar
	var cyan := StandardMaterial3D.new()
	cyan.albedo_color = Color(0, 0.9, 1)
	cyan.emission_enabled = true
	cyan.emission = cyan.albedo_color
	cyan.emission_energy_multiplier = 3.0
	spine.material_override = cyan
	glow.add_child(spine)
	var light := OmniLight3D.new()
	light.light_color = cyan.albedo_color
	light.omni_range = 2.5
	glow.add_child(light)
	# On the back: the player model faces -Z.
	glow.position = Vector3(0, 1.25, 0.2)
	player.get_node("Model").add_child(glow)

	var layer := CanvasLayer.new()
	add_child(layer)
	prompt.text = "[Q]  LOOK CLOSER"
	prompt.add_theme_color_override("font_color", Color(0, 0.9, 1))
	prompt.add_theme_font_size_override("font_size", 28)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 250)
	layer.add_child(prompt)
	Messages.show_tip("seams", "Your spine glows near anything the Globe got wrong. [Q] to look closer, [H] for a hint from Kestrel.")


func _process(delta: float) -> void:
	update_stuck(delta)
	var seam := nearest()
	var distance := INF if seam.is_empty() else flat_distance(seam)
	glow.visible = distance < SEE_FROM
	prompt.visible = distance < REACH and player.can_move and not Messages.is_busy()


## Anything new done counts as progress. Tips and title cards don't.
func update_stuck(delta: float) -> void:
	var progress := Game.flags.filter(func(flag: String) -> bool:
		return not flag.begins_with("tip_") and not flag.begins_with("seen_")).size()
	if progress != progress_seen:
		progress_seen = progress
		stuck_time = 0.0
	stuck_time += delta
	if stuck_time > STUCK_SECONDS and player.can_move and not Messages.is_busy():
		stuck_time = 0.0
		Messages.say("KESTREL: " + nudge())


## The hint, naming the nearest way out not yet taken.
func nudge() -> String:
	if Game.current_step().get("id") != "race_day":
		for route: String in HINTS:
			if not Game.has_flag(route):
				return "Try %s. %s" % [ROUTE_NAMES[route], HINTS[route]]
	return hint()


func _unhandled_input(event: InputEvent) -> void:
	if not player.can_move:
		return
	if event.is_action_pressed("look_closer") and prompt.visible:
		var seam := nearest()
		Game.set_flag(flag_of(seam))
		Messages.play_conversation(seam.lines)
	elif event.is_action_pressed("hint"):
		Messages.say("KESTREL: " + hint())


## The closest seam not looked at yet.
func nearest() -> Dictionary:
	var best := {}
	for seam: Dictionary in seams:
		if not Game.has_flag(flag_of(seam)) and (best.is_empty() or flat_distance(seam) < flat_distance(best)):
			best = seam
	return best


func flat_distance(seam: Dictionary) -> float:
	return Vector2(player.global_position.x - seam.at[0], player.global_position.z - seam.at[2]).length()


func flag_of(seam: Dictionary) -> String:
	return "seam_%s_%d_%d" % [Game.place_id if get_parent().scene_file_path == Game.PLACE else "street", seam.at[0], seam.at[2]]


func hint() -> String:
	if Game.current_step().get("id") == "race_day":
		return "Drive the race, and watch for what's wrong."
	for route: String in HINTS:
		if not Game.has_flag(route):
			return HINTS[route]
	return "Every way out is open. The heart is through the store door at the back of the garage."
