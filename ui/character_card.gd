class_name CharacterCard
extends PauseCard
## Introduces a character the first time they appear: a portrait, who they are,
## what they want and what they are to Jax. The cards are written in the script doc
## and collected into story/characters.json by tools/build_characters.py.

## Character scenes used for portraits, by card name. Cards without one show an initial.
const PORTRAITS := {
	"JAX VARELA": "res://characters/jax.tscn",
	"ROOK": "res://characters/rook.tscn",
	"DR. ILSE MARR": "res://characters/marr.tscn",
	"NOVA": "res://characters/nova.tscn",
	"CORSO VEY": "res://characters/vey.tscn",
	"HEX": "res://characters/hex.tscn",
	"PIP": "res://characters/pip.tscn",
	"VESNA KADE": "res://characters/kade.tscn",
	"DEX VARGA": "res://characters/dex.tscn",
	"SGT. TAMSIN HOLLOWAY": "res://characters/holloway.tscn",
	"ADRIAN SOLENNE": "res://characters/solenne.tscn",
	"MOXIE CALDER": "res://characters/moxie.tscn",
	"BROTHER AUREL": "res://characters/aurel.tscn",
}
const CARD_COLOR := Color(0, 0.9, 1)

static var all_cards := {}


static func load_cards() -> Dictionary:
	if all_cards.is_empty():
		all_cards = StoryData.load_file("characters.json")
	return all_cards


static func has_card(card_name: String) -> bool:
	return load_cards().has(card_name)


## Shows the card for `card_name` the first time only. Returns null if there is
## no such card or it was already seen; otherwise await `closed` on the result.
static func show_once(parent: Node, card_name: String) -> CharacterCard:
	var game := parent.get_node("/root/Game")
	var flag := "card_" + card_name
	if not has_card(card_name) or game.has_flag(flag):
		return null
	game.set_flag(flag)
	var card := CharacterCard.new()
	card.fill(load_cards()[card_name])
	parent.add_child(card)
	return card


func fill(info: Dictionary) -> void:
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 32)
	rows.add_child(columns)
	columns.add_child(make_portrait(info.name))

	var text := VBoxContainer.new()
	text.custom_minimum_size.x = 560
	text.add_theme_constant_override("separation", 14)
	columns.add_child(text)
	rows = text
	add_text(info.name, 40, CARD_COLOR)
	add_text(info.get("details", ""), 20, Color(1, 0.75, 0.3))
	var underline := ColorRect.new()
	underline.color = CARD_COLOR
	underline.custom_minimum_size = Vector2(0, 3)
	rows.add_child(underline)
	for field: Array in [["who", "WHO"], ["wants", "WANTS"], ["to_jax", "TO JAX"]]:
		if info.has(field[0]):
			add_text(field[1], 18, CARD_COLOR)
			add_text(info[field[0]], 24)
	add_continue_hint()


## A lit close-up of the character's model, or their initial if they have none.
func make_portrait(card_name: String) -> Control:
	if not PORTRAITS.has(card_name):
		var initial := Label.new()
		initial.text = card_name.substr(0, 1)
		initial.custom_minimum_size = Vector2(260, 320)
		initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		initial.add_theme_font_size_override("font_size", 160)
		initial.add_theme_color_override("font_color", CARD_COLOR)
		return initial
	var view := SubViewportContainer.new()
	view.stretch = true
	view.custom_minimum_size = Vector2(260, 320)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	view.add_child(viewport)
	var person: Node3D = load(PORTRAITS[card_name]).instantiate()
	# The game is paused under the card, but the portrait should still breathe.
	person.process_mode = Node.PROCESS_MODE_ALWAYS
	viewport.add_child(person)
	# People face -Z, so the camera stands in front of them on that side.
	var camera := Camera3D.new()
	camera.fov = 30.0
	viewport.add_child(camera)
	camera.look_at_from_position(Vector3(0.15, 1.6, -1.9), Vector3(0, 1.45, 0))
	var key_light := DirectionalLight3D.new()
	viewport.add_child(key_light)
	key_light.look_at_from_position(Vector3(1, 2, -2), Vector3(0, 1.4, 0))
	var rim := OmniLight3D.new()
	rim.light_color = CARD_COLOR
	rim.light_energy = 2.0
	rim.position = Vector3(-0.8, 1.8, 0.8)
	viewport.add_child(rim)
	return view
