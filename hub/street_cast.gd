extends Node3D
## People standing about on Kettle Street for part of the story, with something to say.


func add_person(who: String, at: Vector3, yaw: float) -> Person:
	var person: Person = load("res://characters/%s.tscn" % who).instantiate()
	person.position = at
	person.rotation.y = yaw
	add_child(person)
	return person


func add_talk(at: Vector3, prompt: String, lines: Array) -> Interactable:
	var spot := Interactable.new()
	spot.prompt = prompt
	spot.collision_layer = 8
	spot.collision_mask = 0
	spot.monitoring = false
	spot.first_look = PackedStringArray(lines)
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = 1.0
	spot.add_child(shape)
	spot.position = at + Vector3(0, 1, 0)
	add_child(spot)
	return spot
