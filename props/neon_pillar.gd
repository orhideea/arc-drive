@tool
extends StaticBody3D
## A dark pillar with glowing strips and a matching light.

@export var color := Color(0, 0.9, 1):
	set(value):
		color = value
		if is_node_ready():
			apply_color()


func _ready() -> void:
	apply_color()


func apply_color() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 5.0
	$StripX.material_override = material
	$StripZ.material_override = material
	$Light.light_color = color
