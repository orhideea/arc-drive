extends CanvasLayer
## The loading screen: where you are going, one thing about Neon Harbor, a tip,
## and a progress bar that follows the real load.
## Added to the project as the "Loading" autoload.

const TIPS := [
	"Drift into a corner, boost out of it.",
	"Sit in a rival's slipstream to gain speed without spending boost.",
	"Red-magenta means Overclock. If something glows that colour, expect it to move.",
	"Parts with shielding shorten Overclock's hacks. Enough of it stops them completely.",
	"A parried enemy is an open enemy.",
	"Heat is power. Too much heat is a nap you take in the middle of a fight.",
	"Kestrel cannot be hacked. Kestrel would like you to know that.",
	"Rook's advice: never fight a man with a hydraulic arm. Rook's other advice: if you have to, aim for the arm.",
]
## Name and one line for each place the game loads.
const PLACES := {
	"res://hub/hub.tscn": ["KETTLE STREET", "Jax's garage, under the old overpass"],
	"res://levels/circuit/circuit.tscn": ["KETTLE CIRCUIT", "Street racing, Helix rules"],
	"res://cutscene/cutscene.tscn": ["NEON HARBOR", "Story"],
	"res://ui/main_menu.tscn": ["ARC//DRIVE", "Main menu"],
	"res://ui/credits.tscn": ["ARC//DRIVE", "Credits"],
	"res://levels/arena/arena.tscn": ["KETTLE STREET", "The garage, after midnight. Retrieval is here."],
	"res://levels/training/suit_test.tscn": ["JAX'S GARAGE", "Bay 2. Testing the Mark One suit."],
	"res://levels/hunted/hunted.tscn": ["CIRCUIT ROAD", "1 A.M. The cameras are looking away."],
	"res://levels/red_light/red_light.tscn": ["KETTLE & 9TH", "8:05 A.M. Every light is red."],
	"res://levels/pit_fight/pit_fight.tscn": ["THE PIT", "Under the Lantern Market. Moxie Calder's robot fights."],
	"res://levels/forge_fight/forge_fight.tscn": ["THE SEALED FORGE", "Under Kettle Street. Something on the rim."],
	"res://levels/drone_cup/drone_cup.tscn": ["THE PIT", "The Underground Drone Cup."],
	"res://levels/mercy/mercy.tscn": ["HELIX MERCY", "Floor 9. Find Pip. Hurt no one you don't have to."],
	"res://levels/lights_out/lights_out.tscn": ["LIGHTS OUT", "Kestrel's infection map"],
	"res://levels/inside/inside.tscn": ["JAX'S GARAGE", "The workbench. Hold still."],
	"res://levels/marr_choice/marr_choice.tscn": ["OLD HELIX LAB", "Pier Four"],
	"res://levels/puppet_fight/puppet_fight.tscn": ["HELIX TOWER", "The atrium, the hard way"],
	"res://levels/siege/siege.tscn": ["KETTLE STREET", "Wave 4. Siege."],
	"res://levels/hex_roof/hex_roof.tscn": ["HELIX TOWER", "The roof, at dawn"],
	"res://levels/globe_fight/globe_fight.tscn": ["THE HEART OF THE GLOBE", "The garage, drawn in lines. Overclock is waiting."],
	"res://levels/aether_duel/aether_duel.tscn": ["THE SNOWGLOBE", "Inside the glass, as it cracks."],
}

@onready var bar: ProgressBar = %Bar


func _ready() -> void:
	hide()


## Shows the loading screen while the scene at `path` loads. A title and subtitle can be
## given for places that share one scene.
func go_to(path: String, title := "", subtitle := "") -> void:
	var place: Array = PLACES.get(path, ["NEON HARBOR", ""])
	if title != "":
		place = [title, subtitle]
	%Place.text = place[0]
	%Detail.text = place[1]
	if path == "res://levels/circuit/circuit.tscn":
		%Detail.text = Game.current_step().get("title", place[1])
	%Tip.text = "TIP   " + TIPS.pick_random()
	show_world_fact()
	bar.value = 0.0
	show()
	get_tree().paused = false
	Messages.clear()
	await get_tree().process_frame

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
	# Give the new scene a couple of frames to draw before the loading screen goes.
	await get_tree().process_frame
	await get_tree().process_frame
	hide()


## One codex entry the player has unlocked, so every load teaches a little about the world.
func show_world_fact() -> void:
	var entries: Array = Game.load_codex().filter(func(entry: Dictionary) -> bool:
		return entry.unlocks == "Start" or Game.codex.has(entry.title))
	if entries.is_empty():
		%Fact.text = ""
		return
	var entry: Dictionary = entries.pick_random()
	%Fact.text = "%s\n%s" % [entry.title.to_upper(), entry.text]
