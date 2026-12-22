extends RefCounted
## The people of Neon Harbor who fill the streets and stands: ordinary Persons, each dressed
## at random from everything Person can wear. The same random seed gives the same people.

const PersonScript := preload("res://characters/person.gd")
const SKIN_COLORS := [Color(0.96, 0.8, 0.69), Color(0.93, 0.77, 0.67), Color(0.85, 0.65, 0.48), Color(0.7, 0.49, 0.34),
		Color(0.52, 0.35, 0.24), Color(0.38, 0.25, 0.18)]
const CLOTHES_COLORS := [Color(0.1, 0.11, 0.15), Color(0.2, 0.17, 0.13), Color(0.08, 0.2, 0.25), Color(0.34, 0.08, 0.12),
		Color(0.17, 0.22, 0.12), Color(0.45, 0.38, 0.28), Color(0.62, 0.12, 0.4), Color(0.08, 0.42, 0.5),
		Color(0.55, 0.55, 0.6), Color(0.75, 0.45, 0.1), Color(0.3, 0.16, 0.48), Color(0.12, 0.2, 0.42)]
const NEON_COLORS := [Color(0, 0.9, 1), Color(1, 0.15, 0.6), Color(1, 0.65, 0.1), Color(0.6, 0.3, 1), Color(0.3, 1, 0.5)]
const HAIR_COLORS := [Color(0.06, 0.04, 0.03), Color(0.06, 0.04, 0.03), Color(0.25, 0.13, 0.06), Color(0.55, 0.38, 0.18),
		Color(0.7, 0.68, 0.7)]
const HAIR_STYLES := ["short", "short", "long", "long", "bun", "undercut", "spiky", "mohawk", "twin_tails", "beanie"]
const PATTERNS := ["plain", "plain", "stripe", "split", "chevron"]


static func make(random: RandomNumberGenerator) -> PersonScript:
	var person := PersonScript.new()
	person.female = random.randf() < 0.5
	person.skin_color = pick(random, SKIN_COLORS)
	person.hand_color = person.skin_color
	person.hair = pick(random, HAIR_STYLES)
	person.hair_glow = random.randf() < 0.2
	person.hair_color = pick(random, NEON_COLORS if person.hair_glow or random.randf() < 0.15 else HAIR_COLORS)
	person.top_color = pick(random, CLOTHES_COLORS)
	person.sleeve_color = person.top_color
	person.bottom_color = pick(random, CLOTHES_COLORS).darkened(0.35)
	person.shoe_color = pick(random, CLOTHES_COLORS).darkened(0.6)
	person.seam_color = pick(random, NEON_COLORS) if random.randf() < 0.4 else Color.BLACK
	person.accent_color = pick(random, NEON_COLORS)
	person.top_pattern = pick(random, PATTERNS)
	person.jacket_color = pick(random, CLOTHES_COLORS)

	var gear := PackedStringArray()
	var layer := random.randf()
	if layer < 0.45:
		gear.append("jacket")
	elif layer < 0.75:
		gear.append("long_coat")
	else:
		# Short or bare sleeves show under no jacket.
		if random.randf() < 0.4:
			person.sleeve_color = person.skin_color
			if random.randf() < 0.5:
				person.tattoos = PackedStringArray(["left_arm"] if random.randf() < 0.5 else ["right_arm", "neck"])
				person.tattoo_glow = random.randf() < 0.4
				person.tattoo_color = person.accent_color.darkened(0.0 if person.tattoo_glow else 0.8)
	if person.female and layer >= 0.3 and random.randf() < 0.4:
		gear.append("skirt")
	if random.randf() < 0.12:
		gear.append("hood")
		person.hair = "short"
	elif random.randf() < 0.25:
		gear.append("scarf")
	if random.randf() < 0.2:
		gear.append("bag" if random.randf() < 0.6 else "backpack")
	if random.randf() < 0.15:
		gear.append(pick(random, ["glasses", "goggles", "headset", "visor"]))
	person.gear = gear
	if random.randf() < 0.2:
		person.piercings = PackedStringArray(["ears", "nose"] if random.randf() < 0.5 else ["brow", "lip"])
	return person


static func pick(random: RandomNumberGenerator, choices: Array) -> Variant:
	return choices[random.randi() % choices.size()]
