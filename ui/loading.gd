extends CanvasLayer
## The loading screen: where you are going, one thing about Neon Harbor, a tip,
## and a progress bar that follows the real load.
## Added to the project as the "Loading" autoload.

const StoryDataScript := preload("res://story/story_data.gd")

## Seconds the loading screen takes to fade in or out.
const FADE_TIME := 0.3

const TIPS := [
	"Drift into a corner, boost out of it.",
	"Sit in a rival's slipstream to gain speed without spending boost.",
	"Red-magenta means Overclock. If something glows that colour, expect it to move.",
	"A parried enemy is an open enemy.",
	"Heat is power. Too much heat is a nap you take in the middle of a fight.",
	"Kestrel cannot be hacked. Kestrel would like you to know that.",
]
## For each scene: heading, one line about it that doesn't repeat the heading, the skyline's
## neon colours (see Skyline.THEMES) and, if the place has one, its own tip.
const PLACES := {
	"res://hub/hub.tscn": ["KETTLE STREET", "A street of garages and noodle stalls in the Kettle, the old city under the Crown's deck. It rains here day and night.", "kettle", "Press E to talk to people. They notice more than you'd think."],
	"res://levels/circuit/circuit.tscn": ["KETTLE CIRCUIT", "The Kettle's only race track, laid out through the ruins of the old docks. The pit wall still has a scar nobody has repaired.", "circuit", "Parts with shielding shorten Overclock's hacks."],
	"res://ui/main_menu.tscn": ["ARC//DRIVE", "", "kettle", ""],
	"res://ui/credits.tscn": ["ARC//DRIVE", "", "kettle", ""],
	"res://levels/arena/arena.tscn": ["KETTLE STREET", "The garage, after midnight. Retrieval is here.", "kettle", ""],
	"res://levels/training/suit_test.tscn": ["JAX'S GARAGE", "Bay 2. Testing the Mark One suit.", "garage", ""],
	"res://levels/hunted/hunted.tscn": ["CIRCUIT ROAD", "1 A.M. The cameras are looking away.", "circuit", ""],
	"res://levels/red_light/red_light.tscn": ["KETTLE & 9TH", "8:05 A.M. Every light is red.", "kettle", ""],
	"res://levels/pit_fight/pit_fight.tscn": ["THE PIT", "Under the Lantern Market. Moxie Calder's robot fights.", "circuit", ""],
	"res://levels/forge_fight/forge_fight.tscn": ["THE SEALED FORGE", "Under Kettle Street. Something on the rim.", "circuit", ""],
	"res://levels/drone_cup/drone_cup.tscn": ["THE PIT", "The Underground Drone Cup.", "circuit", ""],
	"res://levels/mercy/mercy.tscn": ["HELIX MERCY", "Helix's clinic in the Kettle, at the far end of the tunnel. The care is excellent, if your plan covers it.", "mercy", "Press Tab to open the codex whenever a name or place is new to you."],
	"res://levels/lights_out/lights_out.tscn": ["LIGHTS OUT", "Kestrel's infection map", "mercy", ""],
	"res://levels/inside/inside.tscn": ["JAX'S GARAGE", "The workbench. Hold still.", "garage", ""],
	"res://levels/marr_choice/marr_choice.tscn": ["OLD HELIX LAB", "Pier Four", "mercy", ""],
	"res://levels/puppet_fight/puppet_fight.tscn": ["HELIX TOWER", "The atrium, the hard way", "mercy", ""],
	"res://levels/siege/siege.tscn": ["KETTLE STREET", "Wave 4. Siege.", "kettle", ""],
	"res://levels/hex_roof/hex_roof.tscn": ["HELIX TOWER", "The roof, at dawn", "mercy", ""],
	"res://levels/globe_fight/globe_fight.tscn": ["THE HEART OF THE GLOBE", "The garage, drawn in lines. Overclock is waiting.", "garage", ""],
	"res://levels/aether_duel/aether_duel.tscn": ["THE SNOWGLOBE", "Inside the glass, as it cracks.", "mercy", ""],
}
## Each episode's name and its skyline colours, shown while a cutscene loads.
const EPISODES := [
	["CLEAN LINES", "kettle"],
	["GLITCH", "circuit"],
	["HIJACK", "garage"],
	["CONTAGION", "mercy"],
	["THE GLOBE", "cemetery"],
]
## Places that share a scene and are given a heading by the caller.
const PLACES_BY_TITLE := {
	"KETTLE CEMETERY": ["KETTLE CEMETERY", "Nine names on one plaque, and somebody still leaves fresh flowers every week.", "cemetery", "Press C to see the case board."],
	"JAX'S GARAGE": ["JAX'S GARAGE", "Home, workshop and lab, all in one damp, cluttered room. Almost everything in it was built from scrap.", "garage", "Open the Design tab to change your car's shape, materials and paint."],
}

@onready var bar: ProgressBar = %Bar


func _ready() -> void:
	hide()


## Shows the loading screen while the scene at `path` loads. A title and subtitle can be
## given for places that share one scene.
func go_to(path: String, title := "", subtitle := "") -> void:
	var place: Array = PLACES.get(path, ["NEON HARBOR", "", "kettle", ""])
	if PLACES_BY_TITLE.has(title.to_upper()) and subtitle == "":
		place = PLACES_BY_TITLE[title.to_upper()]
	elif title != "":
		place = [title, subtitle, "", ""]
	if path == Game.CUTSCENE:
		place = cutscene_heading()
	%Place.text = place[0]
	%Detail.text = place[1]
	if path == "res://levels/circuit/circuit.tscn":
		%Detail.text = Game.current_step().get("title", place[1])
	%Detail.visible = %Detail.text != ""
	$Root/Skyline.set_neon(place[2])
	%Tip.text = "TIP   " + (place[3] if place[3] != "" else TIPS.pick_random())
	bar.value = 0.0
	$Root.modulate.a = 0.0
	show()
	# The scene being left holds still while the screen fades in.
	get_tree().paused = true
	Messages.clear()
	await fade_root(1.0)
	get_tree().paused = false
	Messages.clear()

	# Load in the background so the bar can move, then swap scenes.
	ResourceLoader.load_threaded_request(path)
	var progress := []
	while ResourceLoader.load_threaded_get_status(path, progress) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		bar.value = maxf(bar.value, progress[0])
		await get_tree().process_frame
	bar.value = 1.0
	var scene: PackedScene = ResourceLoader.load_threaded_get(path)
	await get_tree().process_frame
	get_tree().change_scene_to_packed(scene)
	# Give the new scene a couple of frames to draw, then fade the loading screen away.
	await get_tree().process_frame
	await get_tree().process_frame
	await fade_root(0.0)
	hide()


## Fades the loading screen in or out, so scenes never cut straight from one to the next.
func fade_root(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property($Root, "modulate:a", alpha, FADE_TIME)
	await tween.finished


## For a cutscene: the episode it belongs to, and the cutscene's own title.
func cutscene_heading() -> Array:
	var act := 1
	for i in mini(Game.story_step, Game.STORY.size()):
		if Game.STORY[i].kind == "credits":
			act += 1
	var episode: Array = EPISODES[mini(act, EPISODES.size()) - 1]
	var id: String = Game.lead_in if Game.lead_in != "" else Game.current_step().get("id", "")
	var cutscene: Dictionary = StoryDataScript.load_file("cutscenes.json").get(id, {})
	return ["EPISODE %d · %s" % [act, episode[0]], cutscene.get("title", ""), episode[1], ""]
