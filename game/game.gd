extends Node
## Keeps the player's progress between scenes: credits, parts and the story.
## Added to the project as the "Game" autoload.

const SAVE_PATH := "user://save.cfg"
const MAIN_MENU := "res://ui/main_menu.tscn"
const GARAGE := "res://garage/garage.tscn"
const CUTSCENE := "res://cutscene/cutscene.tscn"
const RACE := "res://levels/circuit/circuit.tscn"
const FIGHT := "res://levels/arena/arena.tscn"
const CREDITS := "res://ui/credits.tscn"

## The Act 1 story, played in order. Races and fights start from the garage.
const STORY := [
	{"kind": "cutscene", "id": "intro"},
	{"kind": "race", "title": "Helix Qualifier", "laps": 2, "rival_skill": 0.9, "rigged": false},
	{"kind": "cutscene", "id": "invitation"},
	{"kind": "race", "title": "Neon Harbor Grand Prix", "laps": 3, "rival_skill": 1.05, "rigged": true},
	{"kind": "cutscene", "id": "ambush"},
	{"kind": "fight", "title": "Ambush at the Garage"},
	{"kind": "cutscene", "id": "ending"},
	{"kind": "credits"},
]

## Credits paid for each finishing place, first place first.
const RACE_PRIZES := [1500, 900, 500, 200]
const FIGHT_PRIZE := 1200
const STARTING_CREDITS := 500

const STARTING_PARTS := ["helix_cell", "steel_frame", "street_drive", "light_plating", "no_module"]

var credits := STARTING_CREDITS
var story_step := 0
var owned_parts: Array = STARTING_PARTS.duplicate()
## Equipped part id for each slot name.
var equipped := {}


func _ready() -> void:
	reset_progress()
	load_game()


func reset_progress() -> void:
	credits = STARTING_CREDITS
	story_step = 0
	owned_parts = STARTING_PARTS.duplicate()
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
	file.save(SAVE_PATH)


func load_game() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) != OK:
		return
	credits = file.get_value("progress", "credits", credits)
	story_step = file.get_value("progress", "story_step", story_step)
	owned_parts = file.get_value("progress", "owned_parts", owned_parts)
	equipped = file.get_value("progress", "equipped", equipped)


func new_game() -> void:
	reset_progress()
	save_game()
	continue_story()


func current_step() -> Dictionary:
	return STORY[mini(story_step, STORY.size() - 1)]


## Goes to wherever the story is now: a cutscene, the credits, or the garage before an event.
func continue_story() -> void:
	match current_step().kind:
		"cutscene":
			get_tree().change_scene_to_file(CUTSCENE)
		"credits":
			get_tree().change_scene_to_file(CREDITS)
		_:
			get_tree().change_scene_to_file(GARAGE)


func complete_step() -> void:
	story_step += 1
	save_game()
	continue_story()


func start_event() -> void:
	match current_step().kind:
		"race":
			get_tree().change_scene_to_file(RACE)
		"fight":
			get_tree().change_scene_to_file(FIGHT)


func race_finished(place: int) -> int:
	var prize: int = RACE_PRIZES[mini(place - 1, RACE_PRIZES.size() - 1)]
	credits += prize
	return prize


func fight_won() -> int:
	credits += FIGHT_PRIZE
	return FIGHT_PRIZE


func get_part(id: String) -> Part:
	return load("res://parts/%s.tres" % id)


func equipped_parts() -> Array[Part]:
	var parts: Array[Part] = []
	for slot in equipped:
		parts.append(get_part(equipped[slot]))
	return parts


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
