extends RefCounted
## The parts Jax can fit to the Mark One suit (the Pit robot is built the same way) and to
## the combat drone, the figures they add up to, and the paint. The fights use these figures,
## so what the garage says is what happens in the ring.

const SLOTS := {
	"suit": ["plating", "arms", "cooling", "legs", "aug_arm", "aug_legs", "aug_spine", "aug_eyes"],
	"drone": ["frame", "weapon", "battery", "thrusters"],
}
const SLOT_LABELS := {
	"plating": "PLATING  -  armour and health",
	"arms": "ARMS  -  light and heavy damage",
	"cooling": "COOLING  -  heat",
	"legs": "LEGS  -  speed and dodge",
	"aug_arm": "AUGMENT: ARM",
	"aug_legs": "AUGMENT: LEGS",
	"aug_spine": "AUGMENT: SPINE",
	"aug_eyes": "AUGMENT: EYES",
	"frame": "FRAME  -  armour against speed",
	"weapon": "WEAPON  -  bolt damage and fire rate",
	"battery": "BATTERY / SHIELD",
	"thrusters": "THRUSTERS  -  speed and dash",
}
## The figures with the standard parts, which match the Mark One and the drone as the story gives them.
const BASE := {
	"suit": {"health": 100.0, "armour": 0.0, "light": 9.0, "heavy": 22.0, "heat_limit": 100.0, "cooling": 20.0,
			"speed": 6.5, "dodge": 4.0, "dodge_wait": 0.5, "weight": 120.0},
	"drone": {"health": 100.0, "armour": 0.0, "shield": 0.0, "damage": 1.0, "fire_rate": 4.0,
			"speed": 7.0, "dash": 18.0, "weight": 10.0},
}
## What every kilogram over the standard weight takes off speed and dodge.
const WEIGHT_COST := {
	"suit": {"speed": 0.025, "dodge": 0.012},
	"drone": {"speed": 0.2, "dash": 0.4},
}

## Every part: slot, name, price, what it is, and what it adds to the figures.
## A part with price 0 is the standard one. "market" parts are only sold in the Lantern Market.
const PARTS := {
	"loader_plating": {"slot": "plating", "name": "Loader Plating", "price": 0, "add": {},
			"text": "The plates the loader came with. They stop dropped engines."},
	"stripped_plating": {"slot": "plating", "name": "Stripped Frame", "price": 700, "add": {"health": -20.0, "weight": -30.0},
			"text": "Plates off, weight gone. Don't get hit."},
	"scrap_plating": {"slot": "plating", "name": "Scrap Layers", "price": 900, "add": {"health": 30.0, "weight": 20.0},
			"text": "Car doors, mostly. Rook welded them on."},
	"brass_plating": {"slot": "plating", "name": "Guild Brass Plate", "price": 2200, "gear": "chest_plate",
			"add": {"health": 40.0, "armour": 0.15, "weight": 35.0},
			"text": "Old Foundry brass. Heavy, and it shrugs hits off."},
	"warden_plating": {"slot": "plating", "name": "Warden Shell", "price": 3800, "market": true, "gear": "chest_plate",
			"add": {"health": 60.0, "armour": 0.25, "weight": 30.0},
			"text": "Stolen Helix Retrieval armour. The serial number is still warm."},
	"cargo_clamps": {"slot": "arms", "name": "Cargo Clamps", "price": 0, "add": {},
			"text": "Built to lift engines. They punch well enough."},
	"quick_servos": {"slot": "arms", "name": "Quick Servos", "price": 900, "add": {"light": 4.0, "heavy": -4.0, "weight": -10.0},
			"text": "Light arms: sharper jabs, softer hooks."},
	"piston_hammers": {"slot": "arms", "name": "Piston Hammers", "price": 1600, "add": {"heavy": 12.0, "weight": 20.0},
			"text": "A pit fighter's favourite. The heavy blow lands like a lorry."},
	"retrieval_gauntlets": {"slot": "arms", "name": "Retrieval Gauntlets", "price": 3400, "market": true,
			"add": {"light": 5.0, "heavy": 10.0, "weight": 5.0},
			"text": "Stolen from a Retrieval locker. Nobody asked Helix."},
	"radiator_fins": {"slot": "cooling", "name": "Radiator Fins", "price": 0, "add": {},
			"text": "Fins and a fan. It cools when you stop swinging."},
	"coolant_loop": {"slot": "cooling", "name": "Coolant Loop", "price": 800, "add": {"cooling": 12.0, "weight": 8.0},
			"text": "Sheds heat much faster once you back off."},
	"heat_stack": {"slot": "cooling", "name": "Heat Sink Stack", "price": 1500, "add": {"heat_limit": 40.0, "weight": 14.0},
			"text": "Room for more heavy blows before the suit stalls."},
	"black_coolant": {"slot": "cooling", "name": "Cryo Cell", "price": 2600, "market": true,
			"add": {"heat_limit": 40.0, "cooling": 15.0, "weight": 6.0},
			"text": "Out of a Helix server room. It never gets warm."},
	"lift_legs": {"slot": "legs", "name": "Lift Legs", "price": 0, "add": {},
			"text": "Steady, strong, slow to argue with."},
	"sprint_servos": {"slot": "legs", "name": "Sprint Servos", "price": 1000, "add": {"speed": 1.0, "weight": -8.0},
			"text": "Quicker on its feet."},
	"thruster_boots": {"slot": "legs", "name": "Thruster Boots", "price": 1900,
			"add": {"dodge": 1.2, "dodge_wait": -0.15, "weight": 8.0},
			"text": "A kick of gas: longer dodges, more often."},

	# Marr's augments, shown once Jax has them. The fights read which are fitted.
	"no_arm": {"slot": "aug_arm", "name": "Empty", "price": 0, "add": {}, "text": "Jax's own arm."},
	"volt_fist": {"slot": "aug_arm", "name": "Volt Fist", "price": 0, "add": {},
			"text": "Heavy attacks chain lightning to anyone close. It tingles. Marr says that's normal."},
	"no_legs": {"slot": "aug_legs", "name": "Empty", "price": 0, "add": {}, "text": "Jax's own legs."},
	"spring_servos": {"slot": "aug_legs", "name": "Spring Servos", "price": 0, "add": {"dodge": 1.2},
			"text": "Jump again in mid-air, and dodge further. Jax keeps falling up stairs."},
	"no_spine": {"slot": "aug_spine", "name": "Empty", "price": 0, "add": {}, "text": "Jax's own spine."},
	"frost_spine": {"slot": "aug_spine", "name": "Frost Spine", "price": 0, "add": {},
			"text": "Heat drains faster after a dodge. A cold line down your back, always."},
	"no_eyes": {"slot": "aug_eyes", "name": "Empty", "price": 0, "add": {}, "text": "Jax's own eyes."},
	"weakness_lens": {"slot": "aug_eyes", "name": "Weakness Lens", "price": 0, "add": {},
			"text": "Longer to parry, and the ring turns amber before an enemy swings. Everything has a seam."},

	"scout_frame": {"slot": "frame", "name": "Scout Frame", "price": 0, "add": {},
			"text": "A plain league frame."},
	"racer_frame": {"slot": "frame", "name": "Racer Frame", "price": 900, "size": 0.85, "add": {"health": -25.0, "weight": -4.0},
			"text": "Thin struts. Very fast, very breakable."},
	"shell_frame": {"slot": "frame", "name": "Shell Frame", "price": 1400, "size": 1.25,
			"add": {"health": 40.0, "armour": 0.15, "weight": 5.0},
			"text": "A plated shell. Slower, and much harder to knock down."},
	"pulse_emitter": {"slot": "weapon", "name": "Pulse Emitter", "price": 0, "add": {},
			"text": "One bolt at a time."},
	"twin_emitter": {"slot": "weapon", "name": "Twin Emitter", "price": 1200, "add": {"fire_rate": 2.5, "weight": 2.0},
			"text": "Fires much faster."},
	"lance_coil": {"slot": "weapon", "name": "Lance Coil", "price": 1600, "add": {"damage": 1.0, "fire_rate": -1.5, "weight": 3.0},
			"text": "Slow, but each bolt counts twice."},
	"talon_emitter": {"slot": "weapon", "name": "Helix Talon", "price": 3600, "market": true,
			"add": {"damage": 1.0, "fire_rate": 1.0, "weight": 2.0},
			"text": "A stolen Retrieval drone's gun. Fast and it hurts."},
	"stock_cell": {"slot": "battery", "name": "Stock Cell", "price": 0, "add": {},
			"text": "Powers it. That's all it does."},
	"big_cell": {"slot": "battery", "name": "Big Cell", "price": 800, "add": {"health": 30.0, "weight": 3.0},
			"text": "More charge to lose before it falls."},
	"buffer_shield": {"slot": "battery", "name": "Buffer Shield", "price": 1300, "add": {"shield": 30.0, "weight": 2.0},
			"text": "A shield that fills again after a moment without hits."},
	"aegis_mesh": {"slot": "battery", "name": "Aegis Mesh", "price": 3200, "market": true, "add": {"shield": 60.0, "weight": 3.0},
			"text": "Police shielding, off the back of a van."},
	"stock_thrusters": {"slot": "thrusters", "name": "Stock Fans", "price": 0, "add": {},
			"text": "Four little rotors."},
	"vector_thrusters": {"slot": "thrusters", "name": "Vector Thrusters", "price": 1100, "add": {"speed": 1.2, "dash": 5.0},
			"text": "Tilting rotors: faster, with a longer dash."},
	"ghost_thrusters": {"slot": "thrusters", "name": "Ghost Jets", "price": 2900, "market": true,
			"add": {"speed": 2.0, "dash": 8.0, "weight": -2.0},
			"text": "Silent Helix jets. Very hot, in both senses."},
}

## The looks a design starts with. They match the models, so only changed colours are painted on.
const DEFAULT_SUIT := {"paint": Color(0.35, 0.36, 0.4), "plating": Color(0.22, 0.23, 0.26), "neon": Color(0, 1.4, 1.8), "visor": false}
const DEFAULT_DRONE := {"paint": Color(0.15, 0.16, 0.2), "neon": Color(0, 0.9, 1)}

## The stat bars' rows: label, stat, the value that fills the bar, whether lower is better,
## how to write it, and what to multiply it by first.
const ROWS := {
	"suit": [
		["HEALTH", "health", 200.0, false, "%d", 1.0],
		["ARMOUR", "armour", 0.5, false, "%d%%", 100.0],
		["LIGHT HIT", "light", 20.0, false, "%d", 1.0],
		["HEAVY HIT", "heavy", 40.0, false, "%d", 1.0],
		["HEAT LIMIT", "heat_limit", 160.0, false, "%d", 1.0],
		["COOLING", "cooling", 40.0, false, "%d /s", 1.0],
		["SPEED", "speed", 9.0, false, "%.1f m/s", 1.0],
		["DODGE", "dodge", 6.0, false, "%.1f m", 1.0],
		["DODGE WAIT", "dodge_wait", 0.6, true, "%.2f s", 1.0],
		["WEIGHT", "weight", 200.0, true, "%d kg", 1.0],
	],
	"drone": [
		["HULL", "health", 200.0, false, "%d", 1.0],
		["ARMOUR", "armour", 0.5, false, "%d%%", 100.0],
		["SHIELD", "shield", 60.0, false, "%d", 1.0],
		["BOLT DAMAGE", "damage", 3.0, false, "%d", 1.0],
		["FIRE RATE", "fire_rate", 8.0, false, "%.1f /s", 1.0],
		["SPEED", "speed", 11.0, false, "%.1f m/s", 1.0],
		["DASH", "dash", 28.0, false, "%d m/s", 1.0],
		["WEIGHT", "weight", 25.0, true, "%d kg", 1.0],
	],
}


## The standard part for a slot.
static func standard(slot: String) -> String:
	for id: String in PARTS:
		if PARTS[id].slot == slot and PARTS[id].price == 0:
			return id
	return ""


## The part in a slot, given the fitted parts as slot -> id.
static func fitted(slot: String, rig: Dictionary) -> Dictionary:
	return PARTS[rig.get(slot, standard(slot))]


## Every figure for the suit or drone ("kind") with the fitted parts.
static func of(kind: String, rig: Dictionary) -> Dictionary:
	var stats: Dictionary = BASE[kind].duplicate()
	for slot: String in SLOTS[kind]:
		var add: Dictionary = fitted(slot, rig).add
		for stat: String in add:
			stats[stat] += add[stat]
	var extra_weight: float = stats.weight - BASE[kind].weight
	for stat: String in WEIGHT_COST[kind]:
		stats[stat] -= extra_weight * WEIGHT_COST[kind][stat]
	stats.armour = clampf(stats.armour, 0.0, 0.5)
	return stats


## Puts the chosen colours, visor and plating on a suit or robot model (a Person).
static func paint_suit(model: Node3D, design: Dictionary, rig: Dictionary) -> void:
	if design.paint != DEFAULT_SUIT.paint:
		model.top_color = design.paint
		model.hand_color = design.paint
	if design.plating != DEFAULT_SUIT.plating:
		model.sleeve_color = design.plating
		model.bottom_color = design.plating
	if design.neon != DEFAULT_SUIT.neon:
		model.seam_color = design.neon
	var gear: PackedStringArray = model.gear.duplicate()
	if design.visor:
		gear.append("visor")
	var plating := fitted("plating", rig)
	if plating.has("gear"):
		gear.append(plating.gear)
	if gear != model.gear:
		model.gear = gear


## Builds the combat drone's shape under `body`: a hull, four rotors and lights.
static func build_drone(body: Node3D, paint: Color, neon: Color, size := 1.0) -> void:
	var props: GDScript = load("res://cutscene/cutscene_props.gd")
	var shape := Node3D.new()
	shape.scale = Vector3.ONE * size
	body.add_child(shape)
	props.add_box(shape, Vector3(0.5, 0.18, 0.5), Vector3.ZERO, paint)
	props.add_box(shape, Vector3(0.2, 0.06, 0.08), Vector3(0, 0, -0.27), neon, 3.0)
	props.add_box(shape, Vector3(0.36, 0.05, 0.03), Vector3(0, 0.08, 0.26), neon, 3.0)
	for x: float in [-0.35, 0.35]:
		for z: float in [-0.35, 0.35]:
			props.add_box(shape, Vector3(0.22, 0.02, 0.22), Vector3(x, 0.1, z), Color(0.5, 0.52, 0.58))
	props.add_light(shape, Vector3(0, -0.2, 0), neon, 1.5, 3.0)
