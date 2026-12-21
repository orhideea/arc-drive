extends Control
## Act 4, Mission 3, "Inside": Jax face-down on the garage workbench while Kestrel goes
## into the spine augment to cut out Marr's node. A terminal puzzle: SCAN, TRACE, WALL,
## PURGE. Closing the terminal early leaves a button to go back in.

const BRIEFING := [
	"Jax is face-down on the workbench. Rook holds Jax's hand.",
	"ROOK: I'm not squeezing. You're squeezing.",
	"KESTREL: This is your spine on the screen. Each name is a vertebra. Something in there doesn't belong.",
]

@onready var terminal: Control = %Terminal


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	%Reopen.hide()
	%Reopen.pressed.connect(open_terminal)
	terminal.closed.connect(_on_terminal_closed)
	Messages.play_conversation(BRIEFING)
	await Messages.conversation_finished
	open_terminal()


func open_terminal() -> void:
	%Reopen.hide()
	terminal.open()


func _on_terminal_closed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if Game.has_flag("spine_node_removed"):
		Game.complete_step()
	else:
		%Reopen.show()
		%Reopen.grab_focus()
