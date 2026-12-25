extends "res://levels/puppet_fight/puppet_fight.gd"
## Act 4, Mission 2, "Lights Out": Kestrel's infection map. Kettle, the Circuit and the
## Underground are going red. Each visit the player picks a district on the map, restarts
## its firewall terminal, then cures or clears its puppets and breaks its fused machine.
## The district blinking on the map is spreading fastest: pick another one first and it
## spreads once, which only adds one more district to clear.
## The story step's "clear" says how many cleared districts end this part of the mission.

const TERMINAL := preload("res://hub/terminal.tscn")
## Where each district sits on the drawn map, as a share of the screen.
const MAP_SPOTS := {
	"kettle": Vector2(0.5, 0.56),
	"circuit": Vector2(0.24, 0.36),
	"sky_lanes": Vector2(0.46, 0.14),
	"underground": Vector2(0.76, 0.38),
}
const MAP_LINKS := [["kettle", "circuit"], ["circuit", "sky_lanes"], ["kettle", "underground"], ["sky_lanes", "underground"]]
const DISTRICTS := {
	"circuit": {"name": "THE CIRCUIT", "stage": "circuit_streets", "spreads_to": "sky_lanes",
			"ally": "KADE: Shortcut's on the house, sweetheart. Just this once."},
	"underground": {"name": "THE UNDERGROUND", "stage": "pit_underground", "spreads_to": "",
			"ally": "MOXIE: Nobody hijacks my Pit twice!"},
	"kettle": {"name": "KETTLE", "stage": "street", "spreads_to": "",
			"ally": "HOLLOWAY: Aegis is half-puppet, Kettle. The other half's with me."},
	"sky_lanes": {"name": "THE SKY LANES", "stage": "sky_bridge", "spreads_to": "",
			"ally": "NOVA: I'm up here with Dex. We'll keep the bridges clear."},
}
## The districts going red when the mission starts, the one spreading fastest first.
const FIRST_RED := ["circuit", "underground", "kettle"]
## Where Jax starts on Kettle Street. The other districts use their place's spawn point.
const STREET_START := Vector3(8, 0.4, 8)
const MAP_LINES := [
	"KESTREL: This is Neon Harbor. Red means Overclock owns it. Kettle, the Circuit and the Underground are going red right now.",
	"KESTREL: If a district stays red too long, the one next to it turns too.",
	"JAX: So we go fast.",
	"KESTREL: We go in order. The one that's spreading fastest blinks. Start there. Press [M] whenever you want this map.",
]
const SQUAD_LINES := [
	"KESTREL: Squad, say hello. ...They're shy. Jax, they listen to you.",
	"KESTREL: Press [1] and they follow you. [2] and they hold where you're standing. [3] and they attack whatever you're looking at.",
	"KESTREL: They can stun puppets and shield people. They can't cure. That's still you.",
]

var district := ""
## "map", "terminal", "fight" or "done".
var stage := "map"
var terminal: Control
var terminal_spot := Vector3.ZERO
var backdrop: CanvasLayer


func _ready() -> void:
	squad_on = Game.has_flag("has_squad")
	backdrop = CanvasLayer.new()
	var dark := ColorRect.new()
	dark.color = Color(0.02, 0.03, 0.06)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.add_child(dark)
	var map := Control.new()
	map.theme = PauseCard.THEME
	map.set_anchors_preset(Control.PRESET_FULL_RECT)
	map.draw.connect(draw_infection_map.bind(map))
	backdrop.add_child(map)
	add_child(backdrop)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await get_tree().process_frame
	if not Game.has_flag("seen_infection_map"):
		Game.set_flag("seen_infection_map")
		Messages.play_conversation(MAP_LINES)
		await Messages.conversation_finished
	show_map()


## Kestrel's map behind the briefing: the districts and the roads between them, red where
## Overclock has them and cyan where it doesn't.
func draw_infection_map(map: Control) -> void:
	var size := map.size
	for i in range(1, 20):
		var x := size.x * i / 20.0
		map.draw_line(Vector2(x, 0), Vector2(x, size.y), Color(0.2, 0.5, 0.7, 0.12), 1.0)
	for i in range(1, 12):
		var y := size.y * i / 12.0
		map.draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.2, 0.5, 0.7, 0.12), 1.0)
	for link: Array in MAP_LINKS:
		map.draw_line(MAP_SPOTS[link[0]] * size, MAP_SPOTS[link[1]] * size, Color(0.4, 0.6, 0.75, 0.5), 3.0, true)
	var font := map.get_theme_default_font()
	var red := red_districts()
	for id: String in MAP_SPOTS:
		var at: Vector2 = MAP_SPOTS[id] * size
		var color := Color(1, 0.15, 0.4) if red.has(id) else CYAN
		map.draw_circle(at, 58.0, Color(color, 0.15))
		map.draw_circle(at, 34.0, Color(color, 0.35))
		map.draw_arc(at, 46.0, 0.0, TAU, 48, color, 2.5, true)
		map.draw_circle(at, 9.0, color)
		map.draw_string(font, at + Vector2(-150, -68), DISTRICTS[id].name, HORIZONTAL_ALIGNMENT_CENTER, 300, 24, Color.WHITE)


## The districts still red: the first three, plus any that have spread, minus any cleared.
func red_districts() -> Array:
	var red := FIRST_RED.duplicate()
	for id: String in DISTRICTS:
		if Game.has_flag("spread_" + id):
			red.append(id)
	return red.filter(func(id: String) -> bool: return not Game.has_flag("cleared_" + id))


func cleared_count() -> int:
	return DISTRICTS.keys().filter(func(id: String) -> bool: return Game.has_flag("cleared_" + id)).size()


func show_map() -> void:
	var red := red_districts()
	var card := ChoiceCard.new()
	card.add_text("INFECTION MAP", 34, Color(1, 0.2, 0.5))
	card.add_text("Red districts are spreading. Clear one before its neighbours turn.", 18)
	for id: String in red:
		var note := "BLINKING  ·  spreading fastest" if id == red[0] else ""
		card.add_choice(id, DISTRICTS[id].name, true, note)
	add_child(card)
	var picked: String = await card.chosen
	if picked == "":
		await get_tree().create_timer(0.5).timeout
		show_map()
		return
	spread_if_left(red[0], picked)
	start_district(picked)


## Leaving the blinking district for another lets it spread into its neighbour, once.
func spread_if_left(blinking: String, picked: String) -> void:
	var neighbour: String = DISTRICTS[blinking].spreads_to
	if picked == blinking or neighbour == "" or Game.has_flag("spread_" + neighbour):
		return
	Game.set_flag("spread_" + neighbour)
	Messages.say("KESTREL: Circuit just spread into the Sky Lanes. It's okay. We'll get it back. But faster next time.")


func start_district(id: String) -> void:
	district = id
	backdrop.queue_free()
	if not Game.has_flag("has_squad"):
		Game.set_flag("has_squad")
		squad_on = true
	var info: Dictionary = DISTRICTS[id]
	var start := STREET_START
	var facing := PI / 2.0
	if info.stage != "street":
		var place: Dictionary = Place.load_places()[info.stage]
		start = Place.to_vector(place.spawn) + Vector3(0, 0.3, 0)
		facing = deg_to_rad(place.get("facing", 0.0))
	set_up(info.stage, start, facing)
	hud.show_message("%s\nRestart the firewall. Clear the street." % info.name, 4.0)
	if not Game.has_flag("seen_squad_drill"):
		Game.set_flag("seen_squad_drill")
		Messages.play_conversation(SQUAD_LINES)
		Messages.show_tip("squad", "SQUAD. [1] Follow  ·  [2] Hold here  ·  [3] Attack my target.")
	var forward := Vector3(-sin(facing), 0, -cos(facing))
	terminal_spot = start + forward * 3.0
	add_terminal_box(terminal_spot)
	if Game.has_flag("firewall_%s_done" % id):
		start_fight()
	else:
		stage = "terminal"
		hud.show_objective("Restart the firewall terminal")


## A glowing box for the firewall terminal, so the player can see where to go.
func add_terminal_box(at: Vector3) -> void:
	var box := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = Vector3(0.6, 1.3, 0.4)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.05, 0.08, 0.1)
	glow.emission_enabled = true
	glow.emission = CYAN
	glow.emission_energy_multiplier = 0.8
	shape.material = glow
	box.mesh = shape
	add_child(box)
	box.global_position = Vector3(at.x, 0.65, at.z)


func open_terminal() -> void:
	Messages.show_prompt("")
	player.can_move = false
	if terminal == null:
		var layer := CanvasLayer.new()
		add_child(layer)
		terminal = TERMINAL.instantiate()
		terminal.puzzle_id = "firewall_" + district
		terminal.closed.connect(_on_terminal_closed)
		layer.add_child(terminal)
	terminal.open()


func _on_terminal_closed() -> void:
	player.can_move = true
	if Game.has_flag("firewall_%s_done" % district):
		start_fight()
	else:
		Messages.say("KESTREL: We need that firewall back up first. The terminal's right there.")


## Puppets and one fused machine come up the street once the firewall is back.
func start_fight() -> void:
	stage = "fight"
	hud.show_objective("Cure or clear the puppets. Break the fused machine")
	Messages.say(DISTRICTS[district].ally)
	var facing: float = player.rotation.y
	var forward := Vector3(-sin(facing), 0, -cos(facing))
	var right := Vector3(cos(facing), 0, -sin(facing))
	var front := player.global_position + forward * 10.0
	for offset: float in [-4.0, -2.0, 0.0, 2.0, 4.0]:
		spawn("puppet", front + right * offset + Vector3(0, 0.3, 0))
	spawn("fused", front + forward * 4.0 + Vector3(0, 0.3, 0))


func wave_cleared() -> void:
	if stage != "fight":
		return
	stage = "done"
	Game.set_flag("cleared_" + district)
	var left := red_districts().size()
	var text := "%s is back on its own lights." % DISTRICTS[district].name.capitalize()
	if left > 0:
		text += " %d district%s still red." % [left, "" if left == 1 else "s"]
	win("DISTRICT RESTORED", text)


func _on_continue_pressed() -> void:
	if red_districts().is_empty() or cleared_count() >= Game.current_step().get("clear", 99):
		Game.complete_step()
	else:
		get_tree().reload_current_scene()


func _process(delta: float) -> void:
	if player == null:
		return
	super(delta)
	if stage != "terminal" or not player.can_move:
		return
	var near := player.global_position.distance_to(terminal_spot) < 2.2
	Messages.show_prompt("[E]  Restart the firewall terminal" if near else "")
	if near and Input.is_action_just_pressed("interact"):
		open_terminal()


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_M and stage != "map":
		show_map_card()


## [M] in a district: where things stand, without leaving.
func show_map_card() -> void:
	var card := PauseCard.new()
	card.add_text("INFECTION MAP", 34, Color(1, 0.2, 0.5))
	for id: String in DISTRICTS:
		if Game.has_flag("cleared_" + id):
			card.add_text("%s   ·   restored" % DISTRICTS[id].name, 22, CYAN)
		elif red_districts().has(id):
			card.add_text("%s   ·   red" % DISTRICTS[id].name, 22, Color(1, 0.3, 0.4))
	card.add_continue_hint()
	add_child(card)
