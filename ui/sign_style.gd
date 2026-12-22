extends RefCounted
## The look of every sign in the game: Orbitron lettering with a neon edge, readable from
## the front only so it never shows mirrored, and a framed backing plate for signs in the
## "framed" group. Game applies it to each Label3D as it appears.

const FONT := preload("res://assets/fonts/Orbitron.ttf")
const PADDING := Vector2(0.24, 0.16)
const FRAME_WIDTH := 0.04
const PLATE_COLOR := Color(0.03, 0.04, 0.08)


static func apply(label: Label3D) -> void:
	# Name tags and markers turn to face the camera and keep their own look.
	if label.billboard != BaseMaterial3D.BILLBOARD_DISABLED or label.fixed_size:
		return
	label.double_sided = false
	var framed := label.is_in_group("framed")
	# Graffiti brings its own font.
	if label.font == null:
		use_sign_font(label)
	var color := label.modulate
	# Dark lettering is painted on a light surface, so it needs no neon edge.
	if color.get_luminance() > 0.3:
		# Framed signs are neon: bright enough to bloom.
		if framed:
			var boost := maxf(1.0, 1.8 / maxf(color.r, maxf(color.g, color.b)))
			label.modulate = Color(color.r * boost, color.g * boost, color.b * boost)
		label.outline_size = maxi(label.outline_size, 10)
		label.outline_modulate = Color(color.r, color.g, color.b) * Color(0.25, 0.25, 0.25)
	if framed:
		add_plate(label)


## Orbitron is wider than the default font, so the letters shrink to fit the same space.
static func use_sign_font(label: Label3D) -> void:
	var font := FontVariation.new()
	font.base_font = FONT
	font.variation_opentype = {"wght": 700}
	font.fallbacks = [ThemeDB.fallback_font]
	var before := text_size(label, ThemeDB.fallback_font)
	var after := text_size(label, font)
	var shrink := minf(1.0, minf(before.x / after.x, before.y / after.y))
	label.font = font
	label.pixel_size *= shrink
	label.width /= shrink


## The size of the label's text in font pixels.
static func text_size(label: Label3D, font: Font) -> Vector2:
	var wrap := label.width if label.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0
	return font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_CENTER, wrap, label.font_size)


## A dark board behind the words with a glowing frame in their colour.
static func add_plate(label: Label3D) -> void:
	var size := text_size(label, label.font) * label.pixel_size + PADDING
	add_quad(label, size + Vector2.ONE * FRAME_WIDTH * 2.0, -0.006, label.modulate)
	add_quad(label, size, -0.003, PLATE_COLOR)


static func add_quad(label: Label3D, size: Vector2, depth: float, color: Color) -> void:
	var quad := MeshInstance3D.new()
	quad.mesh = QuadMesh.new()
	quad.mesh.size = size
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	quad.mesh.material = material
	quad.position.z = depth
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label.add_child(quad)
