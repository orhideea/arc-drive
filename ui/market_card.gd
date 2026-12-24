extends PauseCard
## The black market stall in the Lantern Market: suit, drone and car parts that no garage
## sells, for credits. BACK or Esc leaves.

const RigStats := preload("res://garage/rig_stats.gd")
## Car parts only this stall sells. The suit and drone stock are the parts marked "market".
const CAR_PARTS := ["rail_skimmer", "phantom_cell", "retrieval_drive"]

var credits_line: Label
var list := GridContainer.new()


static func open_over(parent: Node) -> PauseCard:
	var card: PauseCard = load("res://ui/market_card.gd").new()
	parent.add_child(card)
	return card


func _ready() -> void:
	super()
	rows.add_theme_constant_override("separation", 8)
	add_text("SPARROW'S STALL", 32, Color(1, 0.3, 0.65))
	add_text("\"Fell off a Helix truck, all of it. Don't ask which truck.\"", 17, Color(1, 1, 1, 0.75))
	credits_line = add_text("", 20, Color(1, 0.75, 0.25))
	list.columns = 2
	list.add_theme_constant_override("h_separation", 8)
	list.add_theme_constant_override("v_separation", 8)
	rows.add_child(list)
	var back := Button.new()
	back.text = "← BACK"
	back.pressed.connect(dismiss)
	rows.add_child(back)
	refresh()
	back.grab_focus()


## Every part on sale, as [id, name, what it is, price, owned].
func stock() -> Array:
	var game := get_node("/root/Game")
	var items := []
	for id: String in RigStats.PARTS:
		var part: Dictionary = RigStats.PARTS[id]
		if part.get("market", false):
			var kind := "Suit" if part.slot in RigStats.SLOTS.suit else "Drone"
			items.append([id, part.name, "%s %s. %s" % [kind, part.slot, part.text], part.price, game.owns_rig_part(id)])
	for id: String in CAR_PARTS:
		var part: Part = game.get_part(id)
		var kind := "Bike drive" if part.slot == "bike_drive" else "Car " + part.slot
		items.append([id, part.display_name, "%s. %s" % [kind, part.description], part.price, game.owned_parts.has(id)])
	return items


func refresh() -> void:
	var game := get_node("/root/Game")
	credits_line.text = "%d CREDITS" % game.credits
	for child in list.get_children():
		child.queue_free()
	for item: Array in stock():
		var button := Button.new()
		button.add_theme_font_size_override("font_size", 16)
		button.custom_minimum_size = Vector2(480, 76)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.text = "%s   ·   %s\n%s" % [item[1], "SOLD TO YOU" if item[4] else "%d cr" % item[3], item[2]]
		button.disabled = item[4] or game.credits < item[3]
		button.pressed.connect(buy.bind(item[0]))
		list.add_child(button)


## Sells a part. Suit and drone parts are fitted in the garage.
func buy(id: String) -> void:
	var game := get_node("/root/Game")
	var bought: bool = game.buy_rig_part(id) if RigStats.PARTS.has(id) else game.buy_part(game.get_part(id))
	if bought:
		Sound.play("item_use", -6.0)
		refresh()


# Buttons are clicked, so a click elsewhere doesn't close the stall. Esc backs out.
func _input(event: InputEvent) -> void:
	if opened_time > 0.3 and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		dismiss()
