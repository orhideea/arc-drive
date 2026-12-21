extends Area3D
## A glowing strip on the road. Cars that drive over it get a kick of speed.
## The arrows point the way the race goes, which is the pad's +Z.

const ARROW_COUNT := 3
const ARROW_GAP := 1.3

var arrow_materials: Array[StandardMaterial3D] = []
var time := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var arm := BoxMesh.new()
	arm.size = Vector3(1.6, 0.03, 0.3)
	for i in ARROW_COUNT:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0, 0.9, 1)
		material.emission_enabled = true
		material.emission = Color(0, 0.9, 1)
		arrow_materials.append(material)
		# Two arms that meet in front make an arrowhead pointing forward.
		for side: float in [-1.0, 1.0]:
			var piece := MeshInstance3D.new()
			piece.mesh = arm
			piece.material_override = material
			piece.position = Vector3(side * 0.55, 0.03, (i - 1) * ARROW_GAP)
			piece.rotation.y = side * PI / 4
			add_child(piece)


func _process(delta: float) -> void:
	# A light that runs forward along the arrows, so the direction reads at a glance.
	time += delta
	for i in ARROW_COUNT:
		arrow_materials[i].emission_energy_multiplier = 1.5 + 3.0 * maxf(0.0, sin(time * 6.0 - i * 1.2))


func _on_body_entered(body: Node3D) -> void:
	if body is Car:
		body.speed_burst()
