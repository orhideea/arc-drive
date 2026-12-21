extends Node3D
## A charged shot from a shock trooper's rifle. Flies straight; dodging through it is safe.

const SPEED := 16.0

var direction := Vector3.FORWARD
var target: Player
var shooter: Node3D
var damage := 14.0
var life := 2.0


func _ready() -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.15
	mesh.height = 0.3
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1, 0.1, 0.55)
	glow.emission_enabled = true
	glow.emission = Color(1, 0.1, 0.55)
	glow.emission_energy_multiplier = 6.0
	mesh.material = glow
	var ball := MeshInstance3D.new()
	ball.mesh = mesh
	add_child(ball)
	var light := OmniLight3D.new()
	light.light_color = Color(1, 0.1, 0.55)
	light.omni_range = 3.0
	add_child(light)


func _physics_process(delta: float) -> void:
	global_position += direction * SPEED * delta
	life -= delta
	var to_target := target.global_position + Vector3(0, 1.0, 0) - global_position
	if to_target.length() < 0.7:
		target.get_node("Fighter").take_hit(damage, shooter)
		queue_free()
	elif life <= 0.0:
		queue_free()
