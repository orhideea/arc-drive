extends Control
## The garage screen: pick a slot, compare parts, buy and fit them, then go to the next event.

signal closed

const CarStats := preload("res://vehicles/car/car_stats.gd")
const RigPanel := preload("res://garage/rig_panel.gd")
## The header's tabs, and the flag that brings each one: the suit once Jax has seen it,
## the drone once the Pit's cups are open.
const TABS := {"car": "", "suit": "seen_mark_one", "drone": "bought_frame"}
## A line of advice for some story steps.
const HINTS := {
	"qualifier": "Welcome to the garage. Click a slot on the left to see the parts you own.",
	"grand_prix": "Overclock will try to hack the car. Parts with SHIELDING keep it out.",
}
const SLOTS := ["core", "frame", "drive", "bike_drive", "armor", "module"]
const SLOT_LABELS := {
	"core": "CORE  -  power and Flux type",
	"frame": "FRAME  -  weight and handling",
	"drive": "DRIVE  -  speed and acceleration",
	"bike_drive": "BIKE DRIVE  -  hover-bike races only",
	"armor": "ARMOR  -  protection and shielding",
	"module": "MODULE  -  special ability",
}
const ALL_PARTS := [
	"helix_cell", "ember_core", "stable_core",
	"steel_frame", "carbon_frame", "frost_titanium_frame", "ember_titanium_frame", "volt_titanium_frame",
	"street_drive", "circuit_drive", "ember_drive",
	"stock_bike", "rail_skimmer", "spiral_coil",
	"light_plating", "iron_plating", "sigil_plating", "undertow_plating", "iron_undertow_plating",
	"no_module", "drift_stabilizer", "nitro_injector", "volt_firewall", "volt_jammer", "pit_scanner",
	"pit_brawler_frame", "purge_sigil",
	"mark3_shell", "mercy_pulse", "squad_uplink", "ghost_wing", "aether_shard",
	"phantom_cell", "retrieval_drive",
]
## Parts the shop never sells. They come from the story or the black market instead.
const STORY_PARTS := [
	"stable_core", "ember_titanium_frame", "volt_titanium_frame", "undertow_plating", "iron_undertow_plating", "volt_jammer", "pit_scanner",
	"pit_brawler_frame", "purge_sigil",
	"mark3_shell", "mercy_pulse", "squad_uplink", "aether_shard",
	"phantom_cell", "retrieval_drive", "rail_skimmer", "spiral_coil",
]
## Small enough that all seven and the footer fit the window without scrolling.
const SLOT_BUTTON_SIZE := Vector2(300, 56)
const SLOT_TEXT_SIZE := 18
const PURCHASE_QUIPS := [
	"KESTREL: Installed. I gave it a name. I will not tell you the name.",
	"KESTREL: Rook will ask how much that cost. I will say I do not know.",
	"KESTREL: New part. The car seems happier. I am projecting.",
]
var selected_slot := "core"
var selected_part: Part
var selected_tab := "car"
var tab_buttons := {}
var rig_panels := {}
var design_button := Button.new()
var rest_button := Button.new()
var stat_bars := preload("res://garage/stat_bars.gd").new()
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
	stat_rows.add_child(stat_bars)
	design_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	design_panel.hide()
	%PartsPanel.get_parent().add_child(design_panel)
	add_tabs()
	rest_button.text = "REST  (Jax is bruised)"
	rest_button.pressed.connect(func() -> void:
		Game.rest()
		rest_button.hide()
		Messages.say("KESTREL: Twenty minutes on the couch. Much better."))
	next_event_button.add_sibling(rest_button)
	hide()


## CAR, SUIT and DRONE buttons beside the title.
func add_tabs() -> void:
	var header := credits_label.get_parent()
	for tab: String in TABS:
		var button := Button.new()
		button.text = tab.to_upper()
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(130, 0)
		button.pressed.connect(select_tab.bind(tab))
		header.add_child(button)
		header.move_child(button, header.get_child_count() - 2)
		tab_buttons[tab] = button


func select_tab(tab: String) -> void:
	selected_tab = tab
	slot_buttons.visible = tab == "car"
	for name_of_tab: String in tab_buttons:
		tab_buttons[name_of_tab].button_pressed = name_of_tab == tab
	for panel: Control in rig_panels.values():
		panel.hide()
	if tab == "car":
		select_slot(selected_slot)
		return
	%PartsPanel.hide()
	%DetailPanel.hide()
	design_panel.hide()
	if not rig_panels.has(tab):
		var panel := RigPanel.new()
		panel.kind = tab
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.bought.connect(refresh_slot_buttons)
		%PartsPanel.get_parent().add_child(panel)
		rig_panels[tab] = panel
	rig_panels[tab].show()
	var title := "SUIT BUILDER" if tab == "suit" else "DRONE BUILDER"
	ControlsCard.show_once(self, "controls_%s_builder" % tab, title, [tab + "_builder"])


func open() -> void:
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var step: Dictionary = Game.current_step()
	next_event_button.text = "NEXT EVENT:  %s" % step.get("title", "")
	next_event_button.visible = step.kind == "race"
	# Only the tabs the story has reached are shown, and none of them while there is just the car.
	for tab: String in tab_buttons:
		tab_buttons[tab].visible = Game.has_flag("seen_mark_one") and (TABS[tab] == "" or Game.has_flag(TABS[tab]))
	rest_button.visible = Game.bruised
	# Hover bikes come with the Sky Lanes in Act 2.
	slot_buttons.get_child(SLOTS.find("bike_drive")).visible = Game.has_flag("bought_frame")
	select_tab("car")
	# Written in the heading, where it covers nothing.
	%Hint.text = HINTS.get(step.id, "")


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
	credits_label.text = "%d CREDITS  ·  REPUTATION %d" % [Game.credits, Game.reputation]
	if selected_tab != "car":
		return
	for i in SLOTS.size():
		var slot: String = SLOTS[i]
		var button: Button = slot_buttons.get_child(i)
		button.text = "%s\n%s" % [slot.to_upper().replace("_", " "), Game.get_part(Game.equipped[slot]).display_name]
		button.button_pressed = slot == selected_slot
	design_button.button_pressed = selected_slot == "design"


func select_part(part: Part) -> void:
	selected_part = part
	part_name.text = part.display_name
	part_description.text = part.description
	if Game.sigil_on(part.id) != "":
		part_description.text += "  (%s sigil etched)" % Game.sigil_on(part.id).capitalize()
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
	var current_parts := Game.equipped_parts(part.slot == "bike_drive")
	var preview_parts: Array = []
	for fitted in current_parts:
		preview_parts.append(Game.etched(part) if fitted.slot == part.slot else fitted)
	stat_bars.show_stats(CarStats.of(Game.car_design, preview_parts), CarStats.of(Game.car_design, current_parts))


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
