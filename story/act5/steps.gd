## Act 5's story steps, added after Act 4's credits. Same format as Game.STORY.
## Inside the Globe, the escape routes can be done in any order. The Edge is the one
## route that is a race, so choosing it ends the first open step; a second open step
## ("globe_routes_more") follows it, so the player can still do more before the heart.

const BOSS_FIGHT := "res://levels/globe_fight/globe_fight.tscn"
const AETHER_DUEL := "res://levels/aether_duel/aether_duel.tscn"

## The flag each escape route sets when it's done. kernel_step_4 is the Rewrite
## terminal's last step; the terminal itself sets "any_route" when it finishes.
const ROUTES := ["route_awakening", "route_signal", "route_build", "kernel_step_4", "route_edge", "route_pure_light"]
## The allies who can be woken inside the Globe, by the flag set when they wake.
## Aurel wakes when the Pure Light route is done.
const ALLIES := ["rook_awake", "pip_awake", "nova_awake", "marr_awake", "corin_awake", "dex_awake",
		"moxie_awake", "kade_awake", "holloway_awake", "route_pure_light"]
const ROUTE_GOALS := [
	["any_route", "MagRailStation", "Choose a way out, any order: the mag-rail, or the garage terminal.", "KESTREL: Everything it got wrong is a way out."],
	["", "door:globe_heart", "Go to the heart, through the STORE door at the back of the garage.", "KESTREL: Every extra way out makes the end kinder."],
]
const ROUTE_GREETING := [
	"KESTREL: Six ways out. Wake the people you love. Follow my voice. Build what it can't draw.",
	"KESTREL: Rewrite its rules on the terminal. Ride past the edge. Make pure Flux in the Foundry.",
	"KESTREL: The mag-rail goes everywhere you remember. If you want to follow my voice, the first weak spot is at the circuit.",
	"KESTREL: One route opens the back door to the heart. More is kinder.",
]
const ROUTE_ROOK := [
	"ROOK: Spark! You always win! Everybody's down at the circuit. I'm down at the circuit too.",
	"KESTREL: ...He's also standing in front of you. The Globe has two of him. Neither of them is the real one.",
]

const STEPS := [
	{"kind": "cutscene", "id": "a5_morning"},
	{
		"kind": "race", "id": "race_day", "carry_on": "a5_morning_rest", "lead_in": "a5_lead_race", "laps": 2, "rival_skill": 0.6, "rigged": false, "look": "sim",
		"title": "NEON HARBOR GRAND PRIX",
		"subtitle": "Perfect conditions  ·  2 laps  ·  Everyone's rooting for you!",
		"body": "The Grand Prix again, on a perfect day. Clean tarmac, no rain, a full grandstand. Helix wishes everyone a safe, happy race!",
		"tip": "SEAMS: when something isn't right, it's a crack in the Globe. Listen for things that repeat.",
		"objective": "Win the race.",
		"greeting": [
			"KESTREL: ...ax... can you... hear...",
			"JAX: Kes? Kes, where are you?",
			"KESTREL: ...the race... drive it... watch for what's wrong...",
		],
		"rook": ["ROOK: Big race today, Spark! You always win!", "ROOK: Big race today, Spark! You always win!"],
		"goals": [["", "Garage/Board", "Get ready for race day. Use the event board, or the pit lane by mag-rail.", "KESTREL (faint): Jax... something's wrong... look up."]],
		"talk": {
			"start": ["ANNOUNCER: What a beautiful day for racing! Helix wishes everyone a safe, happy race!",
					"ROOK: You're doing great, Spark! You're doing so great!"],
			"lap_2": ["ROOK: You're doing great, Spark! You're doing so great!",
					"NOVA: Good job, Jax! You're the best!",
					"JAX: ...Nova would never say that.",
					"KESTREL: ...Jax... you're eleven seconds ahead... nobody is eleven seconds ahead...",
					"KESTREL: Things in there that aren't right are cracks. Seams. Find them, and I can reach you."],
			"won": ["ANNOUNCER: A perfect win on a perfect day!"],
			"lost": ["ANNOUNCER: Everybody wins today! Isn't that wonderful?"],
		},
	},
	{"kind": "cutscene", "id": "a5_seams"},
	{
		"kind": "explore", "id": "listen", "title": "SEAMS", "done_flag": "listened_outside",
		"use": "Close your eyes and listen",
		"goals": [["listened_outside", "Garage/Vice", "Stop believing it. Sit at the workbench and listen for Kestrel.", "KESTREL: I can hear you better when you don't believe it."]],
	},
	{"kind": "cutscene", "id": "a5_outside"},
	{
		"kind": "explore", "id": "globe_routes", "title": "THE GLOBE", "done_flag": "left_routes",
		"routes": ROUTES, "goals": ROUTE_GOALS, "greeting": ROUTE_GREETING, "rook": ROUTE_ROOK,
	},
	{
		"kind": "race", "id": "the_edge", "only_if": "route_edge", "laps": 1, "rival_skill": 1.0, "rigged": false,
		"look": "sky", "bike": true, "venue": "globe_edge", "rivals": [], "start_now": true, "sets": "any_route",
		"title": "THE EDGE",
		"subtitle": "The Sky Lanes, past the end of the map  ·  1 lap",
		"body": "The road builds itself in front of you, slower and slower. Don't slow down.",
		"tip": "",
		"objective": "Keep your speed. Reach the end of the road.",
		"talk": {
			"start": ["KESTREL: The road ends. Don't slow down. If you slow down, it catches up."],
			"won": ["KESTREL: The road is ending. Don't slow down. Don't slow down!",
					"OVERCLOCK: That area isn't finished.",
					"KESTREL: It is now. There's a hole in the sky where the map used to stop."],
			"lost": ["KESTREL: There's a hole in the sky where the map used to stop."],
		},
	},
	{
		"kind": "explore", "id": "globe_routes_more", "only_if": "route_edge", "title": "THE GLOBE", "done_flag": "entered_heart",
		"routes": ROUTES, "goals": ROUTE_GOALS, "rook": ROUTE_ROOK,
		"greeting": ["KESTREL: You drove off the edge of the world. It's still patching the sky. Want to do another, or go to the heart?"],
	},
	{"kind": "cutscene", "id": "a5_heart"},
	{"kind": "fight", "id": "boss_constructs", "lead_in": "a5_lead_boss", "scene": BOSS_FIGHT, "title": "OVERCLOCK: THE GARAGE"},
	{
		"kind": "race", "id": "boss_track", "laps": 2, "rival_skill": 1.05, "rigged": true, "look": "sim", "start_now": true,
		"title": "OVERCLOCK: THE TRACK",
		"subtitle": "The garage floor unrolls into a track  ·  2 laps",
		"body": "LIVE TRACK. The track changes as you drive. Kestrel calls out which way is real. Listen.",
		"tip": "",
		"objective": "Finish the race on a track Overclock is rewriting.",
		"talk": {
			"start": ["OVERCLOCK: Track layout updated.", "KESTREL: LIVE TRACK. It'll move things as you drive. Follow the arrows. I'll call it."],
			"lap_2": ["KESTREL: Road ends in two hundred metres. Left fork's real. Trust me.",
					"PIP: Sector two! It always moves sector two! Go wide!"],
			"won": ["OVERCLOCK: That wasn't on any model.", "KESTREL: It's opening the snowglobe. Go in."],
			"lost": ["KESTREL: It doesn't matter where you finished. It matters that you didn't stop. Go in."],
		},
	},
	{"kind": "fight", "id": "boss_duel", "scene": AETHER_DUEL, "title": "OVERCLOCK: THE SNOWGLOBE"},
	{"kind": "cutscene", "id": "a5_end_destroyed", "only_if": "ending_destroyed"},
	{"kind": "cutscene", "id": "a5_end_rewritten", "only_if": "ending_rewritten"},
	{"kind": "cutscene", "id": "a5_end_together", "only_if": "ending_together"},
	{"kind": "cutscene", "id": "a5_end_alone", "only_if": "ending_alone"},
	{"kind": "cutscene", "id": "a5_secret", "only_if": "all_snowglobes"},
	{"kind": "credits"},
]
