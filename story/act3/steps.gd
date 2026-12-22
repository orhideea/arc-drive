## Act 3's story steps, added after Act 2's credits. Same format as Game.STORY.

const RED_LIGHT := "res://levels/red_light/red_light.tscn"
const PIT_FIGHT := "res://levels/pit_fight/pit_fight.tscn"
const FORGE_FIGHT := "res://levels/forge_fight/forge_fight.tscn"
const DRONE_CUP := "res://levels/drone_cup/drone_cup.tscn"

const STEPS := [
	# Act 3: Hijack.
	{"kind": "cutscene", "id": "a3_red_light"},
	{"kind": "fight", "id": "red_light", "scene": RED_LIGHT, "title": "RED LIGHT", "objective": "Stop the truck."},
	{
		"kind": "explore", "id": "the_pit", "title": "THE PIT", "done_flag": "pit_ready",
		"goals": [
			["seen_crossing", "door:kettle_crossing", "Kettle & 9th, the morning after. Through the alley at the east end"],
			["pit_ready", "MagRailStation", "Moxie Calder's Pit, under the Lantern Market (mag-rail). Build a fight robot"],
		],
		"greeting": [
			"KESTREL: We need a countermeasure for hijacked cars. That takes parts Helix won't sell us.",
			"KESTREL: Moxie Calder's pit fights pay in parts. The Pit, under the Lantern Market.",
		],
		"rook": ["ROOK: Six people, Spark. He said 'fault' like it was the weather."],
	},
	{"kind": "fight", "id": "pit_fight", "scene": PIT_FIGHT, "title": "THE PIT", "objective": "Win 3 bouts.", "gives": "pit_brawler_frame"},
	{
		"kind": "explore", "id": "sealed_forge", "title": "THE SEALED FORGE", "done_flag": "sigil_3",
		"goals": [
			["met_aurel", "ManholeInspect", "Marr says the Guild could purge bad Flux. Climb down the Guild manhole"],
			["sigil_3", "ManholeInspect", "Follow Aurel. Trace the three door sigils"],
		],
		"greeting": [
			"MARR: The Guild knew how to purge corrupt Flux. The proof is under your street.",
			"MARR: The manhole with the old sigil. It'll open for your core now. Ask for Brother Aurel.",
		],
		"rook": ["ROOK: The Foundry tunnels? Kids used to dare each other to go down there. Nobody did."],
	},
	{"kind": "cutscene", "id": "a3_forge"},
	{"kind": "fight", "id": "old_bones", "scene": FORGE_FIGHT, "title": "OLD BONES", "objective": "Defeat Hex.", "gives": "purge_sigil"},
	{
		"kind": "explore", "id": "wings", "title": "WINGS", "done_flag": "drone_ready",
		"goals": [["drone_ready", "MagRailStation", "Kestrel has a body now. Moxie's Drone Cup, the Pit (mag-rail)"]],
		"greeting": [
			"KESTREL: Jax. I have a body. It's small. It has propellers. I keep looking at it.",
			"KESTREL: Moxie's drone league is the safest place to test it. 'Safest' is relative.",
		],
		"rook": ["ROOK: Kestrel asked me if the propellers look okay. Twice. They look great, Kes."],
	},
	{"kind": "fight", "id": "drone_cup", "scene": DRONE_CUP, "title": "UNDERGROUND DRONE CUP", "objective": "Win 3 rounds."},
	{"kind": "cutscene", "id": "a3_rook"},
	{
		"kind": "explore", "id": "rook_choice", "title": "ROOK", "done_flag": "rook_decided",
		"goals": [["rook_decided", "Garage/RookTalk", "Decide what happens to Rook"]],
		"choice": {
			"flag": "rook_decided",
			"prompt": "Talk to Rook",
			"title": "ROOK",
			"intro": [
				"KESTREL: Convince: Rook keeps sending things to Overclock, but only what we give them. Rook stays.",
				"KESTREL: Stop: you tell Rook to go. Rook won't run. Rook will just go.",
				"KESTREL: Expose: you call Holloway. Helix lawyers will get Rook out. And they'll punish Pip.",
				"KESTREL: I like Rook, Jax. That isn't a vote. I just wanted you to know.",
			],
			"options": [
				{
					"id": "convince", "label": "CONVINCE", "note": "Rook becomes a double agent, and stays in your crew.", "sets": "rook_convinced",
					"lines": ["JAX: Keep sending. But you send what I give you.", "ROOK: And Pip?", "JAX: We'll find another way. We'll find it together, this time."],
				},
				{
					"id": "stop", "label": "STOP", "note": "Rook leaves the garage.", "sets": "rook_stopped",
					"lines": ["JAX: Get out.", "ROOK: Spark-", "JAX: Get out of my garage.", "Rook goes. Rook doesn't run."],
				},
				{
					"id": "expose", "label": "EXPOSE", "note": "Call Holloway. Helix will punish Pip for it.", "sets": "rook_exposed",
					"lines": ["JAX: Holloway. Kettle Street. It's Rook.", "HOLLOWAY: ...You sure, Kettle?", "JAX: No."],
				},
			],
		},
	},
	{
		"kind": "race", "id": "kettle_500", "laps": 2, "rival_skill": 1.08, "rigged": false, "rook_away_unless": "rook_convinced",
		"hijack": {"car": "Dex", "lap": 1, "flag": "stalled_hunter", "prompt": "HIJACKED CAR  ·  [E] fire Volt to stall it"},
		"fused": {"car": "Sable", "lap": 2, "flag": "sable_purged", "prompt": "FUSED CAR  ·  [E] fire a purge pulse  ·  or outrun it"},
		"title": "THE KETTLE 500",
		"subtitle": "Helix Championship final  ·  Kettle Circuit  ·  2 laps  ·  Rain",
		"body": "The legal championship final. Helix has entered hunter cars running your own suspension. They'll stay on your line and try to put you in the wall. Win it, and stay alive.",
		"tip": "Red-magenta car: hijacked. Pull alongside and press [E] to stall it with Volt.",
		"objective": "Win the championship.",
		"goals": [["", "Garage/Board", "The Kettle 500. Check the event board when you're ready"]],
		"greeting": ["KESTREL: The Kettle 500. Kettle Circuit. This is the big one."],
		"rook": ["ROOK: I'm on the wall tonight. I'm not going anywhere."],
		"talk": {
			"start": ["DEE CALLOWAY: The Kettle 500! Helix's new prototypes up front, and the Kettle Street Problem in fourth!",
					"SOLENNE: Race safely, everyone. Helix is watching over you.",
					"KESTREL: Hunter cars are running your geometry. They'll brake where you brake. Don't."],
			"lap_2": ["OVERCLOCK: You're racing yourself, Jax. How does it feel?", "JAX: Slow."],
			"hijack": ["KESTREL: That car isn't being driven by a person any more. Don't race it. Avoid it, or stall it."],
			"hijack_stopped": ["KESTREL: Stalled. Its engine's just flickering now."],
			"fused": ["DEE CALLOWAY: What is- what is THAT? Is that a car?", "KESTREL: Its core is fusing with the chassis. The driver's still inside, Jax.",
					"KESTREL: If we purge it, they live."],
			"fused_stopped": ["KESTREL: The red's draining out of it. Sable's crawling out. Alive.", "SABLE: What... what happened to my car?"],
			"won": ["DEE CALLOWAY: The Kettle Street Problem is your Helix Champion! Helix- Helix congratulates... Helix.",
					"SOLENNE: Congratulations, Jax. Welcome to the family."],
			"lost": ["KESTREL: You're alive. That counts. I'm counting it."],
		},
	},
	{"kind": "cutscene", "id": "a3_pitlane"},
	{"kind": "cutscene", "id": "a3_end"},
	{"kind": "credits"},
]
