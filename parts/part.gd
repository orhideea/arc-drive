class_name Part
extends Resource
## One part that fits a machine's slot. The numbers are added to the car's base stats (see car_stats.gd).

@export var id := ""
@export var display_name := ""
@export_enum("core", "frame", "drive", "bike_drive", "armor", "module") var slot := "core"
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

