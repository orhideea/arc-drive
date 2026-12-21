extends Node
## Keeps the player's progress between scenes: credits, parts, the story, settings.
## Added to the project as the "Game" autoload.

const SAVE_PATH := "user://save.cfg"
const SETTINGS_PATH := "user://settings.cfg"
const MAIN_MENU := "res://ui/main_menu.tscn"
const HUB := "res://hub/hub.tscn"
const CUTSCENE := "res://cutscene/cutscene.tscn"
const RACE := "res://levels/circuit/circuit.tscn"
const FIGHT := "res://levels/arena/arena.tscn"
const SUIT_TEST := "res://levels/training/suit_test.tscn"
const PLACE := "res://places/place.tscn"
const CREDITS := "res://ui/credits.tscn"

## The Act 1 story, played in order. Races and fights start from the garage.
const STORY := [
	{"kind": "cutscene", "id": "intro"},
	{
		"kind": "race", "id": "qualifier", "laps": 2, "rival_skill": 0.9, "rigged": false,
		"title": "HELIX QUALIFIER",
		"subtitle": "Kettle Circuit  ·  2 laps  ·  Night",
		"body": "Your first sanctioned Helix race. Four cars, two laps, no tricks. Finish in the top three and the Grand Prix wants you. Learn the line, use your boost, drift the hairpins.",
		"tip": "",
		"objective": "Finish in the top 3.",
	},
	{"kind": "cutscene", "id": "invitation"},
	{"kind": "fight", "id": "suit_test", "scene": SUIT_TEST, "title": "SUIT TEST"},
	{
		"kind": "race", "id": "grand_prix", "laps": 3, "rival_skill": 1.05, "rigged": true,
		"title": "NEON HARBOR GRAND PRIX",
		"subtitle": "Kettle Circuit, full layout  ·  3 laps  ·  Rain",
		"body": "The biggest night of the season, on the Helix feed. Overclock promised it would be there. Expect the track to lie to you. Fit plating, firewall and the stable core to keep your car yours.",
		"tip": "Red-magenta means Overclock. Cyan means you're safe.",
		"objective": "Finish the race. Survive Overclock's interference.",
	},
	{"kind": "cutscene", "id": "ambush"},
	{"kind": "fight", "id": "ambush", "title": "AMBUSH AT THE GARAGE", "objective": "Hold the garage. Protect the core."},
	{"kind": "cutscene", "id": "ending"},
	{"kind": "credits"},
]

## Credits paid for each finishing place, first place first.
const RACE_PRIZES := [1500, 900, 500, 200]
const FIGHT_PRIZE := 1200
const STARTING_CREDITS := 500
const STARTING_PARTS := ["helix_cell", "steel_frame", "street_drive", "light_plating", "no_module"]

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
}

const DEFAULT_SETTINGS := {
	"master_volume": 0.8,
	"music_volume": 0.7,
	"effects_volume": 0.8,
	"mouse_sensitivity": 3.0,
	"invert_mouse_y": false,
	"fullscreen": true,
	"subtitles": true,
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
## The place from story/places.json that the place scene builds next.
var place_id := ""
## Where on Kettle Street to put Jax when they come back from a place: "station" or "rook_door".
var arrive_at := ""
## What to do next, in Kestrel's words. Shown in the pause menu.
var objective := ""


func _ready() -> void:
	reset_progress()
	load_game()
	load_settings()


func reset_progress() -> void:
	credits = STARTING_CREDITS
	story_step = 0
	owned_parts = STARTING_PARTS.duplicate()
	last_place = 1
	codex = []
	flags = []
	car_design = DEFAULT_DESIGN.duplicate()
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
	file.set_value("progress", "owned_parts", owned_parts)
	file.set_value("progress", "equipped", equipped)
	file.set_value("progress", "last_place", last_place)
	file.set_value("progress", "codex", codex)
	file.set_value("progress", "flags", flags)
	file.set_value("progress", "car_design", car_design)
	file.save(SAVE_PATH)


func load_game() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) != OK:
		return
	credits = file.get_value("progress", "credits", credits)
	story_step = file.get_value("progress", "story_step", story_step)
	owned_parts = file.get_value("progress", "owned_parts", owned_parts)
	equipped = file.get_value("progress", "equipped", equipped)
	last_place = file.get_value("progress", "last_place", last_place)
	codex = file.get_value("progress", "codex", codex)
	flags = file.get_value("progress", "flags", flags)
	car_design.merge(file.get_value("progress", "car_design", {}), true)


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
	set_bus_volume("Master", settings.master_volume)
	set_bus_volume("Music", settings.music_volume)
	set_bus_volume("Effects", settings.effects_volume)
	if OS.has_feature("editor"):
		return
	if settings.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func set_bus_volume(bus_name: String, volume: float) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.0001)))


func new_game() -> void:
	reset_progress()
	unlock_story_codex("Start")
	save_game()
	continue_story()


func current_step() -> Dictionary:
	return STORY[mini(story_step, STORY.size() - 1)]


## Goes to wherever the story is now: a cutscene, the credits, or the garage before an event.
func continue_story() -> void:
	match current_step().kind:
		"cutscene":
			Loading.go_to(CUTSCENE)
		"credits":
			Loading.go_to(CREDITS)
		"fight":
			Loading.go_to(current_step().get("scene", FIGHT))
		_:
			Loading.go_to(HUB)


func complete_step() -> void:
	var step := current_step()
	if step.kind == "cutscene":
		unlock_story_codex(step.id)
		if step.id == "invitation":
			give_part("stable_core")
	story_step += 1
	save_game()
	continue_story()


func go_to_place(id: String, place_name: String, subtitle: String) -> void:
	place_id = id
	Loading.go_to(PLACE, place_name, subtitle)


func start_event() -> void:
	match current_step().kind:
		"race":
			Loading.go_to(RACE)
		"fight":
			Loading.go_to(current_step().get("scene", FIGHT))


func race_finished(place: int) -> int:
	last_place = place
	var prize: int = RACE_PRIZES[mini(place - 1, RACE_PRIZES.size() - 1)]
	credits += prize
	return prize


func fight_won() -> int:
	credits += FIGHT_PRIZE
	return FIGHT_PRIZE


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
	return JSON.parse_string(FileAccess.get_file_as_string("res://story/codex.json"))


func get_part(id: String) -> Part:
	return load("res://parts/%s.tres" % id)


func equipped_parts() -> Array[Part]:
	var parts: Array[Part] = []
	for slot in equipped:
		parts.append(get_part(equipped[slot]))
	return parts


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
