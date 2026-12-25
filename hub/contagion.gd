extends "res://hub/street_cast.gd"
## Wave 3 on Kettle Street: people with Helix implants stand still, looking up, and speak
## with one voice. Auntie Shu hides behind her counter until her husband is cured.

const STEPS := ["to_mercy", "to_old_lab", "the_climb"]
## Where the puppets stand. They all face east, towards the sealed ladder.
const PUPPETS: Array[Vector3] = [
	Vector3(-24, 0.15, 1), Vector3(-9, 0.15, 4), Vector3(2, 0.15, 8), Vector3(14, 0.15, 2),
	Vector3(19, 0.15, 11), Vector3(30, 0.15, 6), Vector3(33, 0.15, 12), Vector3(41, 0.15, 3),
]
const PUPPET_LINES := ["PUPPETS: Good evening, Jax. We are going to the Tower. You can come."]
const HUSBAND_SPOT := Vector3(-24, 0.15, 14)
## Where Auntie Shu stands behind her counter.
const SHU_SPOT := Vector3(-15.2, 0.15, 18.5)


func _ready() -> void:
	get_parent().get_node("Pedestrians").hide()
	get_parent().get_node("Pedestrians").process_mode = Node.PROCESS_MODE_DISABLED
	for spot in PUPPETS:
		add_person("puppet", spot, -PI / 2)
		add_talk(spot, "Walk up to the puppet", PUPPET_LINES)

	if Game.has_flag("cured_shu_husband"):
		add_person("neighbor_man", SHU_SPOT + Vector3(-2.0, 0, 0), 0.0)
		add_talk(SHU_SPOT + Vector3(0.5, 0, -2), "Talk to Auntie Shu", [
				"AUNTIE SHU: He's sitting down. He's complaining about the knee. I have never been so happy to hear it."])
		return
	add_talk(SHU_SPOT + Vector3(0, 0, -2), "Talk to Auntie Shu", [
			"AUNTIE SHU: My husband has a Helix knee. He just walked away from me, Jax.",
			"AUNTIE SHU: He has a bad knee. He doesn't walk anywhere."])
	var husband := add_person("neighbor_man", HUSBAND_SPOT, -PI / 2)
	# The Mercy Pulse that cures him comes from the first mission.
	if Game.current_step().get("id") != "to_mercy":
		var cure := add_talk(HUSBAND_SPOT, "Cure Auntie Shu's husband", [])
		cure.interacted.connect(cure_husband.bind(husband, cure))


func cure_husband(husband: Person, spot: Interactable) -> void:
	spot.queue_free()
	Game.set_flag("cured_shu_husband")
	Game.give_part("ember_core")
	husband.position = SHU_SPOT + Vector3(-2.0, 0, 0)
	husband.rotation.y = 0.0
	Messages.play_conversation([
			"Jax holds the Mercy Pulse to the knee. The red-magenta light goes blue, then out.",
			"AUNTIE SHU: Sit. SIT. Forty years, and you choose tonight to go for a walk.",
			"AUNTIE SHU: Take this. My nephew left it under the counter. It runs hot, so it must be yours.",
			"KESTREL: That's an Ember Core. It's on your parts list now."])

