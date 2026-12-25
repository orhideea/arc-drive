extends Node3D
## The small things that make the car read as a car: headlamps, tail lights that
## brighten under braking, door lines, mirrors, exhaust flames when boosting,
## the bubble that shows while a shield pickup is running, and the cockpit inside:
## seats, dashboard and steering wheel, seen through the windows and from the cockpit view.
## Rebuilt by the car whenever its design changes, so the parts follow the body's shape.

const LIGHT_COLOURS := {
	"white": Color(1, 0.95, 0.85),
	"ice": Color(0.6, 0.85, 1),
	"amber": Color(1, 0.65, 0.2),
	"violet": Color(0.75, 0.4, 1),
}

var headlamp_material := glow_material(Color(1, 0.95, 0.85), 5.0)
var seat_material := StandardMaterial3D.new()
var dash_material := glow_material(Color(0, 0.8, 1), 0.3)
var tail_material := glow_material(Color(1, 0.05, 0.1), 2.0)
var flame_material := glow_material(Color(0.3, 0.8, 1), 6.0)
var trim_material := StandardMaterial3D.new()
var shield_material := StandardMaterial3D.new()

var flames: Array[MeshInstance3D] = []
var shield: MeshInstance3D
## Where the headlamps were last put, for the beams to shine from.
var lamp_position := Vector3.ZERO

@onready var car: Car = get_parent()


func _init() -> void:
	trim_material.albedo_color = Color(0.02, 0.02, 0.03)
	trim_material.roughness = 0.4
	seat_material.albedo_color = Color(0.08, 0.08, 0.1)
	seat_material.roughness = 0.8
	shield_material.albedo_color = Color(0.2, 0.9, 1, 0.18)
	shield_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shield_material.emission_enabled = true
	shield_material.emission = Color(0.2, 0.9, 1)
	shield_material.emission_energy_multiplier = 0.6
	shield_material.cull_mode = BaseMaterial3D.CULL_DISABLED


## Fits everything to the body as it's shaped now. The headlamps run from low on the nose
## to high on the wings with the design's lights slider.
func build(body: Node3D, design: Dictionary) -> void:
	for child in get_children():
		child.free()
	flames.clear()
	var light_colour: Color = LIGHT_COLOURS[design.light_colour]
	headlamp_material.albedo_color = light_colour
	headlamp_material.emission = light_colour
	var nose: Array = body.shape[0]
	var tail: Array = body.shape[-1]
	var rear: float = tail[0]
	var lamp_z: float = nose[0] + 0.01
	var lamp_y := lerpf(nose[2] + 0.13, nose[3] - 0.02, minf(design.lights * 2.0, 1.0))
	var lamp_yaw := 0.0
	var lamp_x: float = nose[1] * 0.55
	if design.lights > 0.5:
		# Past halfway they leave the nose and lie back along the top of the wings.
		lamp_z = nose[0] - lerpf(0.05, 0.5, design.lights * 2.0 - 1.0)
		var wing: Array = body.section_at(lamp_z)
		lamp_y = wing[3] + 0.015
		lamp_x = wing[1] * 0.5
		lamp_yaw = 0.35
	lamp_position = Vector3(lamp_x, lamp_y, lamp_z)

	if design.sticker != "none":
		var z: float = nose[0] - 0.55
		add_drawing(Vector3(0, body.section_at(z)[3] + 0.02, z))

	var tail_y: float = tail[3] - 0.12
	for side: float in [-1.0, 1.0]:
		# Headlamps: a slim bar on each side.
		add_box(Vector3(0.3, 0.05, 0.08), Vector3(side * lamp_x, lamp_y, lamp_z), headlamp_material, side * lamp_yaw)
		# Tail lights across the back.
		add_box(Vector3(0.55, 0.07, 0.04), Vector3(side * 0.48, tail_y, rear - 0.01), tail_material)
		# Door lines: a front and back edge, a line along the bottom and a handle.
		for edge: Array in [[0.95, 0.64, 0.34], [-0.55, 0.66, 0.3]]:
			var x: float = side * (body.section_at(edge[0])[1] + 0.006)
			add_box(Vector3(0.012, edge[2], 0.012), Vector3(x, edge[1], edge[0]), trim_material)
		var door_x: float = side * (body.section_at(0.2)[1] + 0.012)
		add_box(Vector3(0.012, 0.012, 1.5), Vector3(door_x, 0.47, 0.2), trim_material)
		add_box(Vector3(0.02, 0.03, 0.16), Vector3(side * (body.section_at(-0.3)[1] + 0.01), 0.74, -0.3), trim_material)
		# Mirrors on short arms.
		add_box(Vector3(0.16, 0.08, 0.1), Vector3(side * (body.section_at(0.85)[1] + 0.1), 0.9, 0.85), trim_material)
		# Exhaust flames, shown only while boosting.
		var flame := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.09
		cone.height = 0.7
		flame.mesh = cone
		flame.material_override = flame_material
		flame.position = Vector3(side * 0.32, 0.5, rear - 0.35)
		flame.rotation.x = -PI / 2
		flame.hide()
		add_child(flame)
		flames.append(flame)
	# A lit strip joining the tail lights.
	add_box(Vector3(0.4, 0.025, 0.03), Vector3(0, tail_y, rear - 0.01), tail_material)
	build_cockpit(body.section_at(0.2)[1], design.top == "open")

	shield = MeshInstance3D.new()
	var bubble := SphereMesh.new()
	bubble.radius = 2.8
	bubble.height = 3.2
	shield.mesh = bubble
	shield.material_override = shield_material
	shield.position = Vector3(0, 0.7, 0)
	shield.hide()
	add_child(shield)


func _process(_delta: float) -> void:
	var boosting := car.is_boosting or car.nitro_time > 0.0
	for flame in flames:
		flame.visible = boosting
		flame.scale = Vector3.ONE * randf_range(0.8, 1.3)
	flame_material.emission = Color(1, 0.55, 0.15) if car.nitro_time > 0.0 else Color(0.3, 0.8, 1)
	tail_material.emission_energy_multiplier = 6.0 if car.throttle < 0.0 or car.handbrake else 2.0
	shield.visible = car.shield_time > 0.0
	# Knocked-out lights flicker while an EMP has the engine down.
	headlamp_material.emission_energy_multiplier = randf_range(0.0, 2.0) if car.stun_time > 0.0 else 5.0


## Two seats, a dashboard with a glowing display, a steering wheel on the left,
## and door cards so the inside of the doors isn't see-through. An open top gets a roll bar.
func build_cockpit(width: float, open_top: bool) -> void:
	for x: float in [-0.38, 0.38]:
		add_box(Vector3(0.48, 0.12, 0.5), Vector3(x, 0.5, -0.35), seat_material)
		add_box(Vector3(0.48, 0.55, 0.12), Vector3(x, 0.78, -0.62), seat_material, 0.0, -0.2)
	add_box(Vector3(1.5, 0.16, 0.35), Vector3(0, 0.84, 0.72), trim_material)
	add_box(Vector3(0.24, 0.06, 0.02), Vector3(0.36, 0.86, 0.54), dash_material, 0.0, -0.5)
	var wheel := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.15
	ring.outer_radius = 0.18
	wheel.mesh = ring
	wheel.material_override = trim_material
	wheel.position = Vector3(0.38, 0.9, 0.42)
	wheel.rotation.x = PI / 2 - 0.35
	add_child(wheel)
	for side: float in [-1.0, 1.0]:
		add_box(Vector3(0.04, 0.36, 1.4), Vector3(side * (width - 0.06), 0.62, 0.2), seat_material)
	if open_top:
		add_box(Vector3(1.2, 0.05, 0.08), Vector3(0, 1.2, -0.85), trim_material)
		for x: float in [-0.58, 0.58]:
			add_box(Vector3(0.06, 0.4, 0.06), Vector3(x, 1.0, -0.85), trim_material)


## Pip's drawing on the bonnet: a cyan race car with wings, on a sheet of paper.
func add_drawing(at: Vector3) -> void:
	add_box(Vector3(0.55, 0.008, 0.4), at, flat_colour(Color(0.95, 0.93, 0.88)))
	var cyan := flat_colour(Color(0, 0.85, 1))
	var black := flat_colour(Color(0.05, 0.05, 0.06))
	var up := at + Vector3(0, 0.006, 0)
	add_box(Vector3(0.34, 0.006, 0.09), up, cyan)
	add_box(Vector3(0.16, 0.006, 0.06), up + Vector3(-0.02, 0, 0.07), cyan)
	for side: float in [-1.0, 1.0]:
		add_box(Vector3(0.075, 0.008, 0.075), up + Vector3(side * 0.11, 0, -0.06), black, PI / 4)
		add_box(Vector3(0.14, 0.006, 0.035), up + Vector3(side * 0.18, 0, 0.09), cyan, side * -0.5)


func flat_colour(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material


func add_box(size: Vector3, at: Vector3, material: Material, yaw := 0.0, pitch := 0.0) -> void:
	var piece := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	piece.mesh = box
	piece.material_override = material
	piece.position = at
	piece.rotation = Vector3(pitch, yaw, 0)
	add_child(piece)


static func glow_material(color: Color, energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	return material
