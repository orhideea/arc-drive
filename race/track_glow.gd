extends Node3D
## The track's lines of light: two glowing lanes, angular light frames over the road,
## and a stretch of lattice tunnel. Overclock's cameras hang from the frames.
## Sky Lanes runs inside the lattice from start to finish. The underground tunnels have
## their own arches, so there only the lanes and cameras are built.

@export var race_line: Path3D

const CYAN := Color(0.1, 0.85, 1)
const AMBER := Color(1, 0.6, 0.1)
const WHITE := Color(0.85, 0.95, 1)
const BLUE := Color(0.15, 0.4, 1)
const FRAME_SPACING := 40.0
## The outline of one light frame, across the road and up.
const FRAME_SHAPE: Array[Vector2] = [Vector2(-11.4, 0), Vector2(-11.4, 6), Vector2(-7.5, 9.5), Vector2(7.5, 9.5), Vector2(11.4, 6), Vector2(11.4, 0)]
## Where along the track the lattice tunnel stands, in metres from the start line.
const TUNNEL_START := 520.0
const TUNNEL_END := 680.0
const TUNNEL_STEP := 6.0
const TUNNEL_SIDES := 10

## Glowing bars waiting to be drawn, sorted by colour.
var struts := {}


func _ready() -> void:
	var look: String = Game.current_step().get("look", "")
	var length := race_line.curve.get_baked_length()
	add_ribbon(-5.0, 0.25, CYAN)
	add_ribbon(5.0, 0.25, AMBER)
	add_ribbon(-9.4, 0.12, WHITE)
	add_ribbon(9.4, 0.12, WHITE)

	if look == "tunnels":
		for distance in range(30, int(length), 96):
			add_camera(frame_at(distance), Vector3(9.5, 6.4, 0))
	else:
		var tunnel_start := 0.0 if look == "sky" else TUNNEL_START
		var tunnel_end := length if look == "sky" else TUNNEL_END
		add_tunnel(tunnel_start, tunnel_end)
		var number := 0
		var distance := FRAME_SPACING
		while distance < length - FRAME_SPACING / 2:
			if distance < tunnel_start or distance > tunnel_end:
				add_light_frame(frame_at(distance))
			if number % 3 == 0:
				add_camera(frame_at(distance), Vector3(0, 8.8, 0))
			number += 1
			distance += FRAME_SPACING
	draw_struts()


## The road's position and direction `distance` metres round the track.
func frame_at(distance: float) -> Transform3D:
	var length := race_line.curve.get_baked_length()
	return race_line.transform * race_line.curve.sample_baked_with_rotation(fposmod(distance, length))


## A flat glowing line painted along the road, `side` metres from the centre.
func add_ribbon(side: float, width: float, color: Color) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var length := race_line.curve.get_baked_length()
	for i in int(length / 2.0) + 2:
		var spot := frame_at(minf(i * 2.0, length - 0.01))
		surface.add_vertex(spot * Vector3(side - width / 2, 0.03, 0))
		surface.add_vertex(spot * Vector3(side + width / 2, 0.03, 0))
	add_mesh(surface.commit(), glow_material(color))


## Adds a glowing bar from one point to another.
func add_strut(from: Vector3, to: Vector3, thickness: float, color: Color) -> void:
	var along := to - from
	var up := Vector3.RIGHT if absf(along.normalized().y) > 0.99 else Vector3.UP
	var basis := Basis.looking_at(along, up) * Basis.from_scale(Vector3(thickness, thickness, along.length()))
	if not struts.has(color):
		struts[color] = []
	struts[color].append(Transform3D(basis, (from + to) / 2.0))


func add_light_frame(frame: Transform3D) -> void:
	for i in FRAME_SHAPE.size() - 1:
		var from := FRAME_SHAPE[i]
		var to := FRAME_SHAPE[i + 1]
		add_strut(frame * Vector3(from.x, from.y, 0), frame * Vector3(to.x, to.y, 0), 0.5, WHITE)
		add_strut(frame * Vector3(from.x * 0.95, from.y * 0.95, 0), frame * Vector3(to.x * 0.95, to.y * 0.95, 0), 0.12, CYAN)


## A half-round vault of triangles over the road, with faint blue panes between the bars.
func add_tunnel(start: float, end: float) -> void:
	var panes := SurfaceTool.new()
	panes.begin(Mesh.PRIMITIVE_TRIANGLES)
	var distance := start
	while distance < end:
		var near := vault_ring(distance)
		var far := vault_ring(minf(distance + TUNNEL_STEP, end))
		for i in TUNNEL_SIDES + 1:
			add_strut(near[i], far[i], 0.1, BLUE)
			if i < TUNNEL_SIDES:
				add_strut(near[i], near[i + 1], 0.1, BLUE)
				add_strut(near[i], far[i + 1], 0.06, BLUE)
				for corner: Vector3 in [near[i], near[i + 1], far[i + 1], near[i], far[i + 1], far[i]]:
					panes.add_vertex(corner)
		distance += TUNNEL_STEP
	var material := glow_material(Color(0.1, 0.35, 1, 0.12))
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = false
	add_mesh(panes.commit(), material)


func vault_ring(distance: float) -> Array[Vector3]:
	var frame := frame_at(distance)
	var ring: Array[Vector3] = []
	for i in TUNNEL_SIDES + 1:
		var angle := PI * i / TUNNEL_SIDES
		ring.append(frame * Vector3(cos(angle) * 11.8, sin(angle) * 10.0, 0))
	return ring


## A small camera with a red light, turned to look back down the track.
func add_camera(frame: Transform3D, at: Vector3) -> void:
	var camera := Node3D.new()
	camera.transform = frame * Transform3D(Basis(Vector3.RIGHT, -0.35), at)
	add_child(camera)
	TrackLook.add_box(camera, Vector3(0.6, 0.5, 1.0), Vector3.ZERO, Color(0.08, 0.08, 0.1))
	TrackLook.add_box(camera, Vector3(0.22, 0.22, 0.22), Vector3(0.2, -0.05, 0.55), Color(1, 0.05, 0.05), 6.0)


func glow_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 2.0
	return material


func add_mesh(mesh: Mesh, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	add_child(instance)


## Draws all the bars of one colour together.
func draw_struts() -> void:
	for color: Color in struts:
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = BoxMesh.new()
		multimesh.instance_count = struts[color].size()
		for i in struts[color].size():
			multimesh.set_instance_transform(i, struts[color][i])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = multimesh
		instance.material_override = glow_material(color)
		add_child(instance)
