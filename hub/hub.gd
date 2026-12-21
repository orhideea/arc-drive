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
}
const ROOK_LATER_LINES := {
	"qualifier": ["ROOK: Go on. The car won't fit its own parts. I've asked."],
	"grand_prix": ["ROOK: Pip's watching the feed from Helix Mercy tonight. No pressure."],
}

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

var rook_talks := 0
var goal_target: Node3D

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
	$RookDoor/Entrance.interacted.connect(go_to_place.bind("rook_flat"))

	var step: Dictionary = Game.current_step()
	if step.get("id") == "grand_prix" and not Game.has_flag("terminal_hacked"):
		$Garage/Terminal.prompt = "Use terminal (trace Overclock)"
		$Garage/Terminal.interacted.connect(open_screen.bind(terminal))

	update_credits()
	update_goal()
	if Game.arrive_at != "":
		# Back from another place: no greeting, just put Jax where they came in.
		player.position = ARRIVAL_SPOTS[Game.arrive_at]
		player.rotation.y = PI
		$ChaseCamera.look_yaw = PI
		Game.arrive_at = ""
	else:
		greet(step)


func _process(_delta: float) -> void:
	# The marker floats over the next goal and shows how far away it is.
	var marker := $ObjectiveMarker as Node3D
	marker.visible = goal_target != null and player.can_move
	if goal_target:
		marker.global_position = goal_target.global_position + Vector3(0, 1.6 + sin(Time.get_ticks_msec() * 0.004) * 0.08, 0)
		var distance := player.global_position.distance_to(goal_target.global_position)
		$ObjectiveMarker/Distance.text = "%d m" % distance if distance > 3.0 else ""


## Points the marker and the HUD at the first goal not done yet.
func update_goal() -> void:
	var step: Dictionary = Game.current_step()
	goal_target = null
	for goal in GOALS.get(step.get("id", ""), []):
		if goal[0] == "" or not Game.has_flag(goal[0]):
			goal_target = get_node(goal[1])
			$HubHud/Info/Objective.text = "%s\n%s" % [step.get("title", ""), goal[2]]
			Game.objective = goal[2]
			return


func greet(step: Dictionary) -> void:
	var card := ControlsCard.show_once(self, "controls_on_foot", "ON FOOT", ["on_foot", "general"])
	if card:
		await card.closed
	Messages.show_tip("hub_move", "[W] [A] [S] [D] or arrow keys to walk, mouse to look. [E] to use things. [V] changes the camera. [Tab] opens the codex.")
	match step.get("id"):
		"qualifier":
			if not Game.has_flag("first_visit"):
				Game.set_flag("first_visit")
				Messages.play_conversation(FIRST_VISIT_LINES)
		"grand_prix":
			Messages.say("KESTREL: I found where it got into my terminal. If you want, we can trace it back.")
			Messages.say("KESTREL: The stable core is on the parts list now. Marr said to fit everything.")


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
	player.can_move = true
	$HubHud/Info.show()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	update_credits()
	update_goal()
	$Garage/ProjectCar.apply_design(Game.car_design)


func update_credits() -> void:
	$HubHud/Info/Credits.text = "%d CREDITS" % Game.credits


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("codex") and player.can_move and not Messages.is_busy():
		get_viewport().set_input_as_handled()
		open_screen(codex_screen)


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
	var lines: Array = ROOK_LINES.get(step_id, ["ROOK: Spark."])
	if rook_talks > 1:
		lines = ROOK_LATER_LINES.get(step_id, lines)
	Messages.play_conversation(lines)
