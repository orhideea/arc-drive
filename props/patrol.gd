extends Node3D
## Flies back and forth along the X axis, like a drone on patrol.

@export var distance := 40.0
@export var speed := 4.0

var start_x := 0.0
var time := 0.0


func _ready() -> void:
	start_x = position.x


func _process(delta: float) -> void:
	time += delta
	var travel := time * speed / distance
	position.x = start_x + sin(travel) * distance
	position.y += sin(time * 2.0) * 0.003
	# Face the way it is flying.
	rotation.y = -PI / 2 if cos(travel) > 0.0 else PI / 2
