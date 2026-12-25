class_name Place
extends Node3D
const Surfaces := preload("res://materials/surfaces.gd")
const Waypoint := preload("res://ui/waypoint.gd")
## A place the player can walk around, built from its entry in story/places.json:
## a room or an open yard with solid floor and walls, props, signs, lights, people to
## talk to, things to examine, scenes that play when the player walks somewhere, and a
## way back to Kettle Street. Every act's places use this one scene, so a new place is
## new data, not new code.

const CHARACTER_FOLDER := "res://characters/%s.tscn"
const PROPS := preload("res://cutscene/cutscene_props.gd")
const DRESSING := preload("res://places/place_dressing.gd")
const PlaceProps := preload("res://places/place_props.gd")
const Dock := preload("res://places/dock.gd")
const NoodleCounter := preload("res://props/noodle_counter.gd")
const NIGHT := preload("res://levels/night_environment.tres")
## The Crown is always seen in clear, bright daylight.
const CROWN_DAY := preload("res://levels/crown_day_environment.tres")
const SIGIL_CARD := preload("res://ui/sigil_card.gd")
const FightBoard := preload("res://ui/fight_board.gd")
const MarketCard := preload("res://ui/market_card.gd")
const SigilBuild := preload("res://garage/sigil_build.gd")
const Seams := preload("res://hub/seams.gd")
const DroneWatch := preload("res://levels/pier_nine/drone_watch.gd")
## How tall the invisible walls around an open-air place are.
const WALL_HEIGHT := 4.0

var data: Dictionary
var people := {}
## The door Jax leaves by, in rooms that are left through a door.
var exit_door: Door
var scenes_waiting: Array = []
## Things to use that stay hidden until their "after_flag" is set, as [spot, entry] pairs.
var spots_waiting: Array = []
var waypoint: Waypoint
## The floating marks over people still to be asked, by the flag that clears each.
var spots_marked := {}
## The drones watching this place, if it has a "stealth" entry.
var watch: Node3D

@onready var player: Player = $Player


## Every place, by id.
static func load_places() -> Dictionary:
	return StoryData.load_file("places.json")


## Whether a place can be visited at this point in the story: during a race, during
## the story steps it lists by id, or between two step numbers, maybe after a flag.
static func is_open(place: Dictionary, game: Node) -> bool:
	var open: Dictionary = place.get("open", {})
	# Somewhere that is done with for good once this flag is set, such as a one-off job.
	if game.has_flag(open.get("until_flag", "")):
		return false
	# Somewhere that stays open for good once this flag is set, such as the Lantern Market.
	if open.get("also_after", "") != "" and game.has_flag(open.also_after):
		return true
	if open.get("race_only", false):
		# The pit lane: open for races that don't name another venue.
		return game.current_step().kind == "race" and not game.current_step().has("venue")
	if open.has("steps"):
		return open.steps.has(game.current_step().get("id", "")) and (open.get("after_flag", "") == "" or game.has_flag(open.after_flag))
	if game.story_step < open.get("from_step", 0) or game.story_step >= open.get("before_step", 999):
		return false
	return open.get("after_flag", "") == "" or game.has_flag(open.after_flag)


## A place that would be open, but is waiting for something first, such as seeing Pip
## before Marr's meeting. The station shows these greyed out, with a note saying why.
static func is_waiting_for_flag(place: Dictionary, game: Node) -> bool:
	var open: Dictionary = place.get("open", {})
	if open.get("after_flag", "") == "" or game.has_flag(open.after_flag):
		return false
	var without_flag := place.duplicate(true)
	without_flag.open.erase("after_flag")
	return is_open(without_flag, game)


## Builds a place with nobody in it, to use as a film set in a cutscene.
static func make_set(id: String) -> Node3D:
	var place := Place.new()
	place.data = load_places()[id]
	place.build()
	# Without its script, the set doesn't try to run the place when it enters the tree.
	place.set_script(null)
	return place


func _ready() -> void:
	Messages.clear()
	data = load_places()[Game.place_id]
	build()
	for person: Dictionary in data.get("people", []):
		if is_for_now(person):
			add_person(person)
	if data.has("counter") and is_for_now(data.counter):
		add_counter(data.counter)
	for look: Dictionary in data.get("looks", []):
		if not is_for_now(look, false) or look.get("seam", false):
			continue
		var spot := add_waiting_spot(look)
		spot.first_look = PackedStringArray(look.lines)
		if look.has("flag"):
			spot.interacted.connect(_on_clue_look.bind(look))
		if look.get("mark", false) and not Game.has_flag(look.flag):
			spots_marked[look.flag] = add_mark(spot)
	for scene: Dictionary in data.get("scenes", []):
		# A scene's "after_flag" is checked as the player walks about, since it can be set mid-visit.
		if not Game.has_flag(scene.flag) and is_for_now(scene, false):
			scenes_waiting.append(scene)
	for choice: Dictionary in data.get("choices", []):
		if not Game.has_flag(choice.flag) and is_for_now(choice, false):
			add_waiting_spot(choice).interacted.connect(_on_choice.bind(choice))
	if data.has("buy") and is_for_now(data.buy, false) and not Game.has_flag(data.buy.flag):
		add_waiting_spot(data.buy).interacted.connect(_on_buy)
	if data.has("fight_board") and Game.side_fights_open():
		add_spot(data.fight_board.at, data.fight_board.prompt).interacted.connect(_on_fight_board)
	if data.has("black_market") and Game.side_fights_open():
		add_spot(data.black_market.at, data.black_market.prompt).interacted.connect(_on_black_market)
	if data.has("stealth") and not Game.has_flag(data.stealth.flag):
		watch = DroneWatch.new()
		add_child(watch)
	if data.get("dressing", []).has("sim"):
		var seams := Seams.new()
		seams.player = player
		seams.seams = data.get("looks", []).filter(func(look: Dictionary) -> bool: return look.get("seam", false))
		add_child(seams)
	if data.has("race_at"):
		add_spot(data.race_at.at, data.race_at.prompt).interacted.connect(_on_race)
	for pad: Dictionary in data.get("sigils", []):
		if not Game.has_flag(pad.flag) and is_for_now(pad, false):
			add_spot(pad.at, pad.prompt).interacted.connect(_on_sigil.bind(pad))
	add_spot(data.exit.at, data.exit.prompt).interacted.connect(leave)

	player.position = to_vector(data.spawn)
	player.rotation.y = deg_to_rad(data.get("facing", 0.0))
	$ChaseCamera.look_yaw = player.rotation.y
	Game.objective = data.get("next", "")
	$Hud/Name.text = data.name
	waypoint = Waypoint.add_to(self, player)


func _process(_delta: float) -> void:
	# An "after_flag" can be set mid-visit, such as meeting Kade before buying from them.
	for waiting: Array in spots_waiting:
		waiting[0].visible = is_for_now(waiting[1])
	var next := next_step()
	waypoint.target = next[0]
	var goal := Game.current_goal()
	Game.why = "" if goal.is_empty() else goal[3]
	var title: String = Game.current_step().get("title", data.name)
	# A side job has its own heading and reason, not those of the story step it sits in.
	if watch and not Game.has_flag(data.stealth.flag):
		title = data.name
		Game.why = data.stealth.why
	$Hud/Info.show_objective(title, next[1], Game.why)
	if scenes_waiting.is_empty() or Messages.is_busy() or not player.can_move:
		return
	for scene: Dictionary in scenes_waiting:
		if scene.has("after_flag") and not Game.has_flag(scene.after_flag):
			continue
		var spot := to_vector(scene.at)
		if Vector2(player.global_position.x - spot.x, player.global_position.z - spot.z).length() < scene.radius:
			scenes_waiting.erase(scene)
			play_scene(scene)
			return


## Where to go next in this place, and what to say about it: [position, instruction].
## With nothing left to do here, it's the way out.
func next_step() -> Array:
	if watch and not Game.has_flag(data.stealth.flag):
		return watch.next_step()
	for scene: Dictionary in scenes_waiting:
		if not scene.has("after_flag") or Game.has_flag(scene.after_flag):
			return [to_vector(scene.at), data.get("next", "Follow the marker.")]
	var clues: Array = data.get("looks", []).filter(func(look: Dictionary) -> bool: return look.has("flag") and not look.get("optional", false))
	for thing: Dictionary in clues + data.get("sigils", []) + data.get("choices", []):
		if not Game.has_flag(thing.flag) and is_for_now(thing):
			return [to_vector(thing.at), thing.prompt + " (follow the marker)"]
	if data.has("buy") and is_for_now(data.buy) and not Game.has_flag(data.buy.flag):
		return [to_vector(data.buy.at), data.buy.prompt + " (follow the marker)"]
	var step: Dictionary = Game.current_step()
	if data.has("race_at") and step.kind == "race" and step.get("venue", "pit_lane") == Game.place_id:
		return [to_vector(data.race_at.at), data.race_at.prompt + " to start the race"]
	return [to_vector(data.exit.at), "%s\nWay out: %s" % [data.get("next", ""), data.exit.prompt]]


## Shows anyone new on a character card, then plays the scene's lines.
func play_scene(scene: Dictionary) -> void:
	player.can_move = false
	for card_name: String in scene.get("cards", []):
		var card := CharacterCard.show_once(self, card_name)
		if card:
			await card.closed
	Messages.play_conversation(scene.lines)
	await Messages.conversation_finished
	# Only now is it done, so quitting halfway through plays it again.
	Game.set_flag(scene.flag)
	for id: String in scene.get("hide_after", []):
		people[id].hide()
		people[id].process_mode = Node.PROCESS_MODE_DISABLED
	if Game.check_step_done():
		return
	player.can_move = true
	Messages.say("KESTREL: " + Game.objective)


## Whether a look, scene or choice belongs to this point in the story. Each can list the
## story steps it happens in ("steps") and a flag it waits for ("after_flag").
func is_for_now(thing: Dictionary, check_flag := true) -> bool:
	if thing.has("steps") and not thing.steps.has(Game.current_step().get("id", "")):
		return false
	return not check_flag or thing.get("after_flag", "") == "" or Game.has_flag(thing.after_flag)


## A look that is also a clue: it sets a flag the first time, which may end the step.
func _on_clue_look(look: Dictionary) -> void:
	player.can_move = false
	if look.has("sit"):
		player.sit_down(to_vector(look.sit))
	Messages.play_conversation(look.lines)
	await Messages.conversation_finished
	if look.has("sit"):
		player.stand_up()
	Game.set_flag(look.flag)
	if spots_marked.has(look.flag):
		spots_marked[look.flag].hide()
	# Some looks count towards something bigger, such as asking both stallholders.
	var completes: Dictionary = look.get("completes", {})
	if not completes.is_empty() and completes.needs.all(func(flag: String) -> bool: return Game.has_flag(flag)):
		Game.set_flag(completes.flag)
	if Game.check_step_done():
		return
	player.can_move = true


## A floating "?" over someone worth asking.
func add_mark(spot: Interactable) -> Label3D:
	var mark := PROPS.floating_text("?", Color(1, 0.8, 0.2), 0.012)
	mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mark.outline_size = 12
	mark.position.y = 0.9
	spot.add_child(mark)
	return mark


## Buying something back across a counter, such as the Frost frame from Kade.
## Someone short of credits pays what they have, and the seller says so.
func _on_buy() -> void:
	var buy: Dictionary = data.buy
	if Game.has_flag(buy.flag):
		return
	player.can_move = false
	var paid := mini(Game.credits, int(buy.price))
	Game.credits -= paid
	Messages.play_conversation(buy.lines if paid == buy.price else buy.short_lines)
	await Messages.conversation_finished
	Game.set_flag(buy.flag)
	if Game.check_step_done():
		return
	player.can_move = true


## A decision with a card, such as how to deal with Nova. Options can need clues:
## with all of them the option always works, with fewer it may fail and fall back.
func _on_choice(choice: Dictionary) -> void:
	player.can_move = false
	Messages.play_conversation(choice.intro)
	await Messages.conversation_finished
	if choice.get("editor", false):
		_on_build(choice)
		return
	var card := ChoiceCard.new()
	card.add_text(choice.title, 34, Color(0.2, 0.9, 1))
	var clues := Game.clues_found()
	var needed: int = Game.current_step().get("clues", []).size()
	for option: Dictionary in choice.options:
		var note: String = option.get("note", "")
		if option.get("needs_clues", false):
			note = "needs clues: you have %d / %d, %d%% chance" % [clues, needed, roundi(clue_chance(clues, needed) * 100)]
		card.add_choice(option.id, option.label, true, note)
	add_child(card)
	var picked: String = await card.chosen
	if picked == "":
		player.can_move = true
		return
	var option := find_option(choice, picked)
	if option.get("needs_clues", false) and randf() >= clue_chance(clues, needed):
		Messages.play_conversation(option.fail_lines)
		await Messages.conversation_finished
		option = find_option(choice, option.fail_to)
	Messages.play_conversation(option.lines)
	await Messages.conversation_finished
	# A wrong answer that can be tried again, such as a memory the Globe can fake.
	if option.get("retry", false):
		player.can_move = true
		return
	Game.set_flag(option.sets)
	Game.set_flag(choice.flag)
	# Something that only sometimes follows from a choice: [flag, how likely].
	if option.has("sometimes") and randf() < option.sometimes[1]:
		Game.set_flag(option.sometimes[0])
	for flag: String in option.get("also_sets", []):
		Game.set_flag(flag)
	if option.has("gives"):
		Game.give_part(option.gives)
	if Game.check_step_done():
		return
	player.can_move = true


## The Build route: the car is put together in the sigil editor, then driven.
func _on_build(choice: Dictionary) -> void:
	var card := SigilBuild.open_over(self)
	await card.closed
	if not card.complete:
		player.can_move = true
		return
	Messages.play_conversation(choice.lines)
	await Messages.conversation_finished
	Game.start_build_drive()


## A Guild sigil pad, such as the three on the sealed forge's door: the player traces its
## shape on the sigil card. A pad with "after_flag" waits until the one before it is done.
func _on_sigil(pad: Dictionary) -> void:
	if Game.has_flag(pad.flag):
		Messages.say(pad.get("done_note", "The sigil glows, already traced."))
		return
	if not is_for_now(pad):
		Messages.say(pad.get("not_yet", "Not this one yet."))
		return
	player.can_move = false
	Messages.play_conversation(pad.get("intro", []))
	await Messages.conversation_finished
	var card: Node = SIGIL_CARD.open_over(self, pad.shape, "AUREL")
	var traced: bool = await card.finished
	if traced:
		Messages.play_conversation(pad.lines)
		await Messages.conversation_finished
		Game.set_flag(pad.flag)
		if Game.check_step_done():
			return
	player.can_move = true


## All the clues: certain. One short: a coin toss. Fewer: it won't work.
static func clue_chance(clues: int, needed: int) -> float:
	if clues >= needed:
		return 1.0
	return 0.5 if clues == needed - 1 else 0.0


static func find_option(choice: Dictionary, id: String) -> Dictionary:
	for option: Dictionary in choice.options:
		if option.id == id:
			return option
	return {}


## The room, its props, signs and lights, and the set dressing that fits it.
func build() -> void:
	var size := to_vector(data.size)
	build_room()
	for prop: Dictionary in data.get("props", []):
		# Some things are taken away once a flag is set, like Pip's drawings, and some
		# only appear after one, like Rook's packed bag.
		if is_for_now(prop) and not Game.has_flag(prop.get("until_flag", "")):
			add_prop(prop)
	for sign_info: Dictionary in data.get("signs", []):
		add_sign(sign_info)
	for light: Dictionary in data.get("lights", []):
		add_light(light)
	DRESSING.new(self, data).dress()
	if data.get("exit", {}).get("prompt", "").begins_with("Mag-rail"):
		add_station_door()
	if data.get("rain", false):
		var rain := Node3D.new()
		PROPS.add_rain(rain, Vector3(size.x, 12, size.z))
		add_child(rain)


## The floor, and walls with a ceiling indoors. Open-air places get invisible walls instead.
func build_room() -> void:
	var size := to_vector(data.size)
	var outdoor: bool = data.get("outdoor", false)
	var in_crown: bool = data.get("dressing", []).has("crown")
	var environment := WorldEnvironment.new()
	if outdoor and in_crown:
		# Lit by the sky itself, so the place's own ambient colour isn't used.
		environment.environment = CROWN_DAY.duplicate()
	else:
		if outdoor:
			environment.environment = NIGHT.duplicate()
		else:
			environment.environment = Environment.new()
			environment.environment.background_mode = Environment.BG_COLOR
			environment.environment.background_color = Color.BLACK
			environment.environment.glow_enabled = true
			# Filmic tone mapping keeps bright white rooms from washing out to a blank screen.
			environment.environment.tonemap_mode = Environment.TONE_MAPPER_ACES
			environment.environment.tonemap_white = 6.0
			environment.environment.glow_hdr_threshold = 1.5
		environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		environment.environment.ambient_light_color = Color.html(data.ambient[0])
		environment.environment.ambient_light_energy = data.ambient[1]
	add_child(environment)
	if in_crown:
		add_sun(outdoor)

	var floor_color := Color.html(data.floor)
	var ground := add_box(Vector3(size.x, 0.2, size.z), Vector3(0, -0.1, 0), floor_color)
	var floor_look := Surfaces.tinted(floor_surface(floor_color, outdoor), floor_color)
	if data.has("floor_surface"):
		floor_look = Surfaces.tinted(Surfaces.WOOD, floor_color)
	if outdoor and in_crown:
		floor_look = Surfaces.tinted(Surfaces.WHITE_PANEL, Color(0.55, 0.59, 0.66))
	ground.get_node("Mesh").mesh.material = floor_look
	var height := WALL_HEIGHT if outdoor else size.y
	var wall_color := Color.html(data.get("walls", "#000000"))
	var wall_look := wall_surface(wall_color)
	var half := size / 2.0
	for side: float in [-1.0, 1.0]:
		var long_wall := add_box(Vector3(size.x, height, 0.2), Vector3(0, height / 2.0, side * (half.z + 0.1)), wall_color)
		var short_wall := add_box(Vector3(0.2, height, size.z), Vector3(side * (half.x + 0.1), height / 2.0, 0), wall_color)
		long_wall.get_node("Mesh").visible = not outdoor
		short_wall.get_node("Mesh").visible = not outdoor
		long_wall.get_node("Mesh").mesh.material = Surfaces.tinted(wall_look, wall_color)
		short_wall.get_node("Mesh").mesh.material = Surfaces.tinted(wall_look, wall_color)
	if not outdoor:
		add_box(Vector3(size.x, 0.2, size.z), Vector3(0, size.y + 0.1, 0), wall_color.darkened(0.3))
		if not data.get("exit", {}).get("spot", "station") in ["station", "manhole"]:
			add_exit_door(half.z)


## The mag-rail's doors on the edge of the place nearest the way out, facing in.
func add_station_door() -> void:
	var exit := to_vector(data.exit.at)
	var half := to_vector(data.size) / 2.0
	var at := [exit.x, 0.0, signf(exit.z) * (half.z - 0.1)]
	var yaw := 180.0 if exit.z > 0 else 0.0
	if half.x - absf(exit.x) < half.z - absf(exit.z):
		at = [signf(exit.x) * (half.x - 0.1), 0.0, exit.z]
		yaw = -90.0 if exit.x > 0 else 90.0
	add_child(PlaceProps.make({"model": "station_door", "at": at, "yaw": yaw}))


## The Crown's sun. Indoors it casts no shadows, so it reaches in as if through the windows.
func add_sun(outdoor: bool) -> void:
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1, 0.96, 0.88)
	sun.light_energy = 1.2 if outdoor else 0.5
	sun.shadow_enabled = outdoor
	sun.rotation_degrees = Vector3(-55, 35, 0)
	add_child(sun)


## Wet concrete outside, tiles on a pale floor such as the hospital's, boards on a warm
## brown one and concrete everywhere else.
static func floor_surface(color: Color, outdoor: bool) -> StandardMaterial3D:
	if outdoor:
		return Surfaces.WET_CONCRETE
	if color.get_luminance() > 0.5:
		return Surfaces.TILES
	return Surfaces.WOOD if color.r > color.b + 0.04 else Surfaces.CONCRETE


## Plaster on pale walls, brick on warm ones and concrete on the rest.
static func wall_surface(color: Color) -> StandardMaterial3D:
	if color.get_luminance() > 0.5:
		return Surfaces.PLASTER
	return Surfaces.BRICK if color.r > color.b + 0.1 else Surfaces.CONCRETE


## A door in the far wall behind the exit, facing into the room. It swings open as Jax leaves.
func add_exit_door(wall_z: float) -> void:
	exit_door = Door.new()
	exit_door.color = Color(0.3, 0.24, 0.2)
	# "door_z" brings the door forward where something is built in front of the wall.
	exit_door.position = Vector3(data.exit.at[0], 0, data.exit.get("door_z", wall_z - 0.05))
	exit_door.rotation.y = PI
	add_child(exit_door)


func add_prop(prop: Dictionary) -> void:
	var color := Color.html(prop.get("color", "#808080"))
	if prop.has("car"):
		var car: Node3D = PROPS.car(prop)
		add_child(car)
		car.position = to_vector(prop.at)
		car.rotation.y = deg_to_rad(prop.get("yaw", 0.0))
	elif prop.has("model"):
		add_child(PlaceProps.make(prop))
	elif prop.has("kind"):
		# A piece of furnishing built by the cutscene props, such as a noodle counter.
		add_child(PROPS.make(prop))
	elif prop.has("container"):
		add_child(Dock.container(prop, color))
	elif prop.has("crates"):
		add_child(Dock.crate_stack(prop))
	elif prop.has("grid"):
		# A block of the same box repeated: rows of headstones, a row of lights.
		for column in prop.count[0]:
			for row in prop.count[1]:
				var at := to_vector(prop.from) + to_vector(prop.step) * Vector3(column, 1, row)
				add_box(to_vector(prop.grid), at, color, prop.get("glow", false), prop.get("solid", true))
	else:
		add_box(to_vector(prop.box), to_vector(prop.at), color, prop.get("glow", false), prop.get("solid", true))


## A coloured box, solid unless told otherwise. Glowing boxes light up in their own colour.
func add_box(size: Vector3, at: Vector3, color: Color, glow := false, solid := true) -> Node3D:
	var holder: Node3D = StaticBody3D.new() if solid else Node3D.new()
	holder.position = at
	var mesh := MeshInstance3D.new()
	mesh.name = "Mesh"
	var box := BoxMesh.new()
	box.size = size
	if glow:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 2.0
		box.material = material
	else:
		box.material = Surfaces.worn(color, size)
	mesh.mesh = box
	holder.add_child(mesh)
	if solid:
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = size
		holder.add_child(shape)
	add_child(holder)
	return holder


## A sign, drawn sharp with a dark outline. A sign near the edge always faces into the
## place, so its words never read backwards, and it can't be seen from behind.
func add_sign(info: Dictionary) -> void:
	var label := Label3D.new()
	# Neon signs get a lit frame; engravings and plaques say "frame": false.
	if info.get("frame", true):
		label.add_to_group("framed")
	label.text = info.text
	label.position = to_vector(info.at)
	label.rotation.y = deg_to_rad(info.get("yaw", 0.0))
	var to_middle := Vector3(-label.position.x, 0, -label.position.z)
	var near_edge: bool = absf(label.position.x) > data.size[0] / 2.0 - 1.0 or absf(label.position.z) > data.size[2] / 2.0 - 1.0
	if near_edge and label.basis.z.dot(to_middle) < 0.0:
		label.rotation.y += PI
	label.double_sided = false
	# Drawn at a larger font size and scaled down, so the letters stay crisp up close.
	label.font_size = 128
	label.pixel_size = info.get("size", 0.01) * 0.5
	var color := Color.html(info.get("color", "#ffffff"))
	label.modulate = color
	label.outline_size = 16
	label.outline_modulate = color.darkened(0.85)
	add_child(label)


func add_light(info: Dictionary) -> void:
	var light := OmniLight3D.new()
	light.position = to_vector(info.at)
	light.light_color = Color.html(info.color)
	light.light_energy = info.energy
	light.omni_range = info.range
	add_child(light)


## A character from characters/, with any changes the place asks for, and [E] to talk.
func add_person(info: Dictionary) -> void:
	var person: Person = load(CHARACTER_FOLDER % info.scene).instantiate()
	for property: String in info.get("set", {}):
		var value: Variant = info.set[property]
		person.set(property, Color.html(value) if value is String and value.begins_with("#") else value)
	person.solid = true
	if info.has("pose"):
		person.idle_animation = info.pose
	person.position = to_vector(info.at)
	person.rotation.y = deg_to_rad(info.get("yaw", 0.0))
	# Children are drawn small.
	person.scale = Vector3.ONE * info.get("scale", 1.0)
	add_child(person)
	people[info.id] = person
	var lines: Array = info.talk
	if Game.story_step >= 4 and info.has("talk_after_qualifier"):
		lines = info.talk_after_qualifier
	# Lines for particular story steps, such as Marr after each Act 2 mission.
	lines = info.get("talk_at", {}).get(Game.current_step().get("id", ""), lines)
	# Someone who has changed, such as an ally woken up inside the Globe.
	if info.has("awake_flag") and Game.has_flag(info.awake_flag):
		lines = info.awake_talk
	var spot := add_spot(info.at, "Talk to " + info.get("name", info.id.capitalize()))
	spot.position.y = 1.0
	spot.first_look = PackedStringArray(lines)
	spot.later_look = PackedStringArray(info.get("talk_again", []))


## A counter's stools, with bowls on it and people eating. People listed with "eats"
## are already sitting there and only need their chopsticks.
func add_counter(info: Dictionary) -> void:
	var counter := NoodleCounter.new()
	counter.position = to_vector(info.at)
	counter.counter_height = info.height
	add_child(counter)
	counter.add_stools(info.stools)
	for scene: String in info.diners:
		counter.add_diner(scene, info.diners[scene], {"solid": true})
	for x: float in info.bowls:
		counter.add_bowl(x)
	for person: Dictionary in data.people:
		if person.get("eats", false) and is_for_now(person):
			counter.add_chopsticks(people[person.id])


## Something to use with [E].
func add_spot(at: Array, prompt: String) -> Interactable:
	var spot := Interactable.new()
	spot.prompt = prompt
	spot.collision_layer = 8
	spot.collision_mask = 0
	spot.monitoring = false
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = 1.0
	spot.add_child(shape)
	spot.position = to_vector(at)
	add_child(spot)
	return spot


## A spot for a look, choice or purchase, hidden until the flag it waits for is set.
func add_waiting_spot(thing: Dictionary) -> Interactable:
	var spot := add_spot(thing.at, thing.prompt)
	if thing.has("after_flag"):
		spot.visible = is_for_now(thing)
		spots_waiting.append([spot, thing])
	return spot


## The illegal fights, run from the freight lift.
func _on_fight_board() -> void:
	player.can_move = false
	Messages.show_prompt("")
	await FightBoard.open_over(self, Game.place_id).closed
	player.can_move = true


## The stall that sells what no garage does.
func _on_black_market() -> void:
	player.can_move = false
	Messages.show_prompt("")
	await MarketCard.open_over(self).closed
	player.can_move = true


## Starts the story's race if it's run from here. Races without a venue start in the pit lane.
func _on_race() -> void:
	var step: Dictionary = Game.current_step()
	if step.kind == "race" and step.get("venue", "pit_lane") == Game.place_id:
		if step.get("id") == "sky_lanes" and not Game.has_flag("rail_practice_done"):
			offer_practice()
		else:
			Game.start_event()
	else:
		Messages.say(data.race_at.get("not_now", "ROOK: No race tonight, Spark."))


## Dex offers the practice rail before the first Sky Lanes race.
func offer_practice() -> void:
	player.can_move = false
	var card := ChoiceCard.new()
	card.add_text("DEX", 34, Color(0.35, 1, 0.5))
	card.add_text("First time on a bike? Come on, practice rail. I'll show you before the real thing.", 20)
	card.add_choice("practice", "PRACTICE RAIL WITH DEX")
	card.add_choice("race", "I'VE GOT IT  -  RACE")
	add_child(card)
	match await card.chosen:
		"practice":
			Game.start_practice()
		"race":
			Game.set_flag("rail_practice_done")
			Game.start_event()
		_:
			player.can_move = true


## Goes back to Kettle Street, or on to the place the exit leads to, once any flag it
## needs is set.
func leave() -> void:
	if data.exit.has("needs") and not Game.has_flag(data.exit.needs):
		Messages.say(data.exit.needs_note)
		return
	if watch:
		await watch.pay_out()
	if exit_door:
		player.can_move = false
		exit_door.open()
		await exit_door.tween.finished
	if data.exit.has("place"):
		var next: Dictionary = load_places()[data.exit.place]
		Game.go_to_place(data.exit.place, next.name, next.subtitle)
		return
	Game.arrive_at = data.exit.spot
	Loading.go_to(Game.HUB)


static func to_vector(values: Array) -> Vector3:
	return Vector3(values[0], values[1], values[2])


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("case_board") and player.can_move and CaseBoard.can_open():
		get_viewport().set_input_as_handled()
		CaseBoard.open_over(self)
