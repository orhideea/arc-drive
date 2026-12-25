## Act 3's story steps, added after Act 2's credits. Same format as Game.STORY.

const RED_LIGHT := "res://levels/red_light/red_light.tscn"
const PIT_FIGHT := "res://levels/pit_fight/pit_fight.tscn"
const FORGE_FIGHT := "res://levels/forge_fight/forge_fight.tscn"
const DRONE_CUP := "res://levels/drone_cup/drone_cup.tscn"

const STEPS := [
	# Act 3: Hijack.
	{"kind": "cutscene", "id": "a3_red_light"},
	{"kind": "fight", "id": "red_light", "lead_in": "a3_lead_red_light", "scene": RED_LIGHT, "title": "RED LIGHT", "objective": "Stop the truck."},
	{
		"kind": "explore", "id": "the_pit", "carry_on": "a3_red_light_rest", "title": "THE PIT", "done_flag": "pit_ready",
		"goals": [
			["seen_crossing", "door:kettle_crossing", "Walk back to Kettle & 9th, through the alley at the east end.", "KESTREL: There's a memorial at the bus stop, and a Helix van repainting the road as if nothing happened."],
			["pit_ready", "MagRailStation", "Find the Pit: mag-rail to the Lantern Market, then down the freight lift. Build a fight robot.", "KESTREL: The Pit's fighters know the old Guild tunnels better than anyone."],
		],
		"greeting": [
			"KESTREL: We need a countermeasure for hijacked cars. That takes parts Helix won't sell us.",
			"KESTREL: Moxie Calder's pit fights pay in parts. The Pit, under the Lantern Market.",
		],
		"rook": ["ROOK: Six people, Spark. He said 'fault' like it was the weather."],
	},
	{"kind": "fight", "id": "pit_fight", "lead_in": "a3_lead_pit", "scene": PIT_FIGHT, "title": "THE PIT", "objective": "Win 3 bouts.", "gives": "pit_brawler_frame"},
	{
		"kind": "explore", "id": "sealed_forge", "title": "THE SEALED FORGE", "done_flag": "sigil_3",
		"goals": [
			["met_aurel", "ManholeInspect", "Open the Guild manhole on Kettle Street.", "KESTREL: It's been waiting for a Guild core for sixty years."],
			["sigil_3", "ManholeInspect", "Follow Aurel's chalk arrows and trace the three door sigils.", "AUREL: Each sigil you learn opens one lock of the forge."],
		],
		"greeting": [
			"MARR: The Guild knew how to purge corrupt Flux. The proof is under your street.",
			"MARR: The manhole with the old sigil. It'll open for your core now. Ask for Brother Aurel.",
		],
		"rook": ["ROOK: The Foundry tunnels? Kids used to dare each other to go down there. Nobody did."],
	},
	{"kind": "cutscene", "id": "a3_forge"},
	{"kind": "fight", "id": "old_bones", "lead_in": "a3_lead_forge", "scene": FORGE_FIGHT, "title": "OLD BONES", "objective": "Defeat Hex.", "gives": "purge_sigil"},
	{
		"kind": "explore", "id": "wings", "title": "WINGS", "done_flag": "drone_ready",
		"goals": [["drone_ready", "MagRailStation", "Launch Kestrel's combat drone at Moxie's Drone Cup, the Pit (mag-rail).", "KESTREL: I would like to learn these propellers before anyone is shooting at them."]],
		"greeting": [
			"KESTREL: Jax. I have a body. It's small. It has propellers. I keep looking at it.",
			"KESTREL: Moxie's drone league is the safest place to test it. 'Safest' is relative.",
		],
		"rook": ["ROOK: Kestrel asked me if the propellers look okay. Twice. They look great, Kes."],
	},
	{"kind": "fight", "id": "drone_cup", "lead_in": "a3_lead_wings", "scene": DRONE_CUP, "title": "UNDERGROUND DRONE CUP", "objective": "Win 3 rounds."},
	{"kind": "cutscene", "id": "a3_rook"},
	{
		"kind": "explore", "id": "rook_choice", "title": "ROOK", "done_flag": "rook_decided",
		"goals": [["rook_decided", "Garage/RookTalk", "Decide what happens to Rook. Talk to Rook in the garage.", "KESTREL: The upload trace ran through Helix Mercy and ended in our garage."]],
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
		"kind": "race", "id": "kettle_500", "lead_in": "a3_lead_500", "laps": 3, "rival_skill": 1.08, "rigged": false, "rook_away_unless": "rook_convinced",
		"pit_stop": 3, "win_prize": 10000, "sets": "champion",
		"hijack": {"car": "Dex", "lap": 1, "flag": "stalled_hunter", "prompt": "HIJACKED CAR  ·  [E] fire Volt to stall it"},
		"fused": {"car": "Sable", "lap": 2, "flag": "sable_purged", "prompt": "FUSED CAR  ·  [E] fire a purge pulse  ·  or outrun it"},
		"title": "THE KETTLE 500",
		"subtitle": "Helix Championship final  ·  Kettle Circuit  ·  3 laps  ·  Rain",
		"body": "The legal championship final. Helix has entered hunter cars running your own suspension. They'll stay on your line and try to put you in the wall. Win it, and stay alive.",
		"tip": "Red-magenta car: hijacked. Pull alongside and press [E] to stall it with Volt.",
		"objective": "Win the championship. Make a pit stop on lap 3.",
		"goals": [["", "Garage/Board", "Race the Kettle 500. Check the event board when you're ready.", "KESTREL: Helix has hunter cars on the grid. Win it, and stay alive."]],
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
	{
		"kind": "explore", "id": "a_week_later", "title": "A WEEK LATER", "done_flag": "arm_built",
		"rook_away_unless": "arm_built", "use": "Finish the new arm",
		"goals": [["arm_built", "Garage/Vice", "Finish the new arm at the workbench.", "KESTREL: Mercy offered a Helix arm for free. That is what worries me."]],
	},
	{"kind": "cutscene", "id": "a3_end", "sets": "has_augments"},
	{
		"kind": "explore", "id": "augments", "title": "AUGMENTS", "done_flag": "fitted_augment",
		"goals": [["fitted_augment", "Garage/CarOnLift", "Fit your first augment: the car's parts screen, SUIT tab.", "KESTREL: Four slots now. Arm, Legs, Spine, Eyes. They fit like car parts."]],
		"greeting": [
			"KESTREL: You have four augment slots now. Arm, Legs, Spine, Eyes. They fit like car parts.",
			"KESTREL: Arm: your heavy attacks chain lightning. Legs: double jump and a longer dodge. Spine: you cool down faster after dodging. Eyes: you get longer to parry, and you can see the swing coming.",
			"JAX: Kes, are you okay?",
			"KESTREL: You were dead for forty seconds. I counted every one. Ask me again in a week.",
		],
		"rook": ["ROOK: Marr gave you upgrades. I got a new arm. We're a matching set."],
	},
	{"kind": "credits"},
]
