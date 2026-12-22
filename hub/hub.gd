extends Node3D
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

## What to do next in the garage, in order, for each race. Each goal is done once its flag
## is set: [flag, the thing to go to, what the HUD says].
const GOALS := {
	"qualifier": [
		["talked_rook_qualifier", "Garage/RookTalk", "Talk to Rook"],
		["opened_garage_qualifier", "Garage/CarOnLift", "Look over the car on the lift"],
		["", "Garage/Board", "Check the event board to start the Helix Qualifier"],
	],
	"grand_prix": [
		["talked_rook_grand_prix", "Garage/RookTalk", "Talk to Rook"],
		["seen_pip", "MagRailStation", "Visit Pip at Helix Mercy (mag-rail, east end of the street)"],
		["seen_marr_cemetery", "MagRailStation", "Meet Marr at Kettle Cemetery (mag-rail)"],
		["terminal_hacked", "Garage/Terminal", "Trace Overclock from the terminal"],
		["opened_garage_grand_prix", "Garage/CarOnLift", "Fit the stable core and shielding on the car"],
		["", "Garage/Board", "Check the event board to start the Grand Prix"],
	],
}
## Kestrel's first words when the player arrives, so someone new knows where they are.
const FIRST_VISIT_LINES := [
	"KESTREL: Hello, Jax. This is your garage on Kettle Street, under the old overpass.",
	"KESTREL: Everything in Neon Harbor runs on Flux: liquid light. Helix sells it, and Overclock runs the roads with it.",
	"KESTREL: Our core is different. It is stable. That is why the cameras are watching.",
	"KESTREL: Tonight is your first Helix race, the Qualifier. Finish in the top three and the Grand Prix wants you.",
	"KESTREL: Rook is by the car. The yellow marker shows what to do next. Anything that glows when you get close can be looked at with E.",
	"KESTREL: When you want to race, use the glowing NEXT EVENT board by the door, or NEXT EVENT on the car's parts screen.",
]

## Where Jax appears when coming back from another place.
const ARRIVAL_SPOTS := {"station": Vector3(53, 0.4, -1.2), "rook_door": Vector3(-27, 0.4, -2.6)}
## In the back room, against the far wall between the suit racks and the Mark One.
const CRUCIBLE_SPOT := Vector3(1.2, 0.3, -27.0)
## Below this height Jax has slipped out of the world, and is put back on the street.
const FALL_LIMIT := -0.5
const CutsceneProps := preload("res://cutscene/cutscene_props.gd")

var rook_talks := 0
var goal_target: Node3D
## The doors built from places.json, by place id.
var doors := {}

@onready var player: Player = $Player
@onready var garage_screen: Control = $HubHud/GarageScreen
@onready var briefing: Control = $HubHud/Briefing
@onready var terminal: Control = $HubHud/Terminal
@onready var codex_screen: Control = $HubHud/CodexScreen


func _ready() -> void:
	Messages.clear()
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
	set_up_act_3(step)

	update_credits()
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
	# The marker floats over the next goal and shows how far away it is.
	var marker := $ObjectiveMarker as Node3D
	marker.visible = goal_target != null and player.can_move
	if goal_target:
		marker.global_position = goal_target.global_position + Vector3(0, 1.6 + sin(Time.get_ticks_msec() * 0.004) * 0.08, 0)
		var distance := player.global_position.distance_to(goal_target.global_position)
		$ObjectiveMarker/Distance.text = "%d m" % distance if distance > 3.0 else ""


## Puts Jax back on the road in front of where they fell, if they ever slip out of the world.
func put_back_on_street() -> void:
	player.global_position = Vector3(clampf(player.global_position.x, -55.0, 55.0), 0.5, 3.0)
	player.velocity = Vector3.ZERO


## Points the marker and the HUD at the first goal not done yet.
## Act 1's goals are listed here; later acts keep theirs in the story step itself.
func update_goal() -> void:
	var step: Dictionary = Game.current_step()
	goal_target = null
	for goal in step.get("goals", GOALS.get(step.get("id", ""), [])):
		if goal[0] == "" or not Game.has_flag(goal[0]):
			var target: String = goal[1]
			goal_target = doors[target.trim_prefix("door:")] if target.begins_with("door:") else get_node(target)
			var text: String = goal[2]
			if step.has("clues"):
				text += "\nClues found: %d / %d" % [Game.clues_found(), step.clues.size()]
			if step.has("routes"):
				var routes_done: int = step.routes.filter(Game.has_flag).size()
				text += "\nEscape routes done: %d / %d" % [routes_done, step.routes.size()]
			$HubHud/Info/Objective.text = "%s\n%s" % [step.get("title", ""), text]
			Game.objective = goal[2]
			return


func greet(step: Dictionary) -> void:
	var card := ControlsCard.show_once(self, "controls_on_foot", "ON FOOT", ["on_foot", "general"])
	if card:
		await card.closed
	Messages.show_tip("hub_move", "[W] [A] [S] [D] or arrow keys to walk, hold the right mouse button and drag (or Z and X) to look. [E] to use things. [V] changes the camera. [Tab] opens the codex.")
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


## A door on the street for each place that has one in places.json, such as Marr's lock-up.
## Auntie Shu's has a stool at the counter instead.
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
		if info.get("seat", false):
			door.add_child(Furniture.make("stoolBar", 0.75, Color(0.6, 0.45, 0.35)))
		else:
			swinging = add_door(door, Color.html(info.color))
		var sign_label := Label3D.new()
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
		shape.shape.radius = 1.4
		entrance.add_child(shape)
		entrance.position = Vector3(0, 1, 0.8)
		entrance.interacted.connect(enter.bind(id, swinging))
		door.add_child(entrance)
		doors[id] = door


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
	update_credits()
	update_goal()
	$Garage/ProjectCar.apply_design(Game.car_design)


func update_credits() -> void:
	$HubHud/Info/Credits.text = "%d CREDITS" % Game.credits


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
	update_credits()
	Messages.play_conversation(Array(chip.first_look))


func _on_rook_talk() -> void:
	var step_id: String = Game.current_step().get("id", "")
	rook_talks += 1
	Game.set_flag("talked_rook_" + step_id)
	update_goal()
	var lines: Array = ROOK_LINES.get(step_id, Game.current_step().get("rook", ["ROOK: Spark."]))
	if rook_talks > 1:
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
