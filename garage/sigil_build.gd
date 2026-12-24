extends PauseCard
## Act 5's Build route: the car editor inside the Globe, with a Guild sigil slot on every
## part. Fit the Aether core, fill every slot, and the Globe can't draw the car. BUILD
## closes the card with `complete` true; Esc leaves it.

const SLOTS := ["core", "frame", "drive", "armor", "module"]
const SIGILS := ["", "purge", "ward"]
const RED := Color(1, 0.35, 0.35)

var complete := false
var aether := false
var sigils := {}
var core_button: Button
var sigil_buttons := {}
var reply: Label


static func open_over(parent: Node) -> PauseCard:
	var card: PauseCard = load("res://garage/sigil_build.gd").new()
	parent.add_child(card)
	return card


func _ready() -> void:
	super()
	rows.add_theme_constant_override("separation", 6)
	add_text("IMPOSSIBLE MACHINE", 30, Color(1, 0.75, 0.3))
	add_text("Fill every part with a Guild sigil and fit the Aether core. Then drive until the city can't keep up.", 17)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	rows.add_child(grid)
	for slot: String in SLOTS:
		var part: Part = Game.get_part(Game.equipped[slot])
		# Anything already etched at the Crucible comes with its sigil.
		sigils[slot] = Game.sigil_on(part.id)
		var name_button := make_button("%s  ·  %s" % [slot.to_upper(), part.display_name], 330)
		if slot == "core":
			core_button = name_button
			core_button.pressed.connect(swap_core)
		else:
			name_button.disabled = true
		grid.add_child(name_button)
		var button := make_button("", 230)
		button.pressed.connect(next_sigil.bind(slot))
		sigil_buttons[slot] = button
		grid.add_child(button)
		show_sigil(slot)
	reply = add_text("", 17, RED)
	var build := make_button("BUILD AND DRIVE", 560)
	build.pressed.connect(try_build)
	rows.add_child(build)
	core_button.grab_focus.call_deferred()


func make_button(label: String, width: float) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(width, 42)
	button.add_theme_font_size_override("font_size", 17)
	return button


func swap_core() -> void:
	aether = not aether
	core_button.text = "CORE  ·  AETHER CORE" if aether else "CORE  ·  " + Game.get_part(Game.equipped.core).display_name


func next_sigil(slot: String) -> void:
	sigils[slot] = SIGILS[(SIGILS.find(sigils[slot]) + 1) % SIGILS.size()]
	show_sigil(slot)


## A slot without a sigil is red.
func show_sigil(slot: String) -> void:
	var button: Button = sigil_buttons[slot]
	var empty: bool = sigils[slot] == ""
	button.text = "+ SIGIL" if empty else "%s SIGIL" % sigils[slot].to_upper()
	button.add_theme_color_override("font_color", RED if empty else Color(1, 0.75, 0.3))


## Overclock can draw anything it has seen before; Kestrel names what is still missing.
func try_build() -> void:
	var missing := SLOTS.filter(func(slot: String) -> bool: return sigils[slot] == "")
	if not aether and Game.equipped.core == "helix_cell":
		reply.text = "OVERCLOCK: Lovely choice. I can draw that all day.\nKESTREL: Of course it can. It made those. Press the core to swap it."
	elif not aether:
		reply.text = "OVERCLOCK: I know this car. I've watched it every night for a year.\nKESTREL: It knows your usual core. Press it to fit the Aether."
	elif not missing.is_empty():
		reply.text = "KESTREL: Still no sigil on the %s." % ", the ".join(missing)
	else:
		complete = true
		dismiss()


# Buttons are clicked, so a click elsewhere doesn't close the card. Esc backs out.
func _input(event: InputEvent) -> void:
	if opened_time > 0.3 and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		dismiss()
