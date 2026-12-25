extends Node3D
## Shows the way to the next goal: a small marker over it, and an arrow at the edge of the
## screen when it's out of view. A faint beam and dotted trail join them for a few seconds
## when the goal is new, or when the player presses G. The trail can be turned off in Settings.
## Set "target" to the goal's position, or Vector3.INF for none.

const COLOR := Color(1, 0.8, 0.2)
const MARKER_HEIGHT := 1.6
const EDGE_MARGIN := 70.0
## Kept clear at the top and bottom of the screen for the banner and tips above, and speech below.
const EDGE_MARGIN_TOP := 120.0
const TRAIL_DOTS := 6
const TRAIL_SPACING := 1.2
## How long the trail shows, and how much of that time it spends fading away.
const GUIDE_SECONDS := 8.0
const FADE_SECONDS := 1.5

var target := Vector3.INF
var player: Node3D
var marker := Node3D.new()
var distance_label: Label3D
var beam_mesh: MeshInstance3D
var trail: Array[MeshInstance3D] = []
var overlay := CanvasLayer.new()
var arrow := Polygon2D.new()
var arrow_distance := Label.new()
var guide_time := 0.0
## The goal the trail was last shown for.
var guided_target := Vector3.INF


static func add_to(scene: Node, follow: Node3D) -> Node3D:
	var waypoint: Node3D = load("res://ui/waypoint.gd").new()
	waypoint.player = follow
	scene.add_child(waypoint)
	return waypoint


func _ready() -> void:
	add_child(marker)
	var beam := CylinderMesh.new()
	beam.top_radius = 0.02
	beam.bottom_radius = 0.02
	beam.height = 2.0
	beam.material = glow(0.15)
	beam_mesh = add_mesh(marker, beam)
	beam_mesh.position.y = 1.4
	var diamond := add_label("▼", 36)
	diamond.position.y = 0.0
	distance_label = add_label("", 22)
	distance_label.position.y = 0.25

	var dot := CylinderMesh.new()
	dot.top_radius = 0.045
	dot.bottom_radius = 0.045
	dot.height = 0.01
	dot.material = glow(0.3)
	for i in TRAIL_DOTS:
		trail.append(add_mesh(self, dot))

	add_child(overlay)
	arrow.polygon = PackedVector2Array([Vector2(22, 0), Vector2(-14, -16), Vector2(-6, 0), Vector2(-14, 16)])
	arrow.color = COLOR
	overlay.add_child(arrow)
	arrow_distance.add_theme_color_override("font_color", COLOR)
	arrow_distance.add_theme_color_override("font_outline_color", Color.BLACK)
	arrow_distance.add_theme_constant_override("outline_size", 6)
	overlay.add_child(arrow_distance)


func _process(delta: float) -> void:
	visible = target != Vector3.INF and player.can_move
	overlay.visible = visible
	if not visible:
		return
	var bob := sin(Time.get_ticks_msec() * 0.004) * 0.08
	marker.global_position = target + Vector3(0, MARKER_HEIGHT + bob, 0)
	var distance := player.global_position.distance_to(target)
	distance_label.text = "%d m" % distance if distance > 3.0 else ""
	update_guide(delta)
	update_trail()
	update_arrow(distance)


## Counts down the time the trail has left. A conversation doesn't use any of it up.
func update_guide(delta: float) -> void:
	# A goal that only shifts a little, such as a person moving, isn't a new one.
	if guided_target == Vector3.INF or guided_target.distance_to(target) > 1.0 or Input.is_action_just_pressed("guide"):
		guided_target = target
		guide_time = GUIDE_SECONDS
	elif not Messages.is_busy():
		guide_time = maxf(guide_time - delta, 0.0)


func guide_strength() -> float:
	return clampf(guide_time / FADE_SECONDS, 0.0, 1.0) if Game.settings.guide_trail else 0.0


func update_trail() -> void:
	var strength := guide_strength()
	beam_mesh.visible = strength > 0.0
	beam_mesh.transparency = 1.0 - strength
	var way := target - player.global_position
	way.y = 0.0
	for i in TRAIL_DOTS:
		var along := (i + 1) * TRAIL_SPACING
		trail[i].visible = strength > 0.0 and along < way.length() - 1.0
		trail[i].transparency = 1.0 - strength
		trail[i].global_position = player.global_position + way.normalized() * along + Vector3(0, 0.04, 0)


func update_arrow(distance: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var point := target + Vector3(0, MARKER_HEIGHT, 0)
	var screen := get_viewport().get_visible_rect().size
	var inside := not camera.is_position_behind(point) \
			and Rect2(Vector2.ZERO, screen).grow(-EDGE_MARGIN / 2.0).has_point(camera.unproject_position(point))
	arrow.visible = not inside
	arrow_distance.visible = not inside
	if inside:
		return
	var local := camera.global_transform.affine_inverse() * point
	var direction := Vector2(local.x, -local.y).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.DOWN
	var half := screen / 2.0 - Vector2(EDGE_MARGIN, EDGE_MARGIN_TOP)
	var reach := minf(half.x / maxf(absf(direction.x), 0.001), half.y / maxf(absf(direction.y), 0.001))
	arrow.position = screen / 2.0 + direction * reach
	arrow.rotation = direction.angle()
	arrow_distance.text = "%d m" % distance
	arrow_distance.position = arrow.position - direction * 42.0 - arrow_distance.size / 2.0


func glow(alpha: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(COLOR, alpha)
	return material


func add_mesh(parent: Node3D, mesh: Mesh) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance


## Text that stays the same size on screen and shows through walls.
func add_label(text: String, font_size: int) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = font_size
	label.outline_size = 10
	label.pixel_size = 0.0009
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.fixed_size = true
	label.modulate = COLOR
	marker.add_child(label)
	return label
