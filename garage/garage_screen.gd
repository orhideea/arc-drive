extends Control
## The garage screen: pick a slot, compare parts, buy and fit them, then go to the next event.

signal closed

const SLOTS := ["core", "frame", "drive", "armor", "module"]
const SLOT_LABELS := {
	"core": "CORE  -  power and Flux type",
	"frame": "FRAME  -  weight and handling",
	"drive": "DRIVE  -  speed and acceleration",
	"armor": "ARMOR  -  protection and shielding",
	"module": "MODULE  -  special ability",
}
const ALL_PARTS := [
	"helix_cell", "ember_core", "stable_core",
	"steel_frame", "carbon_frame", "frost_titanium_frame", "ember_titanium_frame", "volt_titanium_frame",
	"street_drive", "circuit_drive", "ember_drive",
	"light_plating", "iron_plating", "sigil_plating", "undertow_plating", "iron_undertow_plating",
	"no_module", "drift_stabilizer", "nitro_injector", "volt_firewall", "volt_jammer", "pit_scanner",
	"pit_brawler_frame", "purge_sigil",
	"mark3_shell", "mercy_pulse", "squad_uplink", "ghost_wing", "aether_shard",
]
## Parts the shop never sells. They come from the story instead.
const STORY_PARTS := [
	"stable_core", "ember_titanium_frame", "volt_titanium_frame", "undertow_plating", "iron_undertow_plating", "volt_jammer", "pit_scanner",
	"pit_brawler_frame", "purge_sigil",
	"mark3_shell", "mercy_pulse", "squad_uplink", "aether_shard",
]
## Small enough that all six and the footer fit the window without scrolling.
const SLOT_BUTTON_SIZE := Vector2(300, 64)
const SLOT_TEXT_SIZE := 20
const PURCHASE_QUIPS := [
	"KESTREL: Installed. I gave it a name. I will not tell you the name.",
	"KESTREL: Rook will ask how much that cost. I will say I do not know.",
	"KESTREL: New part. The car seems happier. I am projecting.",
]
## Each stat bar: label, stat name, the value that fills the bar, and whether lower is better.
const STAT_BARS := [
	["POWER", "engine_power", 4000.0, false],
	["BOOST", "boost_power", 4800.0, false],
	["BOOST REFILL", "boost_refill", 0.2, false],
	["GRIP", "grip", 6.0, false],
	["WEIGHT", "mass", 1300.0, true],
	["SHIELDING", "shielding", 1.0, false],
]

var selected_slot := "core"
var selected_part: Part
var design_button := Button.new()
var design_panel := preload("res://garage/design_panel.gd").new()

@onready var credits_label: Label = %Credits
@onready var slot_buttons: VBoxContainer = %SlotButtons
@onready var slot_title: Label = %SlotTitle
@onready var part_list: VBoxContainer = %PartList
@onready var part_name: Label = %PartName
@onready var part_description: Label = %PartDescription
@onready var part_flavour: Label = %PartFlavour
@onready var stat_rows: VBoxContainer = %StatRows
@onready var action_button: Button = %Action
@onready var next_event_button: Button = %NextEvent


func _ready() -> void:
	add_to_group("menu_screens")
	%Back.pressed.connect(close)
	next_event_button.pressed.connect(_on_next_event_pressed)
	action_button.pressed.connect(_on_action_pressed)
	for slot in SLOTS:
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.toggle_mode = true
		button.custom_minimum_size = SLOT_BUTTON_SIZE
		button.add_theme_font_size_override("font_size", SLOT_TEXT_SIZE)
		button.pressed.connect(select_slot.bind(slot))
		slot_buttons.add_child(button)
	design_button.text = "DESIGN\nShape, armour, material, paint"
	design_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	design_button.toggle_mode = true
	design_button.custom_minimum_size = SLOT_BUTTON_SIZE
	design_button.add_theme_font_size_override("font_size", SLOT_TEXT_SIZE)
	design_button.pressed.connect(select_design)
	slot_buttons.add_child(design_button)
	design_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	design_panel.hide()
	%PartsPanel.get_parent().add_child(design_panel)
	hide()


func open() -> void:
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var step: Dictionary = Game.current_step()
	next_event_button.text = "NEXT EVENT:  %s" % step.get("title", "")
	next_event_button.visible = step.kind == "race"
	select_slot(selected_slot)
	if step.id == "qualifier":
		Messages.show_tip("garage_open", "Welcome to the garage. Click a slot on the left to see the parts you own.")
	elif step.id == "grand_prix":
		Messages.show_tip("garage_shielding", "Overclock will try to hack the car. Parts with SHIELDING keep it out.")


func close() -> void:
	Game.save_game()
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func select_design() -> void:
	selected_slot = "design"
	%PartsPanel.hide()
	%DetailPanel.hide()
	design_panel.show()
	refresh_slot_buttons()


func select_slot(slot: String) -> void:
	if slot == "design":
		select_design()
		return
	%PartsPanel.show()
	%DetailPanel.show()
	design_panel.hide()
	selected_slot = slot
	slot_title.text = SLOT_LABELS[slot]
	for child in part_list.get_children():
		child.queue_free()

	for id in ALL_PARTS:
		var part := Game.get_part(id)
		if part.slot != slot:
			continue
		if STORY_PARTS.has(id) and not Game.owned_parts.has(id):
			continue
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, 52)
		button.text = "%s     %s" % [part.display_name, part_status(part)]
		button.pressed.connect(select_part.bind(part))
		button.mouse_entered.connect(select_part.bind(part))
		part_list.add_child(button)
	select_part(Game.get_part(Game.equipped[slot]))
	refresh_slot_buttons()


func part_status(part: Part) -> String:
	if Game.equipped[part.slot] == part.id:
		return "FITTED"
	if Game.owned_parts.has(part.id):
		return "OWNED"
	return "%d cr" % part.price


func refresh_slot_buttons() -> void:
	credits_label.text = "%d CREDITS" % Game.credits
	for i in SLOTS.size():
		var slot: String = SLOTS[i]
		var button: Button = slot_buttons.get_child(i)
		button.text = "%s\n%s" % [slot.to_upper(), Game.get_part(Game.equipped[slot]).display_name]
		button.button_pressed = slot == selected_slot
	design_button.button_pressed = selected_slot == "design"


func select_part(part: Part) -> void:
	selected_part = part
	part_name.text = part.display_name
	part_description.text = part.description
	part_flavour.text = part.flavour
	show_stats(part)

	if Game.equipped[part.slot] == part.id:
		action_button.text = "FITTED"
		action_button.disabled = true
	elif Game.owned_parts.has(part.id):
		action_button.text = "FIT"
		action_button.disabled = false
	elif Game.credits >= part.price:
		action_button.text = "BUY  (%d cr)" % part.price
		action_button.disabled = false
	else:
		action_button.text = "NOT ENOUGH CREDITS"
		action_button.disabled = true


## Shows the car's stats with this part fitted, and how they differ from now.
func show_stats(part: Part) -> void:
	var current_parts := Game.equipped_parts()
	var preview_parts: Array = []
	for fitted in current_parts:
		preview_parts.append(part if fitted.slot == part.slot else fitted)
	var now := Part.total_stats(current_parts)
	var preview := Part.total_stats(preview_parts)

	for child in stat_rows.get_children():
		child.queue_free()
	for bar_info in STAT_BARS:
		var stat: String = bar_info[1]
		var row := HBoxContainer.new()
		var name_label := Label.new()
		name_label.text = bar_info[0]
		name_label.custom_minimum_size = Vector2(170, 0)
		name_label.add_theme_font_size_override("font_size", 18)
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.max_value = bar_info[2]
		bar.value = preview[stat]
		bar.custom_minimum_size = Vector2(220, 14)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var change := Label.new()
		change.add_theme_font_size_override("font_size", 18)
		var difference: float = preview[stat] - now[stat]
		if not is_zero_approx(difference):
			var better: bool = (difference > 0.0) != bar_info[3]
			change.text = ("+" if difference > 0.0 else "") + format_stat(stat, difference)
			change.modulate = Color(0.4, 1, 0.5) if better else Color(1, 0.4, 0.4)
		row.add_child(name_label)
		row.add_child(bar)
		row.add_child(change)
		stat_rows.add_child(row)


func format_stat(stat: String, value: float) -> String:
	match stat:
		"boost_refill", "shielding":
			return "%d%%" % roundi(value * 100.0)
		"grip":
			return "%.1f" % value
	return "%d" % roundi(value)


func _on_action_pressed() -> void:
	var part := selected_part
	if not Game.owned_parts.has(part.id):
		if not Game.buy_part(part):
			return
		Messages.say(PURCHASE_QUIPS.pick_random())
	Game.equip_part(part)
	Messages.show_tip("first_fit", "Fitted. Green numbers are better, red are worse. Trust the numbers, mostly.")
	select_slot(part.slot)


func _on_next_event_pressed() -> void:
	Game.start_event()
