extends PauseCard
## The fight board for the illegal bouts under the Lantern Market: pick the Pit or the Drone
## Cup, see the ranked opponents with their fees, prizes and Jax's record, and pay to fight.
## BACK or Esc leaves.

const SideBouts := preload("res://levels/side_bouts.gd")
const RigStats := preload("res://garage/rig_stats.gd")

## Whether Jax fights in the Pit in the suit, rather than sending the robot.
static var as_suit := false

var showing := SideBouts.PIT
## The place to come back to after the bout, or "" for Kettle Street.
var from_place := ""
var tabs: Array[Button] = []
var fighter_button: Button
var list := VBoxContainer.new()


static func open_over(parent: Node, place := "") -> PauseCard:
	var board: PauseCard = load("res://ui/fight_board.gd").new()
	board.from_place = place
	parent.add_child(board)
	return board


func _ready() -> void:
	super()
	rows.add_theme_constant_override("separation", 10)
	add_text("THE FIGHT BOARD", 32, Color(1, 0.75, 0.3))
	add_text("%d CREDITS  ·  No licences, no refunds. Build your fighter in the garage." % get_node("/root/Game").credits, 17)
	var row := HBoxContainer.new()
	for info: Array in [["THE PIT", SideBouts.PIT], ["DRONE CUP", SideBouts.CUP]]:
		var tab := make_button(info[0])
		tab.toggle_mode = true
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.pressed.connect(show_list.bind(info[1]))
		row.add_child(tab)
		tabs.append(tab)
	rows.add_child(row)
	fighter_button = make_button("")
	fighter_button.pressed.connect(func() -> void:
		as_suit = not as_suit
		show_list(showing))
	rows.add_child(fighter_button)
	list.add_theme_constant_override("separation", 8)
	rows.add_child(list)
	var back := make_button("← BACK")
	back.pressed.connect(dismiss)
	rows.add_child(back)
	show_list(SideBouts.PIT)
	back.grab_focus()


func make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 18)
	return button


func show_list(bouts: Array) -> void:
	showing = bouts
	tabs[0].button_pressed = bouts == SideBouts.PIT
	tabs[1].button_pressed = bouts == SideBouts.CUP
	fighter_button.visible = bouts == SideBouts.PIT
	fighter_button.text = "YOU FIGHT WITH:  %s   (click to change)" % ("THE SUIT" if as_suit else "YOUR ROBOT, slower and tougher")
	for child in list.get_children():
		child.queue_free()
	var game := get_node("/root/Game")
	for i in bouts.size():
		var bout: Dictionary = bouts[i]
		var record: Array = game.record_of(bout.id)
		var line := "%d.  %s      won %d  ·  lost %d" % [i + 1, bout.name, record[0], record[1]]
		var terms := "Entry %d cr  ·  Prize %d cr" % [bout.fee, bout.prize]
		if bout.has("part") and not game.owns_rig_part(bout.part):
			terms += "  +  %s" % RigStats.PARTS[bout.part].name
		var button := make_button("")
		if i > 0 and game.record_of(bouts[i - 1].id)[0] == 0:
			terms = "Beat number %d first." % i
			button.disabled = true
		elif game.credits < bout.fee:
			terms += "   (not enough credits)"
			button.disabled = true
		button.text = "%s\n%s" % [line, terms]
		button.pressed.connect(fight.bind(bout))
		list.add_child(button)


func fight(bout: Dictionary) -> void:
	var chosen := bout.duplicate()
	chosen.as_suit = as_suit
	chosen.back = from_place
	dismiss()
	get_node("/root/Game").start_side_bout(chosen)


# Buttons are clicked, so a click elsewhere doesn't close the board. Esc backs out.
func _input(event: InputEvent) -> void:
	if opened_time > 0.3 and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		dismiss()
