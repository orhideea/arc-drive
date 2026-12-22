class_name Surfaces
## The game's shared surfaces, made from photographed textures in assets/textures/:
## asphalt, concrete, brick, plaster, metal, tiles and wood. The sets are built from plain
## boxes with no UVs of their own, so every material maps its texture onto the sides of
## whatever it covers (triplanar).
##
## Each material keeps how bright its texture is on average in its "shade" metadata, so a
## copy tinted to a colour still looks that colour from a distance.

const WET_ASPHALT := preload("res://materials/wet_asphalt.tres")
const WET_CONCRETE := preload("res://materials/wet_concrete.tres")
const CONCRETE := preload("res://materials/concrete.tres")
const TUNNEL_ROCK := preload("res://materials/tunnel_rock.tres")
const GARAGE_FLOOR := preload("res://materials/garage_floor.tres")
const BRICK := preload("res://materials/brick.tres")
const PLASTER := preload("res://materials/plaster.tres")
const CORRUGATED_METAL := preload("res://materials/corrugated_metal.tres")
const RUSTY_METAL := preload("res://materials/rusty_metal.tres")
const DARK_METAL := preload("res://materials/dark_metal.tres")
const DIAMOND_PLATE := preload("res://materials/diamond_plate.tres")
const METAL_PLATES := preload("res://materials/metal_plates.tres")
const TILES := preload("res://materials/tiles.tres")
const WHITE_PANEL := preload("res://materials/white_panel.tres")
const WOOD := preload("res://materials/wood.tres")
## Scuffed paint: wear and dents only, in whatever colour it is tinted.
const PAINT := preload("res://materials/paint.tres")

## Tinted copies made so far, so everything of the same surface and colour shares one.
static var copies := {}


## A copy of `surface` in `color`.
static func tinted(surface: StandardMaterial3D, color: Color) -> StandardMaterial3D:
	var key := "%s %s" % [surface.resource_name, color]
	if copies.has(key):
		return copies[key]
	var copy := surface.duplicate() as StandardMaterial3D
	var shade: float = surface.get_meta("shade", 1.0)
	copy.albedo_color = Color(color.r / shade, color.g / shade, color.b / shade)
	copies[key] = copy
	return copy


## The surface for a plain coloured box: big boxes (floors, walls, decks) get concrete, or
## smooth plaster if they are pale, and smaller ones scuffed paint. The colour stays the
## one asked for.
static func worn(color: Color, size: Vector3) -> StandardMaterial3D:
	if maxf(size.x, maxf(size.y, size.z)) < 4.0:
		return tinted(PAINT, color)
	return tinted(PLASTER if color.get_luminance() > 0.6 else CONCRETE, color)


## Swaps the city kit's road and pavement materials under `root` for wet asphalt and
## wet concrete, so the Kettle's neon shows in them.
static func wet_streets(root: Node) -> void:
	var swaps := {"MI_Asphalt": WET_ASPHALT, "MI_Trim_MetalConcrete": WET_CONCRETE}
	for part: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if not part.mesh:
			continue
		for surface in part.mesh.get_surface_count():
			var original := part.mesh.surface_get_material(surface)
			if original and swaps.has(original.resource_name):
				part.set_surface_override_material(surface, swaps[original.resource_name])
