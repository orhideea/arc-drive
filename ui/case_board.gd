class_name CaseBoard
extends PauseCard
## The case board for an investigation step: each clue found so far, with one line about it.
## Opened with [C] while the current story step has "clues".

const CLUES := {
	"clue_door_log": ["DOOR LOG", "The garage door opened at 02:51 with a valid code. Rook's code, three times this month."],
	"clue_scanner": ["PIT SCANNER", "A Helix scanner hidden under our pit bench. Serial HX-0401. Bay 01's tag on the case."],
	"clue_uplink": ["UPLINK TRACE", "The scanner sends everything to bay 01's pit computer. Bay 01 is Nova's."],
}


static func open_over(parent: Node) -> CaseBoard:
	var board := CaseBoard.new()
	board.fill(Game.current_step().get("clues", []))
	parent.add_child(board)
	return board


static func can_open() -> bool:
	return Game.current_step().has("clues")


func fill(clues: Array) -> void:
	add_text("CASE BOARD", 34, Color(1, 0.3, 0.3))
	add_text("More clues make a confrontation easier. Some clues lie. Check where they came from.", 18, Color(1, 1, 1, 0.6))
	for flag: String in clues:
		var clue: Array = CLUES[flag]
		if Game.has_flag(flag):
			add_text(clue[0], 24, Color(0, 0.9, 1))
			add_text(clue[1], 18)
		else:
			add_text("?  Not found yet", 22, Color(1, 1, 1, 0.35))
	if clues.all(func(flag: String) -> bool: return Game.has_flag(flag)):
		add_text("The red string runs from the scanner to bay 01. Not to Rook.", 20, Color(1, 0.3, 0.3))
	add_continue_hint()
