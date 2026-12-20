extends Node3D
## Floats gently up and down and spins, for glowing things that should feel alive.

@export var height := 0.05
@export var speed := 1.5
@export var spin := 0.6

var start_y := 0.0
var time := 0.0


func _ready() -> void:
	start_y = position.y
	time = randf() * TAU


func _process(delta: float) -> void:
	time += delta
	position.y = start_y + sin(time * speed) * height
	rotate_y(spin * delta)
