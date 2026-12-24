extends Node
## Kettle Street as the Globe draws it: no rain, and snow that falls up.

var player: Node3D
var snow := GPUParticles3D.new()


func _ready() -> void:
	get_parent().get_node("Rain").hide()
	var rising := ParticleProcessMaterial.new()
	rising.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rising.emission_box_extents = Vector3(18, 0.2, 14)
	rising.direction = Vector3.UP
	rising.spread = 8.0
	rising.initial_velocity_min = 0.6
	rising.initial_velocity_max = 1.4
	rising.gravity = Vector3.ZERO
	var flake := SphereMesh.new()
	flake.radius = 0.03
	flake.height = 0.06
	var white := StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flake.material = white
	snow.process_material = rising
	snow.draw_pass_1 = flake
	snow.amount = 500
	snow.lifetime = 7.0
	snow.preprocess = 7.0
	get_parent().add_child.call_deferred(snow)


func _process(_delta: float) -> void:
	if snow.is_inside_tree():
		snow.global_position = Vector3(player.global_position.x, 0.0, player.global_position.z)
