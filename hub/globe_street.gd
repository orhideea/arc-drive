extends Node
## Kettle Street as the Globe draws it: a perfect blue sky, no rain, and snow that falls up.

## The garage starts behind this line, and it does not snow indoors.
const GARAGE_DOOR_Z := -4.0
## The story steps spent on this street.
const STEPS := ["race_day", "listen", "globe_routes", "globe_routes_more"]

var player: Node3D
var snow := GPUParticles3D.new()


func _ready() -> void:
	get_parent().get_node("Rain").hide()
	draw_perfect_sky()
	var rising := ParticleProcessMaterial.new()
	rising.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rising.emission_box_extents = Vector3(18, 0.2, 14)
	rising.direction = Vector3.UP
	rising.spread = 8.0
	rising.initial_velocity_min = 0.6
	rising.initial_velocity_max = 1.4
	rising.gravity = Vector3.ZERO
	var flake := SphereMesh.new()
	flake.radius = 0.018
	flake.height = 0.036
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
		snow.visible = player.global_position.z > GARAGE_DOOR_Z


func draw_perfect_sky() -> void:
	var blue := ProceduralSkyMaterial.new()
	blue.sky_top_color = Color(0.12, 0.4, 0.95)
	blue.sky_horizon_color = Color(0.55, 0.78, 1)
	blue.ground_horizon_color = Color(0.55, 0.78, 1)
	blue.ground_bottom_color = Color(0.3, 0.35, 0.4)
	blue.sun_angle_max = 0.0
	var world: WorldEnvironment = get_parent().get_node("WorldEnvironment")
	var day: Environment = world.environment.duplicate()
	day.sky = Sky.new()
	day.sky.sky_material = blue
	day.ambient_light_color = Color(0.7, 0.78, 0.95)
	day.ambient_light_energy = 0.8
	day.fog_enabled = false
	day.volumetric_fog_enabled = false
	world.environment = day
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 25, 0)
	sun.light_energy = 0.7
	sun.shadow_enabled = true
	get_parent().add_child.call_deferred(sun)
