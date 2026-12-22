## Act 4's story steps, added after Act 3's credits. Same format as Game.STORY.
## Act 4's missions are their own scenes, run as "fight" steps. Puppet fights (cure or
## clear) share levels/puppet_fight; the tower atrium uses it as it is, with "waves".

const MERCY := "res://levels/mercy/mercy.tscn"
const LIGHTS_OUT := "res://levels/lights_out/lights_out.tscn"
const INSIDE := "res://levels/inside/inside.tscn"
const MARR_CHOICE := "res://levels/marr_choice/marr_choice.tscn"
const PUPPET_FIGHT := "res://levels/puppet_fight/puppet_fight.tscn"
const SIEGE := "res://levels/siege/siege.tscn"
const HEX_ROOF := "res://levels/hex_roof/hex_roof.tscn"

const STEPS := [
	{"kind": "cutscene", "id": "a4_previously"},
	{
		"kind": "explore", "id": "noodle_stall", "title": "11:02 P.M.", "done_flag": "finished_noodles",
		"goals": [["finished_noodles", "door:noodle_stall", "Finish your noodles at Auntie Shu's, across the street.", "ROOK: I'm buying. Sit down for five minutes before the night gets long."]],
		"greeting": ["KESTREL: Rook's buying. Auntie Shu's, across the street. I will watch you eat. It's fine. I like watching."],
		"rook": ["ROOK: Noodles. Now. I'm buying, which means you're buying."],
	},
	{"kind": "cutscene", "id": "a4_contagion"},
	{
		"kind": "explore", "id": "to_mercy", "carry_on": "a4_contagion_rest", "title": "WAVE 3: CONTAGION", "done_flag": "at_mercy",
		"goals": [["at_mercy", "MagRailStation", "Get to Helix Mercy and find Pip (mag-rail).", "KESTREL: Pip's regulator is a Helix implant. Pip will be one of them."]],
		"greeting": [
			"KESTREL: Every Helix implant in the city went quiet at once. One person in three.",
			"KESTREL: The mag-rail still runs. Helix Mercy. Pip.",
		],
		"rook": ["ROOK: Why are we standing here? Spark. The train. Now."],
	},
	{"kind": "fight", "id": "mercy", "lead_in": "a4_lead_mercy", "scene": MERCY, "title": "MERCY", "gives": "mark3_shell"},
	{"kind": "fight", "id": "lights_out", "lead_in": "a4_lead_lights", "scene": LIGHTS_OUT, "title": "LIGHTS OUT", "clear": 2, "gives": "squad_uplink"},
	{"kind": "cutscene", "id": "a4_spine"},
	{"kind": "fight", "id": "inside", "scene": INSIDE, "title": "INSIDE"},
	{"kind": "fight", "id": "lights_out_2", "scene": LIGHTS_OUT, "title": "LIGHTS OUT", "gives": "mercy_pulse"},
	{
		"kind": "explore", "id": "to_old_lab", "title": "PIER FOUR", "done_flag": "at_old_lab",
		"goals": [
			["seen_corin_plaque", "MagRailStation", "Optional: Visit the cemetery and read the plaque (mag-rail).", "KESTREL: There is a name on it that you may need to say later."],
			["at_old_lab", "MagRailStation", "Find Marr at the old Helix lab, Pier Four (mag-rail).", "KESTREL: The node's owner tag says I.MARR."],
		],
		"greeting": [
			"KESTREL: Pip named the new pulse. Mercy Pulse. It's on the parts rack. Pip wants credit.",
			"KESTREL: Marr isn't answering. Her lock-up's empty. There's one place left: the old Helix lab on Pier Four.",
		],
		"rook": ["ROOK: I'm not coming to Pier Four. If I see her I'll say something. Go. Bring back answers."],
	},
	{"kind": "cutscene", "id": "a4_marr"},
	{"kind": "fight", "id": "marr_choice", "scene": MARR_CHOICE, "title": "ILSE"},
	{
		"kind": "explore", "id": "the_climb", "title": "THE CLIMB", "done_flag": "reached_crown",
		"goals": [["reached_crown", "door:crown_climb", "Climb the ladder shaft in the back court of Kettle Street.", "KESTREL: The Tower's in the Crown. This is the only way up."]],
		"greeting": ["KESTREL: The Tower is in the Crown, and nothing runs between the cities. There is one way up: the sealed ladder."],
		"rook": ["ROOK: Up the ladder? Spark, nobody's been up there in sixty years. Bring me back some sky."],
	},
	{
		"kind": "fight", "id": "tower_atrium", "only_if": "tower_by_force", "scene": PUPPET_FIGHT,
		"title": "HELIX TOWER\nNo codes. The atrium, the hard way.",
		"stage": "helix_tower", "start": [0, 0.3, 19], "facing": 0,
		"done_title": "ATRIUM CLEARED", "done_text": "The service lift doors are bent, but the car still runs.",
		"waves": [
			{
				"objective": "Fight up the atrium (1 of 2)",
				"lines": ["SECURITY: Welcome to Helix. Do you have an appointment?", "KESTREL: They're puppets, Jax. Purge and cure, if you can."],
				"enemies": [["puppet", -3, 12], ["puppet", 3, 12], ["puppet", 0, 9], ["trooper", -5, 8]],
			},
			{
				"objective": "Fight up the atrium (2 of 2)",
				"lines": ["KESTREL: Wardens by the lift. No one inside those."],
				"enemies": [["trooper", -2, 8], ["trooper", 2, 8], ["shock", 0, 5], ["puppet", 4, 10]],
			},
		],
	},
	{
		"kind": "explore", "id": "tower", "start_place": "helix_tower", "title": "HELIX TOWER", "done_flag": "found_solenne",
		"goals": [["found_solenne", "door:crown_climb", "Get into Helix Tower and find Solenne on floor 120.", "KESTREL: Solenne has stopped answering anyone. Overclock's core is in the spire."]],
		"greeting": ["KESTREL: Helix Tower. A hundred and twenty floors. Overclock's core is in the spire. Solenne has stopped answering anyone."],
		"rook": ["ROOK: Pip's watching the Tower from her hospital bed. She says the lights are wrong. Go."],
	},
	{"kind": "cutscene", "id": "a4_tower"},
	{"kind": "fight", "id": "siege", "lead_in": "a4_lead_siege", "scene": SIEGE, "title": "SIEGE"},
	{"kind": "fight", "id": "hex_roof", "scene": HEX_ROOF, "title": "THE ROOF", "gives": "aether_shard"},
	{"kind": "cutscene", "id": "a4_end"},
	{"kind": "credits"},
]
