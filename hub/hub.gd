extends Node3D
const Waypoint := preload("res://ui/waypoint.gd")
const FightBoard := preload("res://ui/fight_board.gd")
## Kettle Street and Jax's garage: where the player goes between events.
## Connects the garage's interactive objects to the screens they open, and the
## mag-rail station and Rook's door to the other places in story/places.json.

const ROOK_LINES := {
	"qualifier": [
		"ROOK: Qualifier's tonight, Spark. Top three gets us a Grand Prix seat.",
		"ROOK: Car's on the lift whenever you want to fit parts. Event board's by the door.",
		"ROOK: And don't wreck her. I can't afford a bumper.",
		"ROOK: When you're ready, the board by the door says NEXT EVENT. Hit E on it and we go racing.",
	],
	"grand_prix": [
		"ROOK: Marr said fit everything. Plating, firewall, the core. I say fit the core and pray.",
		"ROOK: Kestrel says that thing left a trail in the terminal. Might be worth chasing.",
		"ROOK: Forty million. ...I'm not saying anything. I'm just saying the number out loud.",
	],
	"lantern_market": [
		"ROOK: Kade's market? Under the old pumping station. Don't buy anything that's still warm.",
		"ROOK: ...Or anything that's still blinking.",
	],
	"marr_lockup": ["ROOK: Marr let you into the lock-up? She's never let anyone in. I used to think she slept in there. ...She does sleep in there."],
	"undertow": ["ROOK: Undertow. No rules, Spark. I'll be on the radio pretending I'm not scared."],
	"sky_lanes": ["ROOK: Bikes are for people with no fear and no brains. Dex is both. Be nice to him."],
	"garage_logs": ["ROOK: Someone's leaking our data? ...You're looking at me like that because I'm standing here, right?"],
	"nova_bay": ["ROOK: Nova? Helix's golden kid? ...Be careful, Spark. Golden kids have golden lawyers."],
	"nova_chase": ["ROOK: Go! Go! Car's warm!"],
}
const ROOK_LATER_LINES := {
	"qualifier": ["ROOK: Go on. The car won't fit its own parts. I've asked."],
	"grand_prix": ["ROOK: Pip's watching the feed from Helix Mercy tonight. No pressure."],
	"lantern_market": ["ROOK: Go on. Kade doesn't bite. She invoices."],
}
## What Kestrel says when the player comes back to the garage at each Act 2 step.
const STEP_GREETINGS := {
	"lantern_market": ["KESTREL: Kade's market is under the old pumping station. Mag-rail, Lantern Market stop."],
	"marr_lockup": ["KESTREL: Marr wants us at her lock-up. Green door, two down from the garage."],
	"undertow": [
		"KESTREL: Marr's Crucible is in the back room, by the Mark One. Try it on the Frost frame before the race.",
		"KESTREL: Undertow Run starts at midnight. Back to the Lantern Market.",
	],
	"sky_lanes": ["KESTREL: Sky Lanes Classic. Mag-rail, Sky Lanes stop. Three hundred metres up. I'm only mentioning it."],
	"garage_logs": [
		"KESTREL: Someone is feeding our car's data to Helix. We need proof of who, not a guess.",
		"KESTREL: There are clues to find. The door has a memory, so start at the terminal. Then the car itself.",
	],
	"nova_bay": ["KESTREL: The scanner talks to someone. The terminal can follow its signal. Then: Nova's bay, 2 a.m."],
	"nova_chase": ["KESTREL: Nova's running for the car. Kettle Circuit, now."],
}
## Places with their own door on Kettle Street, built from story/places.json.
const DOOR_SIZE := Vector2(1.2, 2.3)
## The freight lift down to the Pit, on the far pavement.
const PIT_LIFT := Vector3(43.0, 0.15, -3.95)

## Kestrel's first words when the player arrives, so someone new knows where they are.
const FIRST_VISIT_LINES := [
	"KESTREL: Tonight is your first Helix race, the Qualifier. Finish in the top three and the Grand Prix wants you.",
	"KESTREL: Rook is by the car. Follow the yellow marker: it shows what to do next. Anything that glows when you get close can be looked at with E.",
	"KESTREL: When you want to race, use the glowing NEXT EVENT board by the door, or NEXT EVENT on the car's parts screen.",
]

## Where Jax appears when coming back from another place.
const ARRIVAL_SPOTS := {"station": Vector3(53, 0.4, -1.2), "rook_door": Vector3(-27, 0.4, -2.6)}
## In the back room, against the far wall between the suit racks and the Mark One.
const CRUCIBLE_SPOT := Vector3(1.2, 0.3, -27.0)
## Below this height Jax has slipped out of the world, and is put back on the street.
const FALL_LIMIT := -0.5
const CutsceneProps := preload("res://cutscene/cutscene_props.gd")
const PlaceProps := preload("res://places/place_props.gd")
const CutsceneScript := preload("res://cutscene/cutscene.gd")
const StoryDataScript := preload("res://story/story_data.gd")
const NoodleCounter := preload("res://props/noodle_counter.gd")
const Glitches := preload("res://hub/glitches.gd")
const Seams := preload("res://hub/seams.gd")
const GlobeStreet := preload("res://hub/globe_street.gd")
const Contagion := preload("res://hub/contagion.gd")
const Act1Street := preload("res://hub/act1_street.gd")
## The steps of Act 2, while Overclock's first wave is playing with the street.
const GLITCH_STEPS := ["lantern_market", "marr_lockup", "undertow", "sky_lanes", "garage_logs", "nova_bay", "nova_chase"]
## The front of Auntie Shu's counter, the stools along it and who is eating there.
## Jax's stool is the middle one.
const NOODLE_COUNTER := Vector3(-16, 0.15, 16.9)
const NOODLE_STOOLS := [-1.6, -0.8, 0.0, 0.8, 1.6]
const NOODLE_DINERS := {"guild_worker": -1.6, "miner": 0.8, "ad_mother": 1.6}
const TROPHY_SPOT := Vector3(6.75, 1.0, -10.4)
## In front of the vice, on the corner of the workbench.
const VICE_SPOT := Vector3(6.4, 1.0, -12.5)

var goal_target: Node3D
var waypoint: Waypoint
## The doors built from places.json, by place id.
var doors := {}

@onready var player: Player = $Player
@onready var garage_screen: Control = $HubHud/GarageScreen
@onready var briefing: Control = $HubHud/Briefing
@onready var terminal: Control = $HubHud/Terminal
@onready var codex_screen: Control = $HubHud/CodexScreen


func _ready() -> void:
	Messages.clear()
	if Game.resume_place != "":
		Game.resume_place = ""
		Game.save_game()
	$Garage/ProjectCar.apply_design(Game.car_design)
	for screen in [garage_screen, briefing, terminal, codex_screen]:
		screen.closed.connect(_on_screen_closed)
	$Garage/CarOnLift.interacted.connect(open_screen.bind(garage_screen))
	$Garage/Board.interacted.connect(open_screen.bind(briefing))
	$Garage/RookTalk.interacted.connect(_on_rook_talk)
	$BackCourt/CreditChipPickup.interacted.connect(_on_credit_chip)
	$BackCourt/CreditChip.visible = not Game.has_flag("found_credit_chip")
	$MagRailStation/Gate.interacted.connect(open_station)
	var rook_door := add_door($RookDoor, Color(0.25, 0.2, 0.17))
	$RookDoor/Entrance.interacted.connect(enter.bind("rook_flat", rook_door))
	$Garage/SideDoorLook.interacted.connect(toggle_side_door)
	add_doors()
	if Game.side_fights_open():
		add_pit_lift()
	add_noodle_counter()
	add_keepsakes(self)
	# The Mark One stays under its tarp until Jax shows it to Rook.
	var suit := CutsceneProps.loader_suit("off" if Game.has_flag("seen_mark_one") else "half", false)
	suit.position = Vector3(4.6, 0.3, -27.2)
	add_child(suit)
	if Game.has_flag("champion"):
		add_trophy()
	if Game.has_flag("has_crucible"):
		add_crucible()

	var step: Dictionary = Game.current_step()
	if step.get("id") == "grand_prix" and not Game.has_flag("terminal_hacked"):
		$Garage/Terminal.prompt = "Use terminal (trace Overclock)"
		$Garage/Terminal.interacted.connect(open_screen.bind(terminal))
	elif step.get("id") == "garage_logs" and not Game.has_flag("clue_door_log"):
		$Garage/Terminal.prompt = "Check the door log"
		$Garage/Terminal.interacted.connect(read_door_log)
	elif step.get("id") == "nova_bay" and not Game.has_flag("clue_uplink"):
		terminal.puzzle_id = "uplink"
		$Garage/Terminal.prompt = "Use terminal (trace the scanner)"
		$Garage/Terminal.interacted.connect(open_screen.bind(terminal))
	elif step.has("routes") and not Game.has_flag("kernel_step_4"):
		# Act 5: the Rewrite escape route is a terminal puzzle.
		terminal.puzzle_id = "kernel"
		$Garage/Terminal.prompt = "Use terminal (rewrite the Globe's rules)"
		$Garage/Terminal.interacted.connect(open_screen.bind(terminal))
	if step.get("id") == "new_core":
		set_up_new_core()
	if step.has("use"):
		set_up_job(step)
	set_up_act_3(step)
	if GLITCH_STEPS.has(step.get("id", "")):
		add_child(Glitches.new())
	if Contagion.STEPS.has(step.get("id", "")):
		add_child(Contagion.new())
	if Act1Street.STEPS.has(step.get("id", "")):
		add_child(Act1Street.new())
	if GlobeStreet.STEPS.has(step.get("id", "")):
		var globe := GlobeStreet.new()
		globe.player = player
		add_child(globe)
	if Seams.STEPS.has(step.get("id", "")):
		var seams := Seams.new()
		seams.player = player
		seams.seams = Seams.STREET_SEAMS
		add_child(seams)

	waypoint = Waypoint.add_to(self, player)
	update_goal()
	if Game.arrive_at != "":
		# Back from another place: no greeting, just put Jax where they came in.
		player.position = arrival_spot(Game.arrive_at)
		player.rotation.y = PI
		$ChaseCamera.look_yaw = PI
		Game.arrive_at = ""
	else:
		greet(step)


func _process(_delta: float) -> void:
	if player.global_position.y < FALL_LIMIT:
		put_back_on_street()
	waypoint.target = goal_target.global_position if goal_target else Vector3.INF


## Puts Jax back on the road in front of where they fell, if they ever slip out of the world.
func put_back_on_street() -> void:
	player.global_position = Vector3(clampf(player.global_position.x, -55.0, 55.0), 0.5, 3.0)
	player.velocity = Vector3.ZERO


## Points the marker and the HUD at the first goal not done yet.
func update_goal() -> void:
	var step: Dictionary = Game.current_step()
	var goal := Game.current_goal()
	if goal.is_empty():
		goal_target = null
		$HubHud/Info.show_objective(step.get("title", ""), step.get("objective", "Look around Kettle Street."), step.get("why", ""))
		return
	var target: String = goal[1]
	goal_target = doors[target.trim_prefix("door:")] if target.begins_with("door:") else get_node(target)
	var text: String = goal[2]
	if step.has("clues"):
		text += "\nClues found: %d / %d" % [Game.clues_found(), step.clues.size()]
	if step.has("routes"):
		var routes_done: int = step.routes.filter(Game.has_flag).size()
		text += "\nEscape routes done: %d / %d" % [routes_done, step.routes.size()]
	$HubHud/Info.show_objective(step.get("title", ""), text, goal[3])
	Game.objective = goal[2]
	Game.why = goal[3]


func greet(step: Dictionary) -> void:
	var card := ControlsCard.show_once(self, "controls_on_foot", "ON FOOT", ["on_foot", "general"])
	if card:
		await card.closed
	Messages.show_tip("hub_move", "[W] [A] [S] [D] or arrow keys to walk, hold the right mouse button and drag (or Z and X) to look. [E] to use things. [V] changes the camera. [Tab] opens the codex.")
	await play_carry_on(step)
	# Coming back to a task already started doesn't begin its briefing again.
	var greeted := "greeted_" + str(step.get("id", ""))
	if Game.has_flag(greeted):
		return
	Game.set_flag(greeted)
	match step.get("id"):
		"qualifier":
			if not Game.has_flag("first_visit"):
				Game.set_flag("first_visit")
				Messages.play_conversation(FIRST_VISIT_LINES)
		"grand_prix":
			Messages.say("KESTREL: I found where it got into my terminal. If you want, we can trace it back.")
			Messages.say("KESTREL: The stable core is on the parts list now. Marr said to fit everything.")
		var step_id:
			for line: String in STEP_GREETINGS.get(step_id, step.get("greeting", [])):
				Messages.say(line)


## The rest of a cutscene, as talk the player clicks through while free to walk.
func play_carry_on(step: Dictionary) -> void:
	var id: String = step.get("carry_on", "")
	if id == "" or Game.has_flag("heard_" + id):
		return
	Game.set_flag("heard_" + id)
	for panel: Dictionary in cutscene_panels(id):
		for tag: Dictionary in panel.tags:
			if CharacterCard.has_card(tag.name):
				var card := CharacterCard.show_once(self, tag.name)
				if card:
					await card.closed
	Messages.play_conversation(cutscene_lines(id))
	await Messages.conversation_finished


func cutscene_panels(id: String) -> Array:
	return StoryDataScript.load_file("cutscenes.json").get(id, {}).get("panels", [])


## A cutscene's words as conversation lines, without its title cards.
func cutscene_lines(id: String) -> Array:
	var lines := []
	for panel: Dictionary in cutscene_panels(id):
		for line: Dictionary in panel.lines:
			if line.speaker in ["TITLE", "SUBTITLE"] or not CutsceneScript.should_show_line(line):
				continue
			lines.append(line.text if line.speaker == "CAPTION" else "%s: %s" % [line.speaker, line.text])
	return lines


## Before the first job the new core is still dull, and the burnt ones sit on the shelf.
func set_up_new_core() -> void:
	var dull := StandardMaterial3D.new()
	dull.albedo_color = Color(0.35, 0.37, 0.4)
	dull.metallic = 0.8
	$Garage/StableCore.material_override = dull
	$Garage/CoreLight.hide()
	var shelf: Interactable = $Garage/CoreInspect
	shelf.prompt = "Examine the burnt cores"
	shelf.first_look = PackedStringArray(["JAX: Forty burnt cores. This one makes forty-one, or it makes history."])
	shelf.later_look = PackedStringArray()
	shelf.codex_entry = ""


## A job done by hand, such as putting the core in the vice. See "use" in Game.STORY.
func set_up_job(step: Dictionary) -> void:
	var path: String = step.goals[0][1]
	if path == "Garage/Vice":
		add_vice_spot()
	var spot: Interactable = get_node(path)
	spot.prompt = step.use
	spot.interacted.connect(do_job.bind(step))


func add_vice_spot() -> void:
	# The workbench's own examine spot would be in the way.
	$Garage/WorkbenchInspect.queue_free()
	var spot := Interactable.new()
	spot.name = "Vice"
	spot.collision_layer = 8
	spot.collision_mask = 0
	spot.monitoring = false
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = 0.9
	spot.add_child(shape)
	spot.position = VICE_SPOT - $Garage.position
	$Garage.add_child(spot)


func do_job(step: Dictionary) -> void:
	player.can_move = false
	Messages.play_conversation(cutscene_lines(step.get("plays", "")))
	await Messages.conversation_finished
	Game.set_flag(step.done_flag)
	Game.check_step_done()


## A door on the street for each place that has one in places.json, such as Marr's lock-up.
## Auntie Shu's has a stool at the counter instead, the one with the marker over it.
func add_doors() -> void:
	var places := Place.load_places()
	for id: String in places:
		var info: Dictionary = places[id].get("door", {})
		if info.is_empty():
			continue
		var door := Node3D.new()
		door.position = Place.to_vector(info.at)
		add_child(door)
		var swinging: Door = null
		if info.get("ladder", false):
			# Nothing to build: the street already has its sealed ladders.
			pass
		elif not info.get("seat", false):
			swinging = add_door(door, Color.html(info.color))
		var sign_label := Label3D.new()
		sign_label.add_to_group("framed")
		sign_label.text = info.sign
		sign_label.pixel_size = 0.006
		sign_label.font_size = 64
		sign_label.outline_size = 0
		sign_label.modulate = Color.html(info.get("sign_color", "#ffffff"))
		sign_label.position = Vector3(0, 2.65, 0.05)
		door.add_child(sign_label)
		var entrance := Interactable.new()
		entrance.prompt = info.prompt
		entrance.collision_layer = 8
		entrance.collision_mask = 0
		entrance.monitoring = false
		var shape := CollisionShape3D.new()
		shape.shape = SphereShape3D.new()
		shape.shape.radius = 0.8 if info.get("seat", false) else 1.4
		entrance.add_child(shape)
		# In front of a door, or on the street side of a stool.
		entrance.position = Vector3(0, 1, -0.5 if info.get("seat", false) else 0.8)
		entrance.interacted.connect(enter.bind(id, swinging))
		door.add_child(entrance)
		doors[id] = door


## The lift to the illegal fights: its fight board takes the entry fee.
func add_pit_lift() -> void:
	var lift := Node3D.new()
	lift.name = "PitLift"
	lift.position = PIT_LIFT
	add_child(lift)
	add_door(lift, Color(0.35, 0.22, 0.08))
	var sign_label := Label3D.new()
	sign_label.add_to_group("framed")
	sign_label.text = "THE PIT  ·  LIFT"
	sign_label.pixel_size = 0.006
	sign_label.font_size = 64
	sign_label.outline_size = 0
	sign_label.modulate = Color(1, 0.7, 0.25)
	sign_label.position = Vector3(0, 2.65, 0.05)
	lift.add_child(sign_label)
	var entrance := Interactable.new()
	entrance.prompt = "Look at the fight board"
	entrance.collision_layer = 8
	entrance.collision_mask = 0
	entrance.monitoring = false
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = 1.4
	entrance.add_child(shape)
	entrance.position = Vector3(0, 1, 0.8)
	entrance.interacted.connect(open_fight_board)
	lift.add_child(entrance)


func open_fight_board() -> void:
	player.can_move = false
	Messages.show_prompt("")
	await FightBoard.open_over(self).closed
	player.can_move = true


## Makes the things in the garage look like what they are: the photo, the calendar, the window
## with the camera across the road and the three snowglobes. The fights in the garage use this too.
static func add_keepsakes(street: Node3D) -> void:
	for placeholder in ["Photo", "Calendar", "WindowPane", "Tarp", "SuitStencil"]:
		street.get_node("Garage/" + placeholder).hide()
	street.add_child(PlaceProps.make({"model": "photo", "at": [7.74, 1.75, -10.8], "yaw": -90}))
	street.add_child(PlaceProps.make({"model": "calendar", "at": [-2.0, 1.8, -17.76]}))
	street.add_child(PlaceProps.make({"model": "tunnel_window", "at": [7.74, 2.2, -6.5], "yaw": -90}))
	var camera := PlaceProps.make({"model": "ceiling_camera", "at": [7.66, 2.15, -6.3], "yaw": -90})
	camera.scale = Vector3.ONE * 0.6
	street.add_child(camera)
	for name_of_globe in ["Snowglobe1", "Snowglobe2", "Snowglobe3"]:
		var globe: MeshInstance3D = street.get_node(name_of_globe)
		globe.mesh = null
		var look := CutsceneProps.snowglobe(0.14, false)
		look.position.y = -0.18
		globe.add_child(look)


## Stools along Auntie Shu's counter, with people eating on some of them.
func add_noodle_counter() -> void:
	var counter := NoodleCounter.new()
	counter.position = NOODLE_COUNTER
	# The customers stand on the street side.
	counter.rotation.y = PI
	add_child(counter)
	counter.add_stools(NOODLE_STOOLS)
	for scene: String in NOODLE_DINERS:
		counter.add_diner(scene, NOODLE_DINERS[scene], {"solid": true})


## The Kettle 500 trophy, on the corner of the workbench.
func add_trophy() -> void:
	var gold := Color(1, 0.75, 0.2)
	for part: Array in [[Vector3(0.22, 0.08, 0.22), 0.04], [Vector3(0.05, 0.2, 0.05), 0.18], [Vector3(0.24, 0.22, 0.24), 0.39]]:
		var block := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = part[0]
		block.mesh = shape
		var metal := StandardMaterial3D.new()
		metal.albedo_color = gold
		metal.metallic = 1.0
		metal.roughness = 0.25
		block.material_override = metal
		block.position = TROPHY_SPOT + Vector3(0, part[1], 0)
		add_child(block)


## A door in a frame, opening out onto the street.
func add_door(parent: Node3D, color: Color) -> Door:
	var door := Door.new()
	door.size = DOOR_SIZE
	door.color = color
	parent.add_child(door)
	return door


## Swings the door open, if there is one and the place is open, then goes in.
func enter(id: String, door: Door) -> void:
	if door and Place.is_open(Place.load_places()[id], Game):
		player.can_move = false
		door.open()
		await door.tween.finished
	go_to_place(id)


## The garage's steel side door opens and shuts. The first time, Jax thinks about it.
func toggle_side_door() -> void:
	var look: Interactable = $Garage/SideDoorLook
	if look.times_used == 1:
		Messages.play_conversation(Array(look.first_look))
	var door: Door = $Garage/SideDoor/Door
	door.toggle()
	look.prompt = "Close the side door" if door.is_open else "Open the side door"


## Marr's Crucible, by the workbench once Jax brings it home in Act 2.
func add_crucible() -> void:
	var crucible := CutsceneProps.crucible(Color(1, 0.75, 0.3))
	crucible.name = "Crucible"
	crucible.position = CRUCIBLE_SPOT
	$Garage.add_child(crucible)
	var spot := Interactable.new()
	spot.prompt = "Use the Crucible"
	spot.collision_layer = 8
	spot.collision_mask = 0
	spot.monitoring = false
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = 1.3
	spot.add_child(shape)
	spot.position = Vector3(0, 1, 0)
	spot.interacted.connect(open_crucible)
	crucible.add_child(spot)


func open_crucible() -> void:
	player.can_move = false
	$HubHud/Info.hide()
	Messages.show_prompt("")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var card := CrucibleCard.open_over(self)
	card.closed.connect(_on_screen_closed)


## Where to stand Jax when they come back from a place: a named spot, or in front of a door.
func arrival_spot(spot: String) -> Vector3:
	if spot == "door:noodle_stall":
		return doors.noodle_stall.position + Vector3(0, 0.25, -1.2)
	if spot == "pit_lift":
		return PIT_LIFT + Vector3(0, 0.25, 1.6)
	if spot.begins_with("door:"):
		return doors[spot.trim_prefix("door:")].position + Vector3(0, 0.25, 1.6)
	if spot == "manhole":
		return $ManholeInspect.position + Vector3(0, 0, 1.5)
	return ARRIVAL_SPOTS[spot]


## The first clue of Act 2's investigation: who has come through the garage door.
func read_door_log() -> void:
	if Game.has_flag("clue_door_log"):
		Messages.say("KESTREL: Rook's code, three times this month at odd hours. I still don't like how neatly it points.")
		return
	Game.set_flag("clue_door_log")
	Messages.show_tip("case_board", "Clue logged. Press [C] to open the case board and review clues.")
	player.can_move = false
	Messages.play_conversation([
		"KESTREL//TERM  ·  DOOR LOG, THIS MONTH",
		"03  02:14  ROOK  ·  09  03:40  ROOK  ·  16  01:55  ROOK",
		"And, from the night of the ambush: 2:51 A.M.  SHUTTER OPENED.  VALID CODE.",
		"KESTREL: This points at Rook. I don't like how neatly it points.",
		"KESTREL: Clue logged. One of three. The next one is on the car: our pit garage at Kettle Circuit.",
	])
	await Messages.conversation_finished
	player.can_move = true
	update_goal()


## The mag-rail: a list of stops, with the ones not open yet greyed out.
func open_station() -> void:
	player.can_move = false
	Messages.show_prompt("")
	var card := ChoiceCard.new()
	card.add_text("KETTLE STREET STATION", 34, Color(0.2, 0.9, 1))
	card.add_text("Where to?", 20)
	var places := Place.load_places()
	for id: String in places:
		var place: Dictionary = places[id]
		if place.reach != "train":
			continue
		var open := Place.is_open(place, Game)
		if open or Place.is_waiting_for_flag(place, Game):
			card.add_choice(id, place.stop, open, "" if open else place.closed_note)
	card.add_choice("", "Stay on Kettle Street")
	add_child(card)
	var id: String = await card.chosen
	player.can_move = true
	if id != "":
		go_to_place(id)


func go_to_place(id: String) -> void:
	var place: Dictionary = Place.load_places()[id]
	if not Place.is_open(place, Game):
		Messages.say(place.closed_note)
		return
	Game.go_to_place(id, place.name, place.subtitle)


func open_screen(screen: Control) -> void:
	if screen == garage_screen:
		Game.set_flag("opened_garage_" + Game.current_step().get("id", ""))
	# The terminal's reward can't be missed: Kestrel hands it over before the Grand Prix.
	if screen == briefing and Game.current_step().get("id") == "grand_prix" and not Game.has_flag("terminal_hacked"):
		Game.set_flag("terminal_hacked")
		Game.give_part("volt_firewall")
		Messages.say("KESTREL: I finished the trace while you slept. You're welcome. Firewall's in the parts rack.")
	player.can_move = false
	$HubHud/Info.hide()
	Messages.show_prompt("")
	screen.open()


func _on_screen_closed() -> void:
	if Game.check_step_done():
		return
	player.can_move = true
	$HubHud/Info.show()
	update_goal()
	$Garage/ProjectCar.apply_design(Game.car_design)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("codex") and player.can_move and not Messages.is_busy():
		get_viewport().set_input_as_handled()
		open_screen(codex_screen)
	elif event.is_action_pressed("case_board") and player.can_move and CaseBoard.can_open():
		get_viewport().set_input_as_handled()
		CaseBoard.open_over(self)


## A small reward for exploring the back court.
func _on_credit_chip() -> void:
	var chip: Interactable = $BackCourt/CreditChipPickup
	if Game.has_flag("found_credit_chip"):
		Messages.play_conversation(Array(chip.later_look))
		return
	Game.credits += 200
	Game.set_flag("found_credit_chip")
	$BackCourt/CreditChip.hide()
	Messages.play_conversation(Array(chip.first_look))


func _on_rook_talk() -> void:
	var step_id: String = Game.current_step().get("id", "")
	var talked_before := Game.has_flag("talked_rook_" + step_id)
	Game.set_flag("talked_rook_" + step_id)
	update_goal()
	var lines: Array = ROOK_LINES.get(step_id, Game.current_step().get("rook", ["ROOK: Spark."]))
	if talked_before:
		lines = ROOK_LATER_LINES.get(step_id, lines)
	Messages.play_conversation(lines)


## Act 3: the Guild manhole opens while the Foundry ruins are open, Rook's choice is made
## in the garage, and Rook is only in the garage for the Kettle 500 if Jax kept them.
func set_up_act_3(step: Dictionary) -> void:
	var places := Place.load_places()
	if places.has("foundry_ruins") and Place.is_open(places.foundry_ruins, Game):
		$ManholeInspect.prompt = "Climb down the Guild manhole"
		$ManholeInspect.interacted.connect(go_to_place.bind("foundry_ruins"))
	if step.has("choice") and not Game.has_flag(step.choice.flag):
		$Garage/RookTalk.prompt = step.choice.prompt
		$Garage/RookTalk.interacted.disconnect(_on_rook_talk)
		$Garage/RookTalk.interacted.connect(make_choice.bind(step.choice))
	if step.has("rook_away_unless") and not Game.has_flag(step.rook_away_unless):
		$Garage/Rook.queue_free()
		$Garage/RookTalk.queue_free()


## A decision on a card in the garage, such as what to do about Rook.
func make_choice(choice: Dictionary) -> void:
	player.can_move = false
	Messages.play_conversation(choice.intro)
	await Messages.conversation_finished
	var card := ChoiceCard.new()
	card.add_text(choice.title, 34, Color(0.2, 0.9, 1))
	for option: Dictionary in choice.options:
		card.add_choice(option.id, option.label, true, option.get("note", ""))
	add_child(card)
	var picked: String = await card.chosen
	if picked == "":
		player.can_move = true
		return
	var option := Place.find_option(choice, picked)
	Messages.play_conversation(option.lines)
	await Messages.conversation_finished
	Game.set_flag(option.sets)
	Game.set_flag(choice.flag)
	if Game.check_step_done():
		return
	player.can_move = true
