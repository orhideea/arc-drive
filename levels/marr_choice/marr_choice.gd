extends Node3D
## Act 4, Mission 4, "Ilse": Jax and Marr either side of the old Overclock rack, straight
## after the cutscene. Kestrel lays out what each choice costs, then the choice card:
## Convince (Marr gives up the Tower codes), Stop, or Expose. Without the codes, the
## Tower is a fight from the atrium up.

const MARR := preload("res://characters/marr.tscn")
const JAX := preload("res://characters/jax.tscn")
const KESTREL_LINES := [
	"KESTREL: Three ways this goes.",
	"KESTREL: You can try to bring her with us. She knows Overclock better than anyone, and she has the Tower codes.",
	"KESTREL: You can stop her here, so she can't touch it again, but we go up the Tower the hard way.",
	"KESTREL: Or you call Holloway, and she answers for what she did. But Aegis is half-puppet tonight, and I can't promise where she ends up.",
	"KESTREL: I'm not choosing for you. I just want you to know what each one costs.",
]
const OPTIONS := {
	"convince": {
		"sets": ["marr_convinced"],
		"lines": [
			"JAX: If it's sick, help me find the cure. The real one. Not my spine.",
			"MARR: ...It may not want to be cured.",
			"JAX: Then help me make it.",
			"Marr writes on the back of the old photo: a service-lift code, and a list of names. Overclock's first architecture.",
			"MARR: The service lift at the back of the atrium. They never changed my codes. Nobody at Helix ever changes anything.",
		],
	},
	"stop": {
		"sets": ["marr_stopped", "tower_by_force"],
		"lines": [
			"JAX: You're done, Ilse. You don't touch it again.",
			"Marr reaches for the old rack. Jax gets there first and tears its link out. The status light dies.",
			"MARR: ...Then go the hard way. They'll be waiting in the atrium.",
		],
	},
	"expose": {
		"sets": ["marr_exposed", "tower_by_force"],
		"lines": [
			"JAX: Holloway. Old Helix lab, Pier Four.",
			"HOLLOWAY: Marr? Your Marr?",
			"JAX: Not any more.",
			"MARR: Aegis is half-puppet, Jax. You know that.",
			"JAX: Then you'd better hope you get the other half.",
		],
	},
}


func _ready() -> void:
	add_child(Place.make_set("old_lab"))
	# In front of the rack, so it frames them instead of hiding them.
	add_person(MARR, Vector3(-1.0, 0, -0.6), Vector3(1.2, 0, 0), "Idle_FoldArms")
	add_person(JAX, Vector3(1.2, 0, 0), Vector3(-1.0, 0, -0.6), "Idle")
	$Camera.look_at_from_position(Vector3(1.0, 1.7, 3.2), Vector3(0, 1.2, -0.8))
	# A soft work lamp on their faces.
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.3, 2.6, 1.6)
	lamp.light_color = Color(0.85, 0.9, 1)
	lamp.light_energy = 1.4
	lamp.omni_range = 6.0
	add_child(lamp)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Messages.play_conversation(KESTREL_LINES)
	await Messages.conversation_finished
	choose()


func add_person(scene: PackedScene, at: Vector3, look_at_point: Vector3, pose: String) -> void:
	var person: Person = scene.instantiate()
	person.idle_animation = pose
	add_child(person)
	person.position = at
	person.basis = Basis.looking_at(look_at_point - at)


func choose() -> void:
	var card := ChoiceCard.new()
	card.add_text("DR. ILSE MARR", 34, Color(0.2, 0.9, 1))
	card.add_choice("convince", "CONVINCE", true, "She gives you the Tower codes. She stays with you.")
	card.add_choice("stop", "STOP", true, "She never touches it again. No codes: the Tower the hard way.")
	card.add_choice("expose", "EXPOSE", true, "Call Holloway. No codes, and Aegis is half-puppet tonight.")
	add_child(card)
	var picked: String = await card.chosen
	if picked == "":
		choose()
		return
	var option: Dictionary = OPTIONS[picked]
	Messages.play_conversation(option.lines)
	await Messages.conversation_finished
	for flag: String in option.sets:
		Game.set_flag(flag)
	Game.complete_step()
