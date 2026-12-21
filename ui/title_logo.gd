class_name TitleLogo
extends Control
## The ARC//DRIVE logo for the main menu: an eye drawn from one arc of cyan light with a gold
## sigil for an iris, and the title under it in a futuristic font that fades from cyan to magenta.

const TITLE := "ARC//DRIVE"
const TITLE_SIZE := 92
const FONT := preload("res://assets/fonts/Orbitron.ttf")
const CYAN := Color(0, 0.95, 1)
const MAGENTA := Color(1, 0.15, 0.75)
const GOLD := Color(1, 0.78, 0.3)
const EYE_SIZE := Vector2(130, 62)

var title_font := FontVariation.new()


func _ready() -> void:
	title_font.base_font = FONT
	title_font.variation_opentype = {"wght": 800}
	title_font.spacing_glyph = 4
	custom_minimum_size = Vector2(760, 190)


func _draw() -> void:
	draw_eye(Vector2(EYE_SIZE.x / 2.0 + 6.0, EYE_SIZE.y / 2.0 + 10.0))
	draw_title(Vector2(0, 175))


func draw_title(baseline: Vector2) -> void:
	var x := baseline.x
	for i in TITLE.length():
		var letter := TITLE[i]
		var color := CYAN.lerp(MAGENTA, i / float(TITLE.length() - 1))
		# A faint copy underneath gives the neon glow.
		draw_string(title_font, Vector2(x, baseline.y + 2.0), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, Color(color, 0.25))
		draw_string(title_font, Vector2(x, baseline.y), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, color)
		x += title_font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x


## The eye is one arc of cyan light, with a gold Guild sigil for an iris.
func draw_eye(centre: Vector2) -> void:
	var half := EYE_SIZE / 2.0
	var lid := PackedVector2Array()
	for i in 33:
		var t := i / 32.0 * 2.0 - 1.0
		lid.append(centre + Vector2(t * half.x, -(1.0 - t * t) * half.y))
	draw_polyline(lid, Color(CYAN, 0.3), 9.0, true)
	draw_polyline(lid, CYAN, 3.0, true)
	var radius := half.y * 0.7
	draw_arc(centre, radius, 0.0, TAU, 32, Color(GOLD, 0.35), 7.0, true)
	draw_arc(centre, radius, 0.0, TAU, 32, GOLD, 2.5, true)
	draw_sigil(centre, radius * 0.6)


## A sigil made of straight strokes: a stem, two branches and a small bar.
func draw_sigil(centre: Vector2, size: float) -> void:
	var strokes := [
		[Vector2(0, -size), Vector2(0, size)],
		[Vector2(0, -size * 0.1), Vector2(-size * 0.7, -size)],
		[Vector2(0, -size * 0.1), Vector2(size * 0.7, -size)],
		[Vector2(-size * 0.45, size * 0.35), Vector2(size * 0.45, size * 0.35)],
	]
	for stroke: Array in strokes:
		draw_line(centre + stroke[0], centre + stroke[1], Color(GOLD, 0.35), 6.0, true)
		draw_line(centre + stroke[0], centre + stroke[1], GOLD, 2.5, true)
