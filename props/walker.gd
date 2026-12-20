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
	position.x += direction * speed * delta
	if absf(position.x - start_x) > distance:
		position.x = start_x + signf(position.x - start_x) * distance
		direction = -direction
	# The person faces -Z, so turn them to face along +X or -X.
	person.rotation.y = -PI / 2 if direction > 0.0 else PI / 2
	person.animate(speed, true, delta)
