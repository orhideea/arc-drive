class_name CrucibleCard
extends PauseCard
## Marr's Crucible: pick a part, pick an element, then hold the left mouse button to heat it
## and let go inside the cyan band. Too cold does nothing; too hot cracks the part.
## The first crack is forgiven, since Kestrel is watching the first infusion.

## Which element turns which part into which new part.
const RECIPES := {
	"frost_titanium_frame": {"ember": "ember_titanium_frame", "volt": "volt_titanium_frame"},
	"undertow_plating": {"iron": "iron_undertow_plating"},
}
const ELEMENTS := {
	"ember": ["EMBER", "Heat and speed", Color(1, 0.5, 0.15)],
	"frost": ["FROST", "Cold and control", Color(0.6, 0.85, 1)],
	"volt": ["VOLT", "Lightning and tricks", Color(0.7, 0.4, 1)],
	"iron": ["IRON", "Weight and armour", Color(0.6, 0.6, 0.62)],
}
## The sigils that can be etched, by the flag that remembers which one is on.
const SIGILS := {
	"etch_purge": ["PURGE SIGIL", "Hits burn corrupt Flux"],
	"etch_ward": ["WARD SIGIL", "Drones lose track of you faster"],
}
## How fast the heat rises while the button is held, as a share of the bar per second.
const HEAT_SPEED := 0.4
const BAND_WIDTH := 0.1

var part_id := ""
var element := ""
var heat := 0.0
var heating := false
var band_start := 0.0
var bar: ProgressBar
var band: ColorRect
var status: Label


func _ready() -> void:
	super()
	show_parts()


## Opens the Crucible over the given scene, and walks through the first infusion with Kestrel.
static func open_over(parent: Node) -> CrucibleCard:
	var card := CrucibleCard.new()
	parent.add_child(card)
	if not Game.has_flag("crucible_tutorial"):
		Messages.say("KESTREL: Start with the frame. Pick it.")
	return card


func clear_rows() -> void:
	for child in rows.get_children():
		child.queue_free()


func show_parts() -> void:
	clear_rows()
	add_text("THE CRUCIBLE", 34, Color(1, 0.75, 0.3))
	add_text("Pick a part to infuse.", 20)
	var any := false
	for id: String in RECIPES:
		if Game.owned_parts.has(id):
			add_button(Game.get_part(id).display_name, pick_part.bind(id))
			any = true
	if not any:
		add_text("None of your parts will take an element yet.", 18, Color(1, 1, 1, 0.6))
	# Etching comes after the Sealed Forge, with the first sigil.
	if Game.owned_parts.has("purge_sigil"):
		add_button("Etch a sigil onto the suit armour", show_etching)
	add_text("Esc to leave.", 16, Color(1, 1, 1, 0.5))


## A sigil tells the armour's metal what to do. The suit holds one at a time.
func show_etching() -> void:
	clear_rows()
	add_text("SIGIL ETCHING", 34, Color(1, 0.75, 0.3))
	add_text("Suit armour holds one sigil.", 20)
	for flag: String in SIGILS:
		var fitted := "  ·  ETCHED" if Game.has_flag(flag) else ""
		add_button("%s  ·  %s%s" % [SIGILS[flag][0], SIGILS[flag][1], fitted], etch.bind(flag))
	add_button("Back", show_parts)
	if not Game.has_flag("etch_purge") and not Game.has_flag("etch_ward"):
		Messages.say("MARR: The Crucible puts an element into metal. A sigil tells that metal what to do with it. One sigil per part. Choose well.")
		Messages.say("KESTREL: Purge on your armour means every hit burns corrupt Flux. Ward makes drones lose you faster.")


func etch(flag: String) -> void:
	for other: String in SIGILS:
		Game.flags.erase(other)
	Game.set_flag(flag)
	Sound.play("pickup", -4.0)
	show_etching()


func pick_part(id: String) -> void:
	part_id = id
	clear_rows()
	add_text(Game.get_part(id).display_name.to_upper(), 30, Color(1, 0.75, 0.3))
	add_text("Pick an element.", 20)
	for element_id: String in ELEMENTS:
		var info: Array = ELEMENTS[element_id]
		var button := add_button("%s  ·  %s" % [info[0], info[1]], pick_element.bind(element_id))
		button.add_theme_color_override("font_color", info[2])
		button.disabled = not RECIPES[id].has(element_id)
	if not Game.has_flag("crucible_tutorial"):
		Messages.say("KESTREL: Ember. The orange one. Speed and heat.")


func pick_element(element_id: String) -> void:
	element = element_id
	heat = 0.0
	band_start = randf_range(0.55, 0.8)
	clear_rows()
	add_text("%s + %s" % [Game.get_part(part_id).display_name.to_upper(), ELEMENTS[element_id][0]], 28, ELEMENTS[element_id][2])
	add_text("Hold the left mouse button to heat. Let go in the cyan band.", 20)
	bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(560, 36)
	bar.max_value = 1.0
	bar.show_percentage = false
	rows.add_child(bar)
	band = ColorRect.new()
	band.color = Color(0, 0.9, 1, 0.45)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(band)
	band.position = Vector2(band_start * 560, 0)
	band.size = Vector2(BAND_WIDTH * 560, 36)
	status = add_text("", 20, Color(1, 1, 1, 0.8))
	if not Game.has_flag("crucible_tutorial"):
		Messages.say("KESTREL: Watch the bar. Let go when it's in the cyan. Too hot cracks it. Too cold and nothing happens.")


func add_button(label: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.add_theme_font_size_override("font_size", 22)
	button.custom_minimum_size = Vector2(560, 52)
	button.pressed.connect(action)
	rows.add_child(button)
	if rows.get_children().filter(func(child: Node) -> bool: return child is Button).size() == 1:
		button.grab_focus.call_deferred()
	return button


func _process(delta: float) -> void:
	super(delta)
	if not heating:
		return
	heat += HEAT_SPEED * delta
	bar.value = heat
	if heat >= 1.0:
		finish_heating()


func _input(event: InputEvent) -> void:
	if opened_time < 0.3:
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()
	elif bar != null and is_instance_valid(bar) and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		if event.pressed and heat == 0.0:
			heating = true
		elif not event.pressed and heating:
			finish_heating()


func finish_heating() -> void:
	heating = false
	var result: String = RECIPES[part_id][element]
	if heat < band_start:
		status.text = "Too cold. Nothing happened. Try again."
		heat = 0.0
		bar.value = 0.0
	elif heat <= band_start + BAND_WIDTH:
		infuse(result)
	elif not Game.has_flag("crucible_tutorial"):
		Messages.say("KESTREL: I caught it. Try again. Slower this time.")
		status.text = "Too hot. Kestrel caught it before it cracked."
		heat = 0.0
		bar.value = 0.0
	else:
		Game.take_part(part_id)
		status.text = "Too hot. The part cracked."
		Messages.say("KESTREL: ...That's scrap now. Every gift costs something, Marr said. That one cost a frame.")
		bar = null
		add_button("Leave", close)


func infuse(result: String) -> void:
	var was_fitted: bool = Game.equipped.values().has(part_id)
	Game.take_part(part_id)
	Game.give_part(result)
	var part := Game.get_part(result)
	if was_fitted:
		Game.equip_part(part)
	Game.set_flag("crucible_tutorial")
	Sound.play("pickup", -4.0)
	bar = null
	clear_rows()
	add_text(part.display_name.to_upper(), 32, Color(0, 0.9, 1))
	add_text(part.description, 20)
	add_text(part.flavour, 18, Color(1, 1, 1, 0.6))
	add_button("Done", close)
	if result == "ember_titanium_frame":
		Messages.say("KESTREL: Ember Titanium Frame. Faster boost, gets hot faster. Every element is a trade.")


func close() -> void:
	dismiss()
