class_name ControlsCard
extends PauseCard
## Lists the controls for a new kind of play, shown the first time the player
## walks, drives or fights.


## Shows the card once per save, keyed by `flag`. Await `closed` on the result,
## or skip waiting when it returns null because the card was already seen.
static func show_once(parent: Node, flag: String, title: String, sections: PackedStringArray) -> ControlsCard:
	# Looked up by path, since a static function can be compiled before the autoloads exist.
	var game := parent.get_node("/root/Game")
	if game.has_flag(flag):
		return null
	game.set_flag(flag)
	var card := ControlsCard.new()
	card.add_text(title, 36, Color(0, 0.9, 1))
	var table := ControlsTable.new()
	table.sections = sections
	table.columns = 2 if sections.size() > 1 else 1
	table.font_size = 22 if sections.size() == 1 else 18
	card.rows.add_child(table)
	card.add_continue_hint("Press E, Enter or click to start.   See these again any time: Pause, then Settings.")
	parent.add_child(card)
	# Sections go one under another if side by side they would be wider than the window.
	if table.get_combined_minimum_size().x > card.rows.get_viewport().get_visible_rect().size.x * 0.8:
		table.columns = 1
	return card
