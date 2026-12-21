class_name ControlsCard
extends CanvasLayer
## A full-screen card listing the controls for a new kind of play, shown the first time
## the player walks, drives or fights. The game waits underneath until it's closed.

signal closed

const THEME := preload("res://ui/theme.tres")

var opened_time := 0.0


## Shows the card once per save, keyed by `flag`. Await `closed` on the result,
## or skip waiting when it returns null because the card was already seen.
static func show_once(parent: Node, flag: String, title: String, sections: PackedStringArray) -> ControlsCard:
	# Looked up by path, since a static function can be compiled before the autoloads exist.
	var game := parent.get_node("/root/Game")
	if game.has_flag(flag):
		return null
	game.set_flag(flag)
	var card := ControlsCard.new()
	card.build(title, sections)
	parent.add_child(card)
	return card


func build(title: String, sections: PackedStringArray) -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.05, 0.88)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.theme = THEME
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 24)
	panel.add_child(rows)
	var heading := Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", 36)
	heading.add_theme_color_override("font_color", Color(0, 0.9, 1))
	rows.add_child(heading)
	var table := ControlsTable.new()
	table.sections = sections
	table.columns = 2 if sections.size() > 1 else 1
	table.font_size = 22
	rows.add_child(table)
	var hint := Label.new()
	hint.text = "Press E, Enter or click to start.   You can see these again any time: Pause, then Settings."
	hint.add_theme_font_size_override("font_size", 18)
	hint.modulate = Color(1, 1, 1, 0.7)
	rows.add_child(hint)


func _ready() -> void:
	get_tree().paused = true


func _process(delta: float) -> void:
	opened_time += delta


func _input(event: InputEvent) -> void:
	# A short delay, so a key held from the moment before doesn't close the card unread.
	if opened_time < 0.6:
		return
	var pressed_key := event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")
	var clicked: bool = event is InputEventMouseButton and event.pressed
	if pressed_key or clicked:
		get_viewport().set_input_as_handled()
		get_tree().paused = false
		closed.emit()
		queue_free()
