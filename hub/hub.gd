extends Node3D
## Kettle Street and Jax's garage: where the player goes between events.
## Connects the garage's interactive objects to the screens they open.

const ROOK_LINES := {
	"qualifier": [
		"ROOK: Qualifier's tonight, Spark. Top three gets us a Grand Prix seat.",
		"ROOK: Car's on the lift whenever you want to fit parts. Event board's by the door.",
		"ROOK: And don't wreck her. I can't afford a bumper.",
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

var rook_talks := 0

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

	var step: Dictionary = Game.current_step()
	if step.get("id") == "grand_prix" and not Game.has_flag("terminal_hacked"):
		$Garage/Terminal.prompt = "Use terminal (trace Overclock)"
		$Garage/Terminal.interacted.connect(open_screen.bind(terminal))

	$HubHud/Info/Objective.text = "NEXT:  %s\nWork on the car, then check the event board." % step.get("title", "")
	update_credits()
	greet(step)


func greet(step: Dictionary) -> void:
	Messages.show_tip("hub_move", "[W] [A] [S] [D] to walk, mouse to look. [E] to examine things. [Tab] opens the codex.")
	match step.get("id"):
		"qualifier":
			Messages.say("KESTREL: The car is on the lift whenever you want to work on it. The event board is by the door.")
		"grand_prix":
			Messages.say("KESTREL: I found where it got into my terminal. If you want, we can trace it back.")
			Messages.say("KESTREL: The stable core is on the parts list now. Marr said to fit everything.")


func open_screen(screen: Control) -> void:
	player.can_move = false
	$HubHud/Info.hide()
	Messages.show_prompt("")
	screen.open()


func _on_screen_closed() -> void:
	player.can_move = true
	$HubHud/Info.show()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	update_credits()
	$Garage/ProjectCar.apply_design(Game.car_design)


func update_credits() -> void:
	$HubHud/Info/Credits.text = "%d CREDITS" % Game.credits


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("codex") and player.can_move and not Messages.is_busy():
		get_viewport().set_input_as_handled()
		open_screen(codex_screen)


func _on_rook_talk() -> void:
	var step_id: String = Game.current_step().get("id", "")
	rook_talks += 1
	var lines: Array = ROOK_LINES.get(step_id, ["ROOK: Spark."])
	if rook_talks > 1:
		lines = ROOK_LATER_LINES.get(step_id, lines)
	Messages.play_conversation(lines)
