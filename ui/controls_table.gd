class_name ControlsTable
extends GridContainer
## A readable table of keys and what they do, one titled block per section.
## Used by the settings screen and by the controls cards shown before each new kind of play.

const SECTIONS := {
	"shortcuts": ["KEYBOARD SHORTCUTS", [
		["M", "Mute or unmute"],
		["F11", "Full screen on or off"],
		["Esc", "Back, or pause"],
		["Space", "Pause or resume a cutscene"],
	]],
	"driving": ["DRIVING", [
		["W  or  Up", "Accelerate"],
		["S  or  Down", "Brake, then reverse"],
		["A D  or  Left Right", "Steer"],
		["Space", "Handbrake, to drift"],
		["Shift", "Boost"],
		["F", "Use a pickup"],
		["R", "Back on the track if stuck"],
		["V  or  middle mouse", "Change the camera (first person too)"],
		["Drag with either mouse button  or  Z X", "Look around (trackpad: two-finger drag)"],
	]],
	"on_foot": ["ON FOOT", [
		["W A S D  or  arrows", "Walk"],
		["Drag with either mouse button  or  Z X", "Look around (trackpad: two-finger drag)"],
		["E", "Use, talk, open"],
		["G", "Show the trail to the goal again"],
		["Space", "Jump"],
		["Shift", "Dodge"],
		["Tab", "Codex (who's who, lore)"],
		["C", "Case board (during an investigation)"],
		["N  or  MAP button", "Map of Kettle Street"],
		["V  or  middle mouse", "Change the camera (first person too)"],
	]],
	"fight": ["SUIT FIGHT", [
		["W A S D", "Move. The suit faces the nearest enemy"],
		["Left mouse  or  J", "Light attack"],
		["Right mouse  or  K", "Heavy attack, staggers. Drag with it to turn the camera"],
		["F  or  L", "Parry: tap just before a hit"],
		["Space", "Jump"],
		["Shift", "Dodge when an enemy glows, the way you hold (back if none)"],
		["E", "Grab a staggered enemy"],
		["V  or  middle mouse", "Change the camera (first person too)"],
	]],
	"drone": ["DRONE FLYING", [
		["W A S D", "Fly"],
		["Space", "Up"],
		["Ctrl", "Down"],
		["Shift", "Dash"],
		["Drag with right mouse", "Aim"],
		["Left mouse", "Fire"],
	]],
	"suit_builder": ["SUIT BUILDER", [
		["Point at a part", "See what it would change"],
		["Click a part", "Fit it (buys it first if you don't own it)"],
		["Paint, plates, neon, visor", "Change the look, free"],
		["Drag the model", "Turn it"],
		["Esc  or  BACK", "Leave the garage"],
	]],
	"drone_builder": ["DRONE BUILDER", [
		["Point at a part", "See what it would change"],
		["Click a part", "Fit it (buys it first if you don't own it)"],
		["Paint and neon", "Change the look, free"],
		["Drag the model", "Turn it"],
		["Esc  or  BACK", "Leave the garage"],
	]],
	"general": ["ANY TIME", [
		["Esc  or  II button", "Pause"],
		["Mouse wheel", "Zoom the camera"],
		["V  or  VIEW button", "Change the camera"],
		["Mouse pointer", "Always on screen: click the II and VIEW buttons"],
	]],
}
const KEY_COLOR := Color(0, 0.9, 1)

@export var sections: PackedStringArray = ["driving", "on_foot", "fight", "drone", "general"]
@export var font_size := 20


func _ready() -> void:
	add_theme_constant_override("h_separation", 48)
	add_theme_constant_override("v_separation", 24)
	for section in sections:
		add_child(make_block(SECTIONS[section][0], SECTIONS[section][1]))


func make_block(title: String, rows: Array) -> Control:
	var block := VBoxContainer.new()
	var heading := Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", font_size + 2)
	heading.add_theme_color_override("font_color", Color(1, 0.75, 0.3))
	block.add_child(heading)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 6)
	for row: Array in rows:
		var key := Label.new()
		key.text = row[0]
		key.add_theme_color_override("font_color", KEY_COLOR)
		key.add_theme_font_size_override("font_size", font_size)
		var action := Label.new()
		action.text = row[1]
		action.add_theme_font_size_override("font_size", font_size)
		grid.add_child(key)
		grid.add_child(action)
	block.add_child(grid)
	return block
