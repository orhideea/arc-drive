extends Node3D
## Walks a person back and forth along the X axis, turning at each end.
## Used for pedestrians on the sidewalks.

@export var distance := 20.0
@export var speed := 1.4

var start_x := 0.0
var direction := 1.0

@onready var person: Person = get_child(0)


func _ready() -> void:
	start_x = position.x
	person.rotation.y = -PI / 2


func _process(delta: float) -> void:
	# Stop and wait rather than walk into the player.
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player:
		var to_player := player.global_position - global_position
		if absf(to_player.z) < 1.0 and to_player.x * direction > 0.0 and absf(to_player.x) < 1.6:
			person.animate(0.0, true, delta)
			return
	position.x += direction * speed * delta
	if absf(position.x - start_x) > distance:
		position.x = start_x + signf(position.x - start_x) * distance
		direction = -direction
	# The person faces -Z, so turn them to face along +X or -X.
	person.rotation.y = -PI / 2 if direction > 0.0 else PI / 2
	person.animate(speed, true, delta)
