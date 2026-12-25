extends "res://hub/street_cast.gd"
## Act 1's neighbours: Auntie Shu at her stall, two kids, a delivery rider and, once the
## Qualifier is run, a Warden watching the station.

const STEPS := ["new_core", "qualifier", "mark_one", "grand_prix"]


func _ready() -> void:
	var raced: bool = Game.current_step().get("id") in ["mark_one", "grand_prix"]
	var shu := "AUNTIE SHU: You look like you haven't slept since Tuesday. Sit down and eat something, and then you can go and break whatever you like."
	if raced:
		shu = "AUNTIE SHU: The whole street watched you race on my little TV. I charged them all for the noodles, of course."
	add_talk(Vector3(-15.2, 0.15, 16.5), "Talk to Auntie Shu", [shu])

	for child: Person in [add_person("child_boy", Vector3(8, 0.15, 10), PI / 2),
			add_person("child_girl", Vector3(9.4, 0.15, 10), -PI / 2)]:
		child.scale = Vector3.ONE * 0.6
	add_talk(Vector3(8.7, 0.15, 10), "Talk to the kids", [
			"KID 1: Are you the one with the blue car?", "KID 2: It's not blue, it's cyan. Everybody knows that."])

	add_person("diner_courier", Vector3(44, 0.15, -2.4), PI)
	add_talk(Vector3(44, 0.15, -1.6), "Ask the delivery rider about the bike", [
			"DELIVERY RIDER: My bike just died on the overpass this morning. Brand new Helix cell, and it simply stopped. Then it started again, like it had changed its mind."])

	if raced:
		add_person("warden_white", Vector3(50, 0.15, -2.8), PI)
		add_talk(Vector3(50, 0.15, -1.8), "Talk to the Warden", ["WARDEN: Good evening. Please continue moving along."])
