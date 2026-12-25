extends Node3D
## The customers' side of a noodle counter: bar stools, a foot rail, people eating and their
## bowls. Its origin is on the floor at the counter's front face, with the customers on +Z.

const PROPS := preload("res://cutscene/cutscene_props.gd")
const PersonScript := preload("res://characters/person.gd")
const SEAT_HEIGHT := 0.66
## A sitting person's feet, and the foot rail under them, this high off the floor.
const FOOT_HEIGHT := 0.2
const STOOL_Z := 0.6
## A sitting person's hips are this far behind their origin.
const HIPS_BACK := 0.33
const STOOL_COLOR := Color(0.75, 0.3, 0.2)
const RAIL_COLOR := Color(0.2, 0.2, 0.22)
const BOWL_COLOR := Color(0.85, 0.82, 0.75)

var counter_height := 1.1


## Where someone's origin goes to sit on the stool at `x`, in this node's space.
static func seat_position(x: float) -> Vector3:
	return Vector3(x, FOOT_HEIGHT, STOOL_Z - HIPS_BACK)


## A stool at each x, and a rail along the counter for the sitters' feet.
func add_stools(stools: Array) -> void:
	for x: float in stools:
		var stool := Furniture.make("stoolBar", SEAT_HEIGHT, STOOL_COLOR)
		stool.position = Vector3(x, 0, STOOL_Z)
		add_child(stool)
	var length: float = stools.max() - stools.min() + 0.8
	PROPS.add_box(self, Vector3(length, 0.05, 0.14), Vector3((stools.max() + stools.min()) / 2.0, FOOT_HEIGHT - 0.025, 0.1), RAIL_COLOR)


## Someone from characters/ on the stool at `x`, eating from a bowl.
func add_diner(scene: String, x: float, changes := {}) -> void:
	var person: PersonScript = load("res://characters/%s.tscn" % scene).instantiate()
	for property: String in changes:
		person.set(property, changes[property])
	person.bring_chair = false
	person.idle_animation = "Sitting_Talking"
	person.position = seat_position(x)
	add_child(person)
	add_chopsticks(person)
	add_bowl(x)


## A steaming bowl of noodles on the counter in front of the stool at `x`.
func add_bowl(x: float) -> void:
	var at := Vector3(x, counter_height + 0.05, -0.2)
	PROPS.add_cone(self, 0.07, 0.13, 0.1, at, BOWL_COLOR)
	PROPS.add_cylinder(self, 0.115, 0.01, at + Vector3(0, 0.05, 0), Color(0.75, 0.5, 0.2))
	for side: float in [-0.02, 0.02]:
		var stick := PROPS.add_box(self, Vector3(0.008, 0.008, 0.3), at + Vector3(0.05 + side, 0.09, 0.05), Color(0.45, 0.25, 0.1))
		stick.rotation.x = -0.35
	PROPS.add_puffs(self, at + Vector3(0, 0.1, 0), Vector3(0.1, 0.02, 0.1), 8, PROPS.puff(Color.WHITE, 0.3), 0.14, 0.22, 1.8,
			Color(1, 1, 1, 0.25))


func add_chopsticks(person: PersonScript) -> void:
	for side: float in [-0.012, 0.012]:
		person.attach("hand_r", person.box(Vector3(0.008, 0.008, 0.24)), Color(0.45, 0.25, 0.1), Vector3(-0.8, 1.41 + side, 0.0))
