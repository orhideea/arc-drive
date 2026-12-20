class_name Part
extends Resource
## One part that fits a machine's slot. The numbers are added to the car's base stats.

@export var id := ""
@export var display_name := ""
@export_enum("core", "frame", "drive", "armor", "module") var slot := "core"
@export_multiline var description := ""
## A short joke or story line shown under the stats.
@export var flavour := ""
@export var price := 0
@export var engine_power := 0.0
@export var boost_power := 0.0
@export var boost_refill := 0.0
@export var grip := 0.0
@export var mass := 0.0
## How well the part resists Overclock, from 0 (not at all) to 1 (immune).
@export var shielding := 0.0


## The car's stats before any parts, matching the defaults in car.gd.
const BASE_STATS := {
	"engine_power": 2500.0,
	"boost_power": 2500.0,
	"boost_refill": 0.1,
	"grip": 4.0,
	"mass": 1000.0,
	"shielding": 0.0,
}


## Adds up the stats of a set of parts on top of the base car.
static func total_stats(parts: Array) -> Dictionary:
	var stats := BASE_STATS.duplicate()
	for part: Part in parts:
		for stat in stats:
			stats[stat] += part.get(stat)
	stats.shielding = clampf(stats.shielding, 0.0, 1.0)
	return stats
