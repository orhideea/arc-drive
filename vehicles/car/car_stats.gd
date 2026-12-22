extends RefCounted
## The engineering behind the car: turns a garage design and a set of parts into the
## numbers it drives with, and the figures the garage shows. car.gd drives with these, so
## what the garage says is what the track does.
##
## Drive force F = 2 x engine power (two driven wheels).
## Resistance = drag x speed² (air) + 0.1 x mass x speed (rolling, the physics world's damping).
## Acceleration = (F - resistance) / mass, and top speed is where the two forces are equal.
## Braking force = 4 wheels x brake x 60 physics steps a second, so heavier cars stop later.

## The car before any parts or design, matching car.gd and car.tscn.
const BASE_ENGINE := 4500.0
const BASE_BOOST := 2500.0
const BASE_REFILL := 0.1
const BASE_MASS := 1000.0
const BASE_GRIP := 4.0
const BASE_DOWNFORCE := 1.2
const BRAKE := 30.0
const ROLLING := 0.1
const GRAVITY := 9.8
## Grip and mass of the starting car, which counts as 100 % grip.
const START_GRIP := 4.48
const START_MASS := 1105.0
## The speed in m/s that grip is rated at.
const CORNER_SPEED := 40.0
## Drag coefficient of the starting shape.
const START_DRAG_COEFFICIENT := 0.34


## Every figure for this design with these parts fitted.
static func of(design: Dictionary, parts: Array) -> Dictionary:
	var engine := BASE_ENGINE
	var stats := {
		"boost_power": BASE_BOOST,
		"boost_refill": BASE_REFILL,
		"shielding": 0.0,
		"mass": BASE_MASS + design_mass_change(design),
	}
	var wheel_grip := BASE_GRIP + design_grip(design)
	for part: Part in parts:
		engine += part.engine_power
		wheel_grip += part.grip
		for stat in stats:
			stats[stat] += part.get(stat)
	stats.shielding = clampf(stats.shielding, 0.0, 1.0)

	var mass: float = stats.mass
	var drag_factor := drag(design)
	var force := engine * 2.0
	# Solves drag x v² + rolling x mass x v = force for v.
	var rolling := ROLLING * mass
	var top := (sqrt(rolling * rolling + 4.0 * drag_factor * force) - rolling) / (2.0 * drag_factor)
	stats.top_speed = top * 3.6
	stats.zero_to_100 = time_to(100.0 / 3.6, force, drag_factor, mass)
	stats.braking = braking_distance(100.0 / 3.6, drag_factor, mass)
	stats.grip = cornering(wheel_grip, downforce(design), mass) * 100.0
	stats.armour = protection(armour_of(design)) * 100.0
	return stats


## Seconds from a standstill to the given speed, or 99 if the car can't reach it.
static func time_to(speed: float, force: float, drag_factor: float, mass: float) -> float:
	var v := 0.0
	var time := 0.0
	while v < speed and time < 99.0:
		v += (force - drag_factor * v * v) / mass * 0.01 - ROLLING * v * 0.01
		time += 0.01
	return time


## Metres needed to stop from the given speed.
static func braking_distance(speed: float, drag_factor: float, mass: float) -> float:
	var v := speed
	var distance := 0.0
	while v > 0.5:
		distance += v * 0.01
		v -= (4.0 * BRAKE * 60.0 + drag_factor * v * v) / mass * 0.01 + ROLLING * v * 0.01
	return distance


## How much heavier or lighter the design makes the car, in kilograms.
static func design_mass_change(design: Dictionary) -> float:
	var material_change: float = {"steel": 0.0, "carbon": -180.0, "titanium": -90.0}[design.material]
	return material_change + design.armour * 350.0 + (design.width - 0.5) * 80.0


## Extra tyre grip from the design: a wider track and a bigger spoiler hold the road better.
static func design_grip(design: Dictionary) -> float:
	return (design.width - 0.5) * 0.6 + design.spoiler * 0.8


## Air resistance, F = drag x v², as frontal area x drag coefficient compared with the
## starting shape (1.0). A long low nose slips through the air; a spoiler, an open top,
## a wide or tall body and bulky armour push more of it.
static func drag(design: Dictionary) -> float:
	var coefficient: float = START_DRAG_COEFFICIENT - (design.nose - 0.5) * 0.08 + (design.spoiler - 0.6) * 0.08
	coefficient += {"canopy": 0.0, "hardtop": -0.01, "open": 0.05}[design.top]
	var area: float = lerpf(0.92, 1.08, design.width) * lerpf(0.92, 1.08, design.roof) * (1.0 + (design.armour - 0.3) * 0.1)
	return coefficient * area / START_DRAG_COEFFICIENT


## Downward push, F = downforce x v². It comes mostly from the spoiler, a little from a low nose.
static func downforce(design: Dictionary) -> float:
	return BASE_DOWNFORCE + (design.spoiler - 0.6) * 1.6 + (design.nose - 0.5) * 0.4


## Cornering force compared with the starting car (1.0): tyre grip x (weight + downforce),
## per kilogram. Tyres lose a little grip per kilogram the more they carry.
static func cornering(wheel_grip: float, push: float, mass: float) -> float:
	var speed_squared := CORNER_SPEED * CORNER_SPEED
	var here := wheel_grip * (GRAVITY + push * speed_squared / mass)
	var start := START_GRIP * (GRAVITY + BASE_DOWNFORCE * speed_squared / START_MASS)
	return here / start * pow(START_MASS / mass, 0.2)


## How quickly the wheels turn in: a narrow car darts, a wide one is steadier.
static func turn_in(design: Dictionary) -> float:
	return lerpf(1.15, 0.85, design.width)


## Armour from thickness and material. Titanium is the toughest, carbon cracks sooner.
static func armour_of(design: Dictionary) -> float:
	match design.material:
		"titanium":
			return design.armour + 0.3
		"carbon":
			return design.armour * 0.7
	return design.armour


## How much shorter EMPs and hacks are, from 0 to 0.6.
static func protection(armour: float) -> float:
	return clampf(armour, 0.0, 1.0) * 0.6
