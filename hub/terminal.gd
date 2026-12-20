extends Control
## Kestrel's terminal and the "Backtrace" puzzle: trace Overclock's intrusion
## through the street cameras and plant a firewall. The reward is the Volt Firewall.

signal closed

enum Stage { START, TRACED, INSIDE, DONE }

const KESTREL_COLOR := "#33e5ff"
const OVERCLOCK_COLOR := "#ff4088"
const KEYS := ["SIGIL", "EMBER", "FOUNDRY", "GUILD"]
const NODES := ["garage.kettle.local", "cam-kettle-03", "cam-kettle-04", "grid.helix.traffic"]

var stage := Stage.START
var attempts_left := 3

@onready var output: RichTextLabel = %Output
@onready var input: LineEdit = %Input


func _ready() -> void:
	input.text_submitted.connect(_on_text_submitted)
	hide()


func open() -> void:
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	output.clear()
	stage = Stage.START
	attempts_left = 3
	print_line("KESTREL//TERM v0.3 - garage.kettle.local")
	print_line("")
	show_help()
	input.clear()
	input.grab_focus()


func close() -> void:
	hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	closed.emit()


# Uses _input so Esc still closes the terminal while the command line has focus.
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func print_line(text: String, color := "") -> void:
	if color == "":
		output.append_text(text + "\n")
	else:
		output.append_text("[color=%s]%s[/color]\n" % [color, text])


func kestrel(text: String) -> void:
	print_line("KESTREL: " + text, KESTREL_COLOR)


func overclock(text: String) -> void:
	print_line("OVERCLOCK: " + text, OVERCLOCK_COLOR)


func show_help() -> void:
	print_line("HELP          list commands")
	print_line("SCAN          list nearby nodes")
	print_line("TRACE <node>  follow a connection one hop")
	print_line("DECRYPT <key> unlock a locked node")
	print_line("WALL          plant a firewall on the current node")
	print_line("EXIT          close the terminal")


func _on_text_submitted(text: String) -> void:
	input.clear()
	var words := text.strip_edges().split(" ", false)
	if words.is_empty():
		return
	print_line("> " + text.strip_edges(), "#9aa4b0")
	var command := words[0].to_upper()
	var argument := words[1] if words.size() > 1 else ""
	match command:
		"HELP":
			show_help()
		"SCAN":
			print_line("NODES: " + " / ".join(NODES))
			kestrel("cam-kettle-03 is the one that turned to look at us.")
		"TRACE":
			trace(argument)
		"DECRYPT":
			decrypt(argument.to_upper())
		"WALL":
			plant_wall()
		"EXIT":
			print_line("Session closed.")
			kestrel("We can come back. It is not going anywhere. That is the problem.")
			await get_tree().create_timer(1.2).timeout
			close()
		"HELLO":
			kestrel("Hello, Jax. You are right there. You could just talk.")
		"ROOK":
			print_line("rook.pitchief: last seen 20:02, garage bay 1. Status: hungry.")
		"OVERCLOCK":
			if stage == Stage.INSIDE:
				overclock("I am listening.")
			else:
				print_line("Unknown command. Type HELP.")
		_:
			print_line("Unknown command. Type HELP.")


func trace(node_name: String) -> void:
	if node_name == "":
		print_line("TRACE needs a node name. Try SCAN first.")
	elif node_name.to_lower() == "cam-kettle-03":
		print_line("cam-kettle-03 -> relay-overpass-9 -> grid.helix.traffic [LOCKED]")
		kestrel("It is locked. The key will be something Helix would never think was important.")
		if stage == Stage.START:
			stage = Stage.TRACED
	else:
		print_line("No route from here.")
		kestrel("That one is just a camera. A very boring camera.")


func decrypt(key: String) -> void:
	if stage == Stage.START:
		print_line("Nothing here is locked. TRACE first.")
		return
	if stage != Stage.TRACED:
		print_line("Already open.")
		return
	if KEYS.has(key):
		print_line("KEY ACCEPTED. grid.helix.traffic OPEN.")
		overclock("Hello again, Jax. You are in my house now.")
		stage = Stage.INSIDE
		return
	attempts_left -= 1
	if attempts_left > 0:
		print_line("ACCESS DENIED. %d attempts remain." % attempts_left)
		kestrel("Think like the Guild. Helix threw their sigils away.")
	else:
		print_line("LOCKOUT. Connection dropped.")
		overclock("Try again when you've learned to knock.")
		stage = Stage.START
		attempts_left = 3


func plant_wall() -> void:
	if stage != Stage.INSIDE:
		print_line("You need to be inside the grid to plant a wall.")
		return
	stage = Stage.DONE
	print_line("FIREWALL PLANTED ON relay-overpass-9. Kettle Street traffic cameras: blind.")
	overclock("Clever. Temporary, but clever.")
	kestrel("I made a firewall part from the trace. It is in the garage.")
	print_line("")
	print_line("TRACE COMPLETE. Reward: VOLT FIREWALL added to parts.", KESTREL_COLOR)
	Game.give_part("volt_firewall")
	Game.set_flag("terminal_hacked")
