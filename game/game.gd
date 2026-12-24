extends Node
## Keeps the player's progress between scenes: credits, parts, the story, settings.
## Added to the project as the "Game" autoload.

## Sent when a keyboard shortcut changes a setting, so an open settings screen can update.
signal settings_changed

const SIGN_STYLE := preload("res://ui/sign_style.gd")
const RigStats := preload("res://garage/rig_stats.gd")
const SideBouts := preload("res://levels/side_bouts.gd")
const SAVE_PATH := "user://save.cfg"
const SETTINGS_PATH := "user://settings.cfg"
const MAIN_MENU := "res://ui/main_menu.tscn"
const HUB := "res://hub/hub.tscn"
const CUTSCENE := "res://cutscene/cutscene.tscn"
const RACE := "res://levels/circuit/circuit.tscn"
const FIGHT := "res://levels/arena/arena.tscn"
const SUIT_TEST := "res://levels/training/suit_test.tscn"
const PLACE := "res://places/place.tscn"
const HUNTED := "res://levels/hunted/hunted.tscn"
const CREDITS := "res://ui/credits.tscn"

## The whole story, played in order. Races and fights start from the garage or a place.
## "explore" steps happen on Kettle Street and in places: the "goals" list what to do next
## (flag, where the marker points, what the HUD says, why Jax is doing it), and the step ends once "done_flag" is set.
## A step with "only_if" is skipped unless that flag is set.
## A step with "use" is a job in the garage: using the goal's object (with "use" as the prompt)
## finishes it, after playing the lines of the cutscene named in "plays".
## "carry_on" names the rest of a cutscene, played as talk when the player reaches the garage.
## "lead_in" is a short cutscene that plays the first time the race or fight starts.
## "gives" and "takes" hand over or take away a part when the step is done, and "sets" sets a flag.
## "greeting" and "rook" are what Kestrel says back in the garage and what Rook says when asked.
## Acts 1 and 2 are here; later acts are in story/act3/steps.gd and so on.
const ACTS_1_AND_2 := [
	{"kind": "cutscene", "id": "intro"},
	{
		"kind": "explore", "id": "new_core", "title": "THE NEW CORE", "done_flag": "core_in_vice",
		"rook_away_unless": "core_in_vice", "use": "Put the new core in the vice",
		"goals": [["core_in_vice", "Garage/Vice", "Put the new core in the vice at the workbench.", "KESTREL: This is attempt forty-one. I've moved the fire extinguisher closer."]],
	},
	{"kind": "cutscene", "id": "first_light"},
	{
		"kind": "race", "id": "qualifier", "carry_on": "rook_arrives", "laps": 2, "rival_skill": 0.9, "rigged": false,
		"title": "HELIX QUALIFIER",
		"subtitle": "Kettle Circuit  ·  2 laps  ·  Night",
		"body": "Your first sanctioned Helix race. Four cars, two laps, no tricks. Finish in the top three and the Grand Prix wants you. Learn the line, use your boost, drift the hairpins.",
		"tip": "",
		"objective": "Finish in the top 3.",
		"goals": [
			["talked_rook_qualifier", "Garage/RookTalk", "Talk to Rook, by the car in the garage.", "KESTREL: Rook knows what the car needs before the marshals see it."],
			["opened_garage_qualifier", "Garage/CarOnLift", "Look the car over. Walk up to it and press E.", "KESTREL: The marshals check every car before a Helix race, and your rear wing is held on with three zip ties."],
			["", "Garage/Board", "Use the NEXT EVENT board by the garage door to race.", "ROOK: It's a car and a road, Spark. Just do it in front of people this time."],
		],
	},
	{"kind": "cutscene", "id": "invitation", "gives": "stable_core"},
	{
		"kind": "explore", "id": "mark_one", "title": "THE MARK ONE", "done_flag": "seen_mark_one",
		"use": "Look at the Mark One", "plays": "suit_intro",
		"goals": [["seen_mark_one", "Garage/Exosuit", "Show Rook the Mark One, in the back room.", "KESTREL: If Retrieval is coming, you should find out what that suit can do."]],
	},
	{"kind": "fight", "id": "suit_test", "scene": SUIT_TEST, "title": "SUIT TEST"},
	{
		"kind": "race", "id": "grand_prix", "laps": 2, "rival_skill": 1.05, "rigged": true,
		"title": "NEON HARBOR GRAND PRIX",
		"subtitle": "Kettle Circuit, full layout  ·  2 laps  ·  Rain",
		"body": "The biggest night of the season, on the Helix feed. Overclock promised it would be there. Expect the track to lie to you. Fit plating, firewall and the stable core to keep your car yours.",
		"tip": "Red-magenta means Overclock. Cyan means you're safe.",
		"objective": "Finish the race. Survive Overclock's interference.",
		"goals": [
			["talked_rook_grand_prix", "Garage/RookTalk", "Talk to Rook, by the car in the garage.", "KESTREL: Rook has been thinking about tonight."],
			["seen_pip", "MagRailStation", "Take the mag-rail to Helix Mercy and visit Pip.", "KESTREL: Pip's heart regulator runs on a Helix cell. See Pip before the race."],
			["seen_marr_cemetery", "MagRailStation", "Take the mag-rail to Kettle Cemetery and talk to Dr. Marr.", "KESTREL: Marr knows what Helix does when somebody says no."],
			["terminal_hacked", "Garage/Terminal", "Trace Overclock on the garage terminal.", "KESTREL: If we know how it got in, it can't surprise us twice."],
			["opened_garage_grand_prix", "Garage/CarOnLift", "Fit the stable core, firewall and plating at the car.", "KESTREL: With the core fitted, the car only listens to you. And to me, a little."],
			["", "Garage/Board", "Use the NEXT EVENT board by the garage door to race.", "ROOK: Anything magenta is Overclock. Anything cyan is us."],
		],
	},
	{"kind": "cutscene", "id": "ambush"},
	{"kind": "fight", "id": "ambush", "title": "AMBUSH AT THE GARAGE", "objective": "Hold the garage. Protect the core."},
	{"kind": "cutscene", "id": "ending"},
	{"kind": "credits"},

	# Act 2: Glitch.
	{"kind": "cutscene", "id": "a2_static", "takes": "frost_titanium_frame"},
	{
		"kind": "explore", "id": "lantern_market", "carry_on": "a2_static_rest", "title": "THE LANTERN MARKET", "done_flag": "bought_frame",
		"goals": [
			["seen_lantern_market", "MagRailStation", "Ride the mag-rail to the Lantern Market stop.", "KESTREL: If a Guild part is stolen in the Kettle, it ends up at Kade's market by morning."],
			["asked_vendors", "MagRailStation", "Ask the two marked stallholders about Frost titanium.", "KESTREL: Somebody down there saw it come in."],
			["bought_frame", "MagRailStation", "Talk to Vesna Kade at the furnace-door counter and buy the Frost frame back.", "KESTREL: The stallholders all point to Kade. Only Kade can name the price."],
		],
	},
	{"kind": "cutscene", "id": "a2_market", "gives": "frost_titanium_frame"},
	{
		"kind": "explore", "id": "marr_lockup", "title": "MARR'S LOCK-UP", "done_flag": "at_marr_lockup",
		"goals": [["at_marr_lockup", "door:marr_lockup", "Go to Marr's lock-up: the green door, two down from the garage.", "KESTREL: Marr will teach you the Crucible, so the frame can be infused before the race."]],
	},
	{"kind": "cutscene", "id": "crucible", "sets": "has_crucible"},
	{
		"kind": "race", "id": "undertow", "lead_in": "a2_lead_undertow", "laps": 2, "rival_skill": 1.0, "rigged": false, "ramming": true,
		"venue": "lantern_market", "prize_part": "undertow_plating", "look": "tunnels",
		"title": "UNDERTOW RUN",
		"subtitle": "Kade's underground race  ·  2 laps  ·  No rules",
		"body": "Kade's race. No rules, no refunds. Rivals are allowed to ram you, and you're allowed to ram back. Win and Kade names whoever is buying your designs.",
		"tip": "Ram from the side, not the back. A red flash behind you means someone's about to hit you.",
		"objective": "Finish first. Ramming is allowed.",
		"goals": [
			["crucible_tutorial", "Garage/Crucible", "Try Marr's Crucible on the Frost frame. It's through the STORE door at the back of the garage.", "KESTREL: An infused frame takes a hit. Undertow racers hit."],
			["", "MagRailStation", "Win the Undertow Run. Back to the Lantern Market at midnight.", "KADE: Win, and I tell you who's buying your designs."],
		],
		"talk": {
			"start": ["KADE: No rules, no refunds, no crying. Go when the lights go.", "ROOK: I hate this. I want it on record. I hate this.",
					"KESTREL: Jax. Car one. That's Nova's chassis number.", "JAX: Nova doesn't race underground.", "KESTREL: Nova does tonight."],
			"lap_2": ["ROOK: Okay, quick lesson. Hit them from the side, not the back. From the back you just bounce."],
			"won": ["KADE: Lovely. Come see me, sweetheart. Bring a coat. My office is cold.",
					"KADE: Your buyer's got a pit-lane pass at Kettle Circuit. Helix team. Somebody who knows your car's sound."],
			"lost": ["KADE: Unlucky. I'll tell you anyway, because I like you. Don't tell anyone I like you.",
					"KADE: Your buyer's got a pit-lane pass at Kettle Circuit. Helix team. Somebody who knows your car's sound."],
		},
	},
	{
		"kind": "race", "id": "sky_lanes", "lead_in": "a2_lead_sky", "laps": 2, "rival_skill": 1.0, "rigged": false,
		"venue": "sky_lanes", "win_place": 3, "prize_part": "spiral_coil", "look": "sky", "bike": true, "crash": {"car": "Dex", "lap": 2, "flag": "helped_dex"},
		"title": "SKY LANES CLASSIC",
		"subtitle": "Mag-rails across the top of the tunnel  ·  2 laps",
		"body": "The first sanctioned race of the season, 300 metres above the Kettle's rooftops. Dex Varga is back and bet you a dinner he beats you.",
		"tip": "Lean into the corners. Boost on the straights.",
		"objective": "Finish in the top 3.",
		"goals": [["", "MagRailStation", "Ride to the Sky Lanes stop and race the Sky Lanes Classic.", "KESTREL: Dex will be on the start platform. It's the first sanctioned race of the season."]],
		"talk": {
			"start": ["DEX: Jax! Brother! Bet you a dinner I beat you down the Spiral.", "JAX: You're on.", "DEX: Loser pays, winner picks. I pick expensive."],
			"crash": ["OVERCLOCK: Lane adjustment.", "KESTREL: Dex is down. Dex is down, the car's on fire...",
					"ROOK: Keep going, Spark, the marshals will... there's no marshals. Where are the marshals?"],
			"helped": ["DEX: Don't... don't look at it. Don't look at it.", "JAX: I'm not looking. I'm looking at you. Stay with me.",
					"KESTREL: Medical drone is ninety seconds out. It's Helix. It's the only one."],
			"kept_going": ["ROOK: Spark? ...Spark, okay. Okay. Drive.", "KESTREL: ...I'm logging that you kept going."],
		},
	},
	{"kind": "cutscene", "id": "a2_dex"},
	{
		"kind": "explore", "id": "garage_logs", "title": "GARAGE LOGS", "done_flag": "clue_scanner",
		"clues": ["clue_door_log", "clue_scanner", "clue_uplink"],
		"goals": [
			["clue_door_log", "Garage/Terminal", "Check the door log on the garage terminal.", "KESTREL: Someone's sending our car's data to Helix. Three clues, and they have to be real."],
			["clue_scanner", "MagRailStation", "Search your pit bay at Kettle Circuit (mag-rail).", "KESTREL: The car spent the night there. If anyone touched it, the bay will show it."],
		],
	},
	{"kind": "cutscene", "id": "a2_hex"},
	{"kind": "fight", "id": "hunted", "lead_in": "a2_lead_hunted", "scene": HUNTED, "title": "HUNTED", "objective": "Survive 90 seconds.", "gives": "volt_jammer"},
	{
		"kind": "explore", "id": "nova_bay", "title": "PIT LANE, 2 A.M.", "done_flag": "confronted_nova",
		"clues": ["clue_door_log", "clue_scanner", "clue_uplink"],
		"goals": [
			["clue_uplink", "Garage/Terminal", "Trace the scanner on the garage terminal.", "KESTREL: The scanner is talking to someone. The trace will tell us who."],
			["confronted_nova", "MagRailStation", "Confront Nova in bay 01. Kettle Circuit, 2 a.m. (mag-rail).", "KESTREL: Convince, Stop or Expose. I'll explain each before you choose."],
		],
	},
	{
		"kind": "race", "id": "nova_chase", "only_if": "nova_stopped", "laps": 1, "rival_skill": 1.08, "rigged": false,
		"rivals": ["Nova"], "venue": "pit_garage", "start_now": true,
		"title": "STOP NOVA",
		"subtitle": "Kettle Circuit  ·  1 lap  ·  Chase",
		"body": "Nova's running for the car. Catch Nova before the lap is out.",
		"tip": "",
		"objective": "Finish ahead of Nova.",
		"goals": [["", "MagRailStation", "Nova's running! Take the mag-rail to Kettle Circuit.", "KESTREL: If Nova gets away, so does the car's data."]],
		"talk": {
			"start": ["NOVA: Sorry, Jax.", "KESTREL: One lap. Get in front and stay there."],
			"won": ["KESTREL: Got you."],
			"lost": ["KESTREL: Gone. Nova knows this track better than we do."],
		},
	},
	# Exposing Nova sometimes brings the officers Helix pays down on Jax.
	{
		"kind": "fight", "id": "crooked_officers", "only_if": "officers_turned",
		"scene": "res://levels/puppet_fight/puppet_fight.tscn", "stage": "pit_garage", "start": [-18, 0.3, 4], "facing": -90,
		"title": "NO WITNESSES\nThe officer with the chip wasn't alone. Get out through pit lane.",
		"done_title": "CLEAR", "done_text": "Out the far end of pit lane, before the sirens.",
		"waves": [
			{
				"objective": "Get out through pit lane (1 of 2)",
				"lines": ["OFFICER: Sergeant Holloway's gone, kid. Just us now, and we never saw you.", "KESTREL: Those Wardens are on a private account. His."],
				"enemies": [["trooper", -10, 3], ["trooper", -7, 6]],
			},
			{
				"objective": "Get out through pit lane (2 of 2)",
				"lines": ["KESTREL: Two more at the far end. After that it's open road."],
				"enemies": [["trooper", 4, 4], ["shock", 10, 3], ["trooper", 8, 6]],
			},
		],
	},
	{"kind": "cutscene", "id": "a2_end"},
	{"kind": "credits"},
]
var STORY: Array = ACTS_1_AND_2 + preload("res://story/act3/steps.gd").STEPS + preload("res://story/act4/steps.gd").STEPS + preload("res://story/act5/steps.gd").STEPS

## Steps that older saves may be on, and the step that replaced each one.
const RENAMED_STEPS := {"cutscene:suit_intro": "explore:mark_one"}

## Credits paid for each finishing place, first place first.
const RACE_PRIZES := [1500, 900, 500, 200]
const FIGHT_PRIZE := 1200
const STARTING_CREDITS := 500
const STARTING_PARTS := ["helix_cell", "steel_frame", "street_drive", "stock_bike", "light_plating", "no_module"]
## What the act select adds for each act it skips: the credits to have by then, parts the
## story steps don't hand out, and the choices made (Jax always convinces).
const SKIPPED_ACTS := [
	{"credits": 3000, "parts": ["volt_firewall"], "flags": ["terminal_hacked"]},
	{"credits": 5000, "parts": ["circuit_drive"], "flags": ["nova_convinced", "helped_dex"]},
	{"credits": 7000, "parts": ["ember_drive"], "flags": ["rook_convinced"]},
	{"credits": 9000, "parts": [], "flags": ["marr_convinced", "hex_purged"]},
]

## The look and shape of Jax's car, set in the garage's DESIGN tab.
## Sliders go from 0 to 1. Material is "steel", "carbon" or "titanium".
## Finish is "gloss", "matte" or "metallic".
const DEFAULT_DESIGN := {
	"nose": 0.5,
	"width": 0.5,
	"roof": 0.5,
	"spoiler": 0.6,
	"armour": 0.3,
	"material": "steel",
	"paint": Color(0.3, 0.32, 0.38),
	"finish": "metallic",
	"neon": Color(0, 0.9, 1),
	"top": "canopy",
	"windows": "smoke",
	"lights": 0.3,
	"light_colour": "white",
	"sticker": "none",
}

## What each difficulty multiplies. Normal leaves everything as it is.
const DIFFICULTIES := {
	"story": {"name": "STORY", "about": "Slower rivals, softer hits, cheaper losses.",
			"rival_power": 0.85, "enemy_damage": 0.6, "enemy_toughness": 0.85, "heat": 0.8, "repairs": 0.5},
	"normal": {"name": "NORMAL", "about": "The game as it was made.",
			"rival_power": 1.0, "enemy_damage": 1.0, "enemy_toughness": 1.0, "heat": 1.0, "repairs": 1.0},
	"hard": {"name": "HARD", "about": "Stronger rivals and enemies, and the suit heats faster.",
			"rival_power": 1.12, "enemy_damage": 1.3, "enemy_toughness": 1.2, "heat": 1.25, "repairs": 1.5},
}
const STARTING_REPUTATION := 10
## The share of the suit's health Jax has while bruised.
const BRUISED_HEALTH := 0.85
## Medal levels, from 1 to 4. 0 is no medal.
const MEDAL_NAMES := ["", "BRONZE", "SILVER", "GOLD", "PLATINUM"]
## A win in one of these average speeds in metres a second or better earns one level more.
const FAST_RACE_SPEED := 41.0
## The tracks that can be driven against the clock, by the race step's "look".
const TRACKS := {"": "KETTLE CIRCUIT", "tunnels": "UNDERTOW TUNNELS", "sky": "SKY LANES", "sim": "GLOBE CIRCUIT"}
const TRIAL_LAPS := 3
## The average speed in metres a second that a lap needs for bronze, silver, gold and platinum.
const TRIAL_SPEEDS := [34.0, 38.0, 41.0, 44.0]
const DEFAULT_SETTINGS := {
	"difficulty": "normal",
	"master_volume": 0.8,
	"music_volume": 0.7,
	"effects_volume": 0.8,
	"mouse_sensitivity": 3.0,
	"invert_mouse_y": false,
	"fullscreen": true,
	"subtitles": true,
	"muted": false,
	"high_detail": true,
	"guide_trail": true,
}

var credits := STARTING_CREDITS
var story_step := 0
var owned_parts: Array = STARTING_PARTS.duplicate()
## Equipped part id for each slot name.
var equipped := {}
## Place the player finished the last race in, so cutscenes can react to it.
var last_place := 1
## Codex entry titles the player has unlocked.
var codex: Array = []
## One-off things that have happened, such as "terminal_hacked" or "tip_boost".
var flags: Array = []
var settings := DEFAULT_SETTINGS.duplicate()
var car_design := DEFAULT_DESIGN.duplicate()
## The suit and drone parts fitted, as slot -> id. A slot not listed has its standard part.
var rig := {}
var suit_design := RigStats.DEFAULT_SUIT.duplicate()
var drone_design := RigStats.DEFAULT_DRONE.duplicate()
## Wins and losses against each opponent on the fight board, as id -> [wins, losses].
var records := {}
## The fight board bout being fought, outside the story, or {} (see levels/side_bouts.gd).
var side_bout := {}
## The best medal won in each event, as event id -> {"name": ..., "level": 1 to 4}.
var medals := {}
## Goes up with wins and down with losses. Shown in the garage.
var reputation := STARTING_REPUTATION
## The best time trial lap on each track, in seconds, by "look".
var best_laps := {}
## The time trial being driven, as a race step, or {} in the story.
var trial := {}
## Set by a knockout in a side bout in the suit: less suit health for the next fight.
var bruised := false
## The place from story/places.json that the place scene builds next.
var place_id := ""
## Where on Kettle Street to put Jax when they come back from a place: "station" or "rook_door".
var arrive_at := ""
## The place the player is visiting, saved so Continue puts them back there. "" on the street.
var resume_place := ""
## What to do next, and why. Shown in the pause menu.
var objective := ""
var why := ""
## The lead-in cutscene being played, or "" for a story cutscene.
var lead_in := ""


## The multipliers for the difficulty chosen in Settings (see DIFFICULTIES).
func difficulty() -> Dictionary:
	return DIFFICULTIES.get(settings.difficulty, DIFFICULTIES.normal)


func _ready() -> void:
	# The M and F11 shortcuts work in every menu, including while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	reset_progress()
	load_game()
	load_settings()
	# Every scene's sky and lighting get the same detail settings when they appear.
	get_tree().node_added.connect(_on_node_added)


func reset_progress() -> void:
	credits = STARTING_CREDITS
	story_step = 0
	owned_parts = STARTING_PARTS.duplicate()
	last_place = 1
	codex = []
	flags = []
	resume_place = ""
	car_design = DEFAULT_DESIGN.duplicate()
	rig = {}
	suit_design = RigStats.DEFAULT_SUIT.duplicate()
	drone_design = RigStats.DEFAULT_DRONE.duplicate()
	records = {}
	medals = {}
	best_laps = {}
	reputation = STARTING_REPUTATION
	bruised = false
	equipped = {}
	for id in STARTING_PARTS:
		var part := get_part(id)
		equipped[part.slot] = id


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var file := ConfigFile.new()
	file.set_value("progress", "credits", credits)
	file.set_value("progress", "story_step", story_step)
	file.set_value("progress", "story_step_id", step_key(current_step()))
	file.set_value("progress", "owned_parts", owned_parts)
	file.set_value("progress", "equipped", equipped)
	file.set_value("progress", "last_place", last_place)
	file.set_value("progress", "codex", codex)
	file.set_value("progress", "flags", flags)
	file.set_value("progress", "car_design", car_design)
	file.set_value("progress", "rig", rig)
	file.set_value("progress", "suit_design", suit_design)
	file.set_value("progress", "drone_design", drone_design)
	file.set_value("progress", "records", records)
	file.set_value("progress", "medals", medals)
	file.set_value("progress", "reputation", reputation)
	file.set_value("progress", "bruised", bruised)
	file.set_value("progress", "best_laps", best_laps)
	file.set_value("progress", "resume_place", resume_place)
	file.save(SAVE_PATH)


func load_game() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) != OK:
		return
	credits = file.get_value("progress", "credits", credits)
	story_step = file.get_value("progress", "story_step", story_step)
	# If steps were added to the story since the save was made, find the saved step again.
	var saved_key: String = file.get_value("progress", "story_step_id", "")
	saved_key = RENAMED_STEPS.get(saved_key, saved_key)
	if saved_key != "" and saved_key != step_key(current_step()):
		for i in STORY.size():
			if step_key(STORY[i]) == saved_key:
				story_step = i
				break
	owned_parts = file.get_value("progress", "owned_parts", owned_parts)
	equipped = file.get_value("progress", "equipped", equipped)
	# A save from before a slot existed gets its starting part.
	for id: String in STARTING_PARTS:
		if not equipped.has(get_part(id).slot):
			equipped[get_part(id).slot] = id
			owned_parts.append(id)
	last_place = file.get_value("progress", "last_place", last_place)
	codex = file.get_value("progress", "codex", codex)
	flags = file.get_value("progress", "flags", flags)
	resume_place = file.get_value("progress", "resume_place", "")
	car_design.merge(file.get_value("progress", "car_design", {}), true)
	rig = file.get_value("progress", "rig", {})
	suit_design.merge(file.get_value("progress", "suit_design", {}), true)
	drone_design.merge(file.get_value("progress", "drone_design", {}), true)
	records = file.get_value("progress", "records", {})
	medals = file.get_value("progress", "medals", {})
	reputation = file.get_value("progress", "reputation", STARTING_REPUTATION)
	bruised = file.get_value("progress", "bruised", false)
	best_laps = file.get_value("progress", "best_laps", {})


## M mutes and unmutes, F11 switches full screen on and off. Text fields get their keys first.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_M:
		settings.muted = not settings.muted
	elif event.keycode == KEY_F11:
		settings.fullscreen = not settings.fullscreen
	else:
		return
	get_viewport().set_input_as_handled()
	save_settings()
	settings_changed.emit()


func save_settings() -> void:
	var file := ConfigFile.new()
	for key in settings:
		file.set_value("settings", key, settings[key])
	file.save(SETTINGS_PATH)
	apply_settings()


func load_settings() -> void:
	var file := ConfigFile.new()
	if file.load(SETTINGS_PATH) == OK:
		for key in settings:
			settings[key] = file.get_value("settings", key, settings[key])
	apply_settings()


func apply_settings() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), settings.muted)
	set_bus_volume("Master", settings.master_volume)
	set_bus_volume("Music", settings.music_volume)
	set_bus_volume("Effects", settings.effects_volume)
	apply_graphics()
	if OS.has_feature("editor"):
		return
	if settings.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


## Sharper edges, softer shadows and crisper textures with high detail on; a lighter load
## for slower computers with it off.
func apply_graphics() -> void:
	var high: bool = settings.high_detail
	var window := get_tree().root
	window.msaa_3d = Viewport.MSAA_4X if high else Viewport.MSAA_DISABLED
	window.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED if high else Viewport.SCREEN_SPACE_AA_FXAA
	window.anisotropic_filtering_level = Viewport.ANISOTROPY_16X if high else Viewport.ANISOTROPY_4X
	window.mesh_lod_threshold = 0.5 if high else 2.0
	window.positional_shadow_atlas_size = 8192 if high else 2048
	var shadow_quality := RenderingServer.SHADOW_QUALITY_SOFT_HIGH if high else RenderingServer.SHADOW_QUALITY_SOFT_LOW
	RenderingServer.directional_shadow_atlas_set_size(8192 if high else 2048, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(shadow_quality)
	RenderingServer.positional_soft_shadow_filter_set_quality(shadow_quality)
	for world_environment in window.find_children("*", "WorldEnvironment", true, false):
		apply_environment_detail(world_environment)


## Ambient occlusion darkens corners and creases, and indirect light lets neon spill onto
## nearby walls, which makes the blocky sets read as solid, lit places.
func apply_environment_detail(world_environment: WorldEnvironment) -> void:
	var environment := world_environment.environment
	if environment == null:
		return
	var high: bool = settings.high_detail
	environment.ssao_enabled = high
	environment.ssao_intensity = 2.5
	environment.ssao_detail = 0.7
	environment.ssil_enabled = high
	environment.ssil_intensity = 1.2
	environment.ssr_enabled = high


func _on_node_added(node: Node) -> void:
	if node is WorldEnvironment:
		apply_environment_detail.call_deferred(node)
	elif node is Label3D:
		var style := SIGN_STYLE.apply.bind(node)
		if not node.ready.is_connected(style):
			node.ready.connect(style, CONNECT_ONE_SHOT)


func set_bus_volume(bus_name: String, volume: float) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.0001)))


func new_game() -> void:
	reset_progress()
	unlock_story_codex("Start")
	save_game()
	continue_story()


## Starts act 1 to 5 fresh, as if the acts before it had been played.
func start_act(act: int) -> void:
	reset_progress()
	unlock_story_codex("Start")
	# Walking, driving and fighting are taught in Act 1, so later acts don't open with them.
	if act > 1:
		flags.append_array(["controls_on_foot", "controls_driving", "controls_fight", "tip_hub_move"])
	for skipped: Dictionary in SKIPPED_ACTS.slice(0, act - 1):
		while current_step().kind != "credits":
			apply_skipped_step(current_step())
			story_step += 1
		story_step += 1
		credits = skipped.credits
		for flag: String in skipped.flags:
			set_flag(flag)
		for id: String in skipped.parts:
			give_part(id)
			equip_part(get_part(id))
	save_game()
	continue_story()


## Gives what playing a step would have left behind, including the flags of its goals.
func apply_skipped_step(step: Dictionary) -> void:
	if step.has("only_if") and not has_flag(step.only_if):
		return
	apply_step_rewards(step)
	if step.has("prize_part"):
		give_part(step.prize_part)
	# Parts the story hands over start fitted.
	for key in ["gives", "prize_part"]:
		if step.has(key):
			equip_part(get_part(step[key]))
	if step.has("done_flag"):
		set_flag(step.done_flag)
	for goal: Array in step.get("goals", []):
		if goal[0] != "":
			set_flag(goal[0])


## Names a story step by its kind and id, such as "fight:ambush", since some ids are used twice.
func step_key(step: Dictionary) -> String:
	return "%s:%s" % [step.kind, step.get("id", "")]


func current_step() -> Dictionary:
	return STORY[mini(story_step, STORY.size() - 1)]


## Goes to wherever the story is now: a cutscene, the credits, or the garage before an event.
func continue_story() -> void:
	side_bout = {}
	match current_step().kind:
		"cutscene":
			Loading.go_to(CUTSCENE)
		"credits":
			Loading.go_to(CREDITS)
		"fight":
			start_event()
		"race" when current_step().get("start_now", false):
			start_event()
		"explore" when current_step().has("start_place"):
			# A step that carries on where the last one ended, such as inside the Crown.
			var place: Dictionary = StoryData.load_file("places.json")[current_step().start_place]
			go_to_place(current_step().start_place, place.name, place.subtitle)
		"explore" when resume_place != "" and load("res://places/place.gd").is_open(StoryData.load_file("places.json")[resume_place], self):
			var place: Dictionary = StoryData.load_file("places.json")[resume_place]
			go_to_place(resume_place, place.name, place.subtitle)
		_:
			Loading.go_to(HUB)


func complete_step() -> void:
	apply_step_rewards(current_step())
	story_step += 1
	# Skip steps that only happen after a choice the player didn't make.
	while story_step < STORY.size() - 1 and current_step().has("only_if") and not has_flag(current_step().only_if):
		story_step += 1
	objective = ""
	why = ""
	resume_place = ""
	save_game()
	continue_story()


func apply_step_rewards(step: Dictionary) -> void:
	if step.kind == "cutscene":
		unlock_story_codex(step.id)
	if step.has("gives"):
		give_part(step.gives)
	if step.has("takes"):
		take_part(step.takes)
	if step.has("sets"):
		set_flag(step.sets)


## Ends an "explore" step once its done flag is set. Places and the hub call this when a
## scene or screen finishes, so the story never moves on in the middle of a conversation.
func check_step_done() -> bool:
	var step := current_step()
	if step.kind == "explore" and has_flag(step.done_flag):
		complete_step()
		return true
	return false


## The first of the current step's goals not done yet, or [] if there is none:
## [flag, what to point at, what to do, why].
func current_goal() -> Array:
	for goal: Array in current_step().get("goals", []):
		if goal[0] == "" or not has_flag(goal[0]):
			return goal
	return []


## How many of the current step's clues have been found.
func clues_found() -> int:
	var found := 0
	for flag: String in current_step().get("clues", []):
		if has_flag(flag):
			found += 1
	return found


func go_to_place(id: String, place_name: String, subtitle: String) -> void:
	place_id = id
	resume_place = id
	save_game()
	Loading.go_to(PLACE, place_name, subtitle)


## Starts the step's race or fight, after its lead-in the first time.
func start_event() -> void:
	side_bout = {}
	var intro: String = current_step().get("lead_in", "")
	if intro != "" and not has_flag("seen_" + intro):
		lead_in = intro
		Loading.go_to(CUTSCENE)
		return
	match current_step().kind:
		"race":
			Loading.go_to(RACE)
		"fight":
			Loading.go_to(current_step().get("scene", FIGHT))


func finish_lead_in() -> void:
	set_flag("seen_" + lead_in)
	lead_in = ""
	start_event()


func race_finished(place: int) -> int:
	last_place = place
	var prize: int = RACE_PRIZES[mini(place - 1, RACE_PRIZES.size() - 1)]
	credits += prize
	return prize


func fight_won() -> int:
	credits += FIGHT_PRIZE
	return FIGHT_PRIZE


## The race step being driven: the story's, or a time trial's.
func race_step() -> Dictionary:
	return current_step() if trial.is_empty() else trial


## The tracks the story has raced on so far.
func raced_tracks() -> Array:
	var tracks := []
	for step: Dictionary in STORY.slice(0, story_step):
		if step.kind == "race" and not tracks.has(step.get("look", "")):
			tracks.append(step.get("look", ""))
	return tracks


func start_trial(track: String) -> void:
	side_bout = {}
	trial = {"kind": "race", "trial": true, "id": track, "look": track, "laps": TRIAL_LAPS,
			"rival_skill": 1.0, "rivals": [], "rigged": false}
	objective = "Time trial: %s. Set your best lap." % TRACKS[track]
	why = ""
	Loading.go_to(RACE)


## A lap with Dex on the Sky Lanes practice rail, then back to the start platform.
func start_practice() -> void:
	side_bout = {}
	trial = {"kind": "race", "practice": true, "id": "rail_practice", "look": "sky", "bike": true,
			"laps": 1, "rival_skill": 1.0, "rivals": [], "rigged": false}
	objective = "Practice rail with Dex."
	why = ""
	Loading.go_to(RACE)


## The Build route's drive through the Globe in a car it can't draw.
func start_build_drive() -> void:
	side_bout = {}
	trial = {"kind": "race", "build": true, "id": "build_drive", "look": "sim", "laps": 3,
			"talk": {"start": ["You drive one lap. Behind you, the grandstand renders as wireframe. Then the pit wall. Then the sky.",
					"GLOBE STABILITY: DROPPING."]},
			"rival_skill": 1.0, "rivals": [], "rigged": false}
	objective = "Drive until the city can't keep up."
	why = ""
	Loading.go_to(RACE)


func end_build_drive() -> void:
	trial = {}
	set_flag("route_build")
	set_flag("any_route")
	var place: Dictionary = StoryData.load_file("places.json")["globe_circuit"]
	go_to_place("globe_circuit", place.name, place.subtitle)


func end_practice() -> void:
	trial = {}
	var place: Dictionary = StoryData.load_file("places.json")["sky_lanes"]
	go_to_place("sky_lanes", place.name, place.subtitle)


static func trial_medal(lap_time: float, track_length: float) -> int:
	var level := 0
	for speed: float in TRIAL_SPEEDS:
		if track_length / lap_time >= speed:
			level += 1
	return level


## Keeps a lap if it's the best on this track. Returns true if it was.
func save_lap(track: String, lap_time: float) -> bool:
	if lap_time >= best_laps.get(track, INF):
		return false
	best_laps[track] = lap_time
	save_game()
	return true


func change_reputation(won: bool) -> void:
	reputation = maxi(reputation + (1 if won else -1), 0)
	save_game()


## Patching up after a lost side bout: half the entry fee again, and a bit more.
func repair_cost(fee: int) -> int:
	return mini(int((50 + fee * 0.5) * difficulty().repairs), credits)


## A rest at the garage.
func rest() -> void:
	bruised = false
	save_game()


## Keeps the best medal for an event, and returns the line for its results screen.
func award_medal(event: String, title: String, level: int) -> String:
	if level <= 0:
		return ""
	if level > medals.get(event, {}).get("level", 0):
		medals[event] = {"name": title, "level": level}
		save_game()
	return "MEDAL: %s" % MEDAL_NAMES[level]


## Races: gold for winning, silver for second and bronze for third. A fast win is platinum.
static func race_medal(place: int, average_speed: float) -> int:
	if place == 1 and average_speed >= FAST_RACE_SPEED:
		return 4
	return maxi(4 - place, 0)


## Fights: by how much health is left at the end, from 0 to 1.
static func fight_medal(health_left: float) -> int:
	if health_left >= 0.9:
		return 4
	if health_left >= 0.65:
		return 3
	if health_left >= 0.4:
		return 2
	return 1


## Called by the suit and drone fights' results screen. Returns the medal line, if one was won.
func record_fight(won: bool, health_left: float) -> String:
	var step := current_step()
	var id: String = step.get("id", "")
	# Side bouts move reputation in finish_side_bout.
	if side_bout.is_empty() and id != "suit_test":
		change_reputation(won)
	if not won or (side_bout.is_empty() and id in ["suit_test", "red_light"]):
		return ""
	var level := fight_medal(health_left)
	if not side_bout.is_empty():
		return award_medal("bout:" + side_bout.id, side_bout.name, level)
	return award_medal("fight:" + id, step.get("title", id.capitalize()), level)


func has_flag(flag: String) -> bool:
	return flags.has(flag)


func set_flag(flag: String) -> void:
	if not flags.has(flag):
		flags.append(flag)
		save_game()


func unlock_codex(title: String) -> bool:
	if codex.has(title):
		return false
	codex.append(title)
	save_game()
	return true


## Unlocks the codex entries the story reveals at this point ("Start" for a new game).
func unlock_story_codex(story_id: String) -> void:
	for entry in load_codex():
		if entry.unlocks == story_id and not codex.has(entry.title):
			codex.append(entry.title)
	save_game()


func load_codex() -> Array:
	return StoryData.load_file("codex.json")


func get_part(id: String) -> Part:
	return load("res://parts/%s.tres" % id)


## The parts in the car, or in the hover bike, which has a drive of its own.
func equipped_parts(bike := false) -> Array[Part]:
	var parts: Array[Part] = []
	for slot in equipped:
		if slot != ("drive" if bike else "bike_drive"):
			parts.append(etched(get_part(equipped[slot])))
	return parts


## The flag that remembers a sigil on a part. The suit armour's are "etch_purge" and
## "etch_ward".
func sigil_flag(id: String, sigil: String) -> String:
	return "etch_" + sigil if id == "suit" else "etch_%s_%s" % [sigil, id]


## The sigil etched on a part, or "".
func sigil_on(id: String) -> String:
	for sigil: String in ["purge", "ward"]:
		if has_flag(sigil_flag(id, sigil)):
			return sigil
	return ""


## A car part with what its sigil adds.
func etched(part: Part) -> Part:
	var sigil := sigil_on(part.id)
	if sigil == "":
		return part
	var copy: Part = part.duplicate()
	if sigil == "purge":
		copy.shielding += 0.2
	else:
		copy.grip += 0.3
	return copy


## Takes a part away, fitting the slot's starting part if it was fitted.
func take_part(id: String) -> void:
	owned_parts.erase(id)
	var part := get_part(id)
	if equipped.get(part.slot) == id:
		for starting_id in STARTING_PARTS:
			if get_part(starting_id).slot == part.slot:
				equipped[part.slot] = starting_id
	save_game()


func give_part(id: String) -> void:
	if not owned_parts.has(id):
		owned_parts.append(id)
		save_game()


func buy_part(part: Part) -> bool:
	if credits < part.price or owned_parts.has(part.id):
		return false
	credits -= part.price
	owned_parts.append(part.id)
	save_game()
	return true


func equip_part(part: Part) -> void:
	equipped[part.slot] = part.id
	save_game()


## Whether a suit or drone part is Jax's. The standard parts always are.
func owns_rig_part(id: String) -> bool:
	return RigStats.PARTS[id].price == 0 or owned_parts.has(id)


## Buys a suit or drone part. Returns false if it can't be bought.
func buy_rig_part(id: String) -> bool:
	var price: int = RigStats.PARTS[id].price
	if credits < price or owns_rig_part(id):
		return false
	credits -= price
	owned_parts.append(id)
	save_game()
	return true


func fit_rig_part(id: String) -> void:
	rig[RigStats.PARTS[id].slot] = id
	if RigStats.PARTS[id].slot.begins_with("aug_") and id != RigStats.standard(RigStats.PARTS[id].slot):
		set_flag("fitted_augment")
	save_game()


## The illegal fights are open once Jax has bought the frame back at the Lantern Market.
func side_fights_open() -> bool:
	return has_flag("bought_frame")


func record_of(id: String) -> Array:
	return records.get(id, [0, 0])


## Pays the entry fee and goes into a bout from the fight board.
func start_side_bout(bout: Dictionary) -> void:
	credits -= bout.fee
	side_bout = bout
	objective = "Beat %s." % bout.name
	why = ""
	save_game()
	Loading.go_to(bout.scene)


## Records the result and pays out. Returns what was won, for the results screen.
func finish_side_bout(won: bool) -> String:
	var record := record_of(side_bout.id).duplicate()
	record[0 if won else 1] += 1
	records[side_bout.id] = record
	change_reputation(won)
	var reward := ""
	if won:
		credits += side_bout.prize
		reward = "+%d credits" % side_bout.prize
		var part: String = side_bout.get("part", "")
		if part != "" and not owns_rig_part(part):
			give_part(part)
			reward += "   +%s" % RigStats.PARTS[part].name
	else:
		var repairs := repair_cost(side_bout.fee)
		credits -= repairs
		reward = "REPAIRS -%d cr" % repairs
		# The robot and the drone can be rebuilt. In the suit it's Jax who gets hurt.
		if side_bout.get("as_suit", false) and side_bout.scene == SideBouts.PIT_SCENE:
			bruised = true
			reward += "\nJax is bruised: less suit health next fight, unless Jax rests at the garage."
	save_game()
	return reward


## Back to where the fight board was.
func leave_side_bout() -> void:
	var place: String = side_bout.back
	side_bout = {}
	objective = ""
	if place == "":
		arrive_at = "pit_lift"
		Loading.go_to(HUB)
		return
	var data: Dictionary = StoryData.load_file("places.json")[place]
	go_to_place(place, data.name, data.subtitle)
