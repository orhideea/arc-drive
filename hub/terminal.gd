extends Control
## A typed-command puzzle on Kestrel's terminal. The puzzle itself (its steps, answers,
## hints and replies) is data in story/puzzles.json, so later acts can add puzzles
## without new code. The player can type ASK for a hint, after three misses
## Kestrel offers to do the step. The command to try shows after either.

signal closed

const KESTREL_COLOR := "#33e5ff"
const OVERCLOCK_COLOR := "#ff4088"
const MISSES_BEFORE_OFFER := 3

@export var puzzle_id := "backtrace"

var puzzle: Dictionary
var step_index := 0
var misses := 0
var asks := 0
var offered_help := false

@onready var output: RichTextLabel = %Output
@onready var input: LineEdit = %Input
@onready var hint: Label = %Hint


func _ready() -> void:
	add_to_group("menu_screens")
	input.text_submitted.connect(_on_text_submitted)
	%Back.pressed.connect(close)
	hide()


func open() -> void:
	puzzle = StoryData.load_file("puzzles.json")[puzzle_id]
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	output.clear()
	# Progress is kept between visits.
	step_index = 0
	while Game.has_flag("%s_step_%d" % [puzzle_id, step_index]):
		step_index += 1
	misses = 0
	asks = 0
	offered_help = false
	print_line(puzzle.title)
	for line: String in puzzle.intro:
		print_line(line)
	if step_index > 0 and not is_finished():
		print_lines(["KESTREL: We were at step %d. Type ASK if you want a reminder." % (step_index + 1)])
	print_line("Type HELP for commands.")
	update_hint()
	input.clear()
	input.grab_focus()


func close() -> void:
	hide()
	closed.emit()


# Uses _input so Esc still closes the terminal while the command line has focus.
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func is_finished() -> bool:
	return step_index >= puzzle.steps.size()


func current_step() -> Dictionary:
	return puzzle.steps[step_index]


func print_line(text: String, color := "") -> void:
	if color == "":
		output.append_text(text + "\n")
	else:
		output.append_text("[color=%s]%s[/color]\n" % [color, text])


## Prints lines from the puzzle data, in Kestrel's or Overclock's colour when they speak.
func print_lines(lines: Array) -> void:
	for line: String in lines:
		if line.begins_with("KESTREL:"):
			print_line(line, KESTREL_COLOR)
		elif line.begins_with("OVERCLOCK:"):
			print_line(line, OVERCLOCK_COLOR)
		else:
			print_line(line)


func update_hint() -> void:
	if is_finished():
		hint.text = ""
	elif asks > 0 or misses >= MISSES_BEFORE_OFFER:
		hint.text = "Try: %s" % current_step().try
	else:
		hint.text = "Stuck? Type ASK."


func _on_text_submitted(text: String) -> void:
	input.clear()
	var typed := " ".join(text.strip_edges().split(" ", false)).to_upper()
	if typed == "":
		return
	print_line("> " + text.strip_edges(), "#9aa4b0")
	run_command(typed)


func run_command(typed: String) -> void:
	match typed:
		"HELP":
			print_lines(puzzle.help)
			return
		"ASK":
			ask_kestrel()
			return
		"EXIT":
			print_line("Session closed.")
			print_lines(["KESTREL: We can come back. It is not going anywhere. That is the problem."])
			await get_tree().create_timer(1.2).timeout
			close()
			return
		"YES":
			if offered_help:
				print_lines(["KESTREL: Done. You'd have got it. Probably."])
				print_line("> " + current_step().accept[0], "#9aa4b0")
				complete_step()
				return

	if not is_finished() and current_step().accept.has(typed):
		complete_step()
		return
	reply_to(typed)


func reply_to(typed: String) -> void:
	var first_word := typed.get_slice(" ", 0)
	var replies: Dictionary = puzzle.replies
	var step: Dictionary = {} if is_finished() else current_step()
	if step.has("wrong_starts_with") and typed.begins_with(step.wrong_starts_with):
		count_miss()
		print_lines(step.third_wrong if misses >= MISSES_BEFORE_OFFER and step.has("third_wrong") else step.wrong)
	elif replies.has(typed):
		print_lines(replies[typed])
		count_miss()
	elif typed != first_word and replies.has(first_word + " *"):
		print_lines(replies[first_word + " *"])
		count_miss()
	elif replies.has(first_word):
		print_lines(replies[first_word])
		count_miss()
	else:
		print_line("Unknown command. Type HELP.")
		count_miss()


func count_miss() -> void:
	if is_finished():
		return
	misses += 1
	update_hint()
	if misses >= MISSES_BEFORE_OFFER and not offered_help:
		offered_help = true
		print_lines(["KESTREL: Want me to take this one? Type YES, or keep trying."])


## Each ASK on the same step gives a more direct hint. After the last one, Kestrel types it.
func ask_kestrel() -> void:
	if is_finished():
		print_lines(["KESTREL: We're done here. Type EXIT."])
		return
	var hints: Array = current_step().ask
	if asks < hints.size():
		print_lines(["KESTREL: " + hints[asks]])
		asks += 1
		update_hint()
	else:
		print_lines(["KESTREL: I'll type it."])
		print_line("> " + current_step().accept[0], "#9aa4b0")
		complete_step()


func complete_step() -> void:
	print_lines(current_step().done)
	Game.set_flag("%s_step_%d" % [puzzle_id, step_index])
	step_index += 1
	misses = 0
	asks = 0
	offered_help = false
	update_hint()
	if is_finished():
		print_line("")
		for line: String in puzzle.finish:
			print_line(line, KESTREL_COLOR)
		if puzzle.has("reward_part"):
			Game.give_part(puzzle.reward_part)
		Game.set_flag(puzzle.flag)
