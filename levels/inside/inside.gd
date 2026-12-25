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
	var spine := Control.new()
	spine.set_anchors_preset(Control.PRESET_FULL_RECT)
	spine.draw.connect(draw_spine.bind(spine))
	add_child(spine)
	# Behind the words, the button and the terminal, in front of the dark background.
	move_child(spine, 1)
	%Reopen.hide()
	%Reopen.pressed.connect(open_terminal)
	terminal.closed.connect(_on_terminal_closed)
	Messages.play_conversation(BRIEFING)
	await Messages.conversation_finished
	open_terminal()


## Kestrel's scan of Jax's back: the vertebrae, with Marr's node glowing in the fourth.
func draw_spine(spine: Control) -> void:
	var middle := spine.size.x / 2.0
	var font := get_theme_default_font()
	for i in 12:
		var y := 122.0 + i * 29.0
		var x := middle + sin(i * 0.45) * 40.0
		var found := i == 3
		var color := Color(1, 0.15, 0.45) if found else Color(0.2, 0.75, 0.9)
		spine.draw_rect(Rect2(x - 44.0, y, 88.0, 22.0), Color(color, 0.3))
		spine.draw_rect(Rect2(x - 44.0, y, 88.0, 22.0), color, false, 2.0)
		spine.draw_line(Vector2(x - 44.0, y + 11.0), Vector2(x - 80.0, y + 18.0), color, 2.0, true)
		spine.draw_line(Vector2(x + 44.0, y + 11.0), Vector2(x + 80.0, y + 18.0), color, 2.0, true)
		spine.draw_string(font, Vector2(x + 96.0, y + 17.0), "VERTEBRA %d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)
		if found:
			spine.draw_circle(Vector2(x, y + 11.0), 8.0, color)
			spine.draw_arc(Vector2(x, y + 11.0), 20.0, 0.0, TAU, 32, color, 2.0, true)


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
