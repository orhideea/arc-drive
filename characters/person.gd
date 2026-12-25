@tool
class_name Person
extends Node3D
## A person in Neon Harbor: an animated body with clothes, hair and gear.
## Everyone in the game uses this, from Jax to the people on the street. It faces -Z.
##
## The bodies, faces and hair are Quaternius's Universal Base Characters, and the animations
## his Universal Animation Library (both CC0). Clothes are colours per body part, and the seams
## between body parts glow like a suit's piping. On top of that go the Neon Harbor looks:
## bold or glowing hair, mohawks, piercings, tattoos and patterned, two-colour outfits.

const MALE_BODY := "res://assets/characters/ubc/Superhero_Male_FullBody.gltf"
const FEMALE_BODY := "res://assets/characters/ubc/Superhero_Female_FullBody.gltf"
const SKIN_TEXTURES := {
	false: preload("res://assets/characters/ubc/T_Superhero_Male_Light.png"),
	true: preload("res://assets/characters/ubc/T_Superhero_Female_Light.png"),
}
const SKIN_NORMALS := {
	false: preload("res://assets/characters/ubc/T_Superhero_Male_Normal.png"),
	true: preload("res://assets/characters/ubc/T_Superhero_Female_Normal.png"),
}
const HAIR_FOLDER := "res://assets/characters/ubc/hair/%s.gltf"
## Which hair model each style uses, for a man and for a woman.
const HAIR_MODELS := {
	"short": ["Hair_SimpleParted", "Hair_BuzzedFemale"],
	"spiky": ["Hair_Buzzed", "Hair_BuzzedFemale"],
	"bun": ["Hair_Buns", "Hair_Buns"],
	"long": ["Hair_Long", "Hair_Long"],
	"undercut": ["Hair_Buzzed", "Hair_BuzzedFemale"],
	"twin_tails": ["Hair_Buns", "Hair_Buns"],
}
## Eye height on each body, measured from the models. Face details are placed from it.
const EYE_HEIGHT := {false: 1.70, true: 1.655}
## Where tattoos can go. Must match the TATTOO_ numbers in person.gdshader.
const TATTOO_PLACES := {"face": 1, "neck": 2, "left_arm": 4, "right_arm": 8, "hands": 16}
## The hair models were made on one body or the other. The female head sits this much lower.
const FEMALE_HEAD_OFFSET := Vector3(0, -0.05, 0.0065)
const FEMALE_HAIR := ["Hair_BuzzedFemale", "Hair_Buns", "Hair_Long"]
const ANIMATION_FILES := ["res://assets/characters/UAL1.glb", "res://assets/characters/UAL2.glb"]
const CLOTHES_SHADER := preload("res://characters/person.gdshader")
const JACKET_SHADER := preload("res://characters/jacket.gdshader")
const RelaxedLegs := preload("res://characters/relaxed_legs.gd")
const Clothing := preload("res://characters/clothing.gd")
const ArmPose := preload("res://characters/arm_pose.gd")
## Standing idles that get their feet brought in under the hips (see relaxed_legs.gd).
const RELAXED_IDLES := ["Idle", "Idle_LookAround", "Idle_Talking", "Idle_FoldArms", "Idle_TalkingPhone",
		"Idle_Lantern", "Idle_Torch"]
## How fast each moving animation carries the body when played at normal speed, in metres
## a second, so the feet keep pace with the ground instead of sliding.
const WALK_SPEED := 0.95
const JOG_SPEED := 5.0
const SPRINT_SPEED := 7.0

## The pieces of the body that are coloured separately.
const REGION_SKIN := 0
const REGION_TOP := 1
const REGION_SLEEVE := 2
const REGION_HAND := 3
const REGION_BOTTOM := 4
const REGION_SHOE := 5
## Where the pieces meet on each standing body, in metres, measured from the models.
## Must match the uniforms in regions.gdshaderinc.
const EDGES := {
	false: {"neck_height": 1.545, "shoulder_width": 0.2, "wrist_width": 0.7, "waist_height": 1.075, "ankle_height": 0.09},
	true: {"neck_height": 1.49, "shoulder_width": 0.155, "wrist_width": 0.635, "waist_height": 1.055, "ankle_height": 0.075},
}

@export var female := false:
	set(value):
		female = value
		rebuild()
@export_group("Clothes")
@export var skin_color := Color(0.93, 0.77, 0.67):
	set(value):
		skin_color = value
		rebuild()
@export var top_color := Color(0.12, 0.12, 0.14):
	set(value):
		top_color = value
		rebuild()
@export var sleeve_color := Color(0.12, 0.12, 0.14):
	set(value):
		sleeve_color = value
		rebuild()
@export var hand_color := Color(0.78, 0.57, 0.44):
	set(value):
		hand_color = value
		rebuild()
@export var bottom_color := Color(0.08, 0.08, 0.1):
	set(value):
		bottom_color = value
		rebuild()
@export var shoe_color := Color(0.04, 0.04, 0.05):
	set(value):
		shoe_color = value
		rebuild()
## The jacket, long coat and hood.
@export var jacket_color := Color(0.14, 0.12, 0.1):
	set(value):
		jacket_color = value
		rebuild()
## The glowing piping where the suit's panels meet. Black means no glow.
@export var seam_color := Color(0, 0.9, 1):
	set(value):
		seam_color = value
		rebuild()
@export_group("Hair and gear")
@export_enum("none", "short", "spiky", "bun", "long", "beanie", "helmet", "mohawk", "undercut", "twin_tails") var hair := "short":
	set(value):
		hair = value
		rebuild()
@export var hair_color := Color(0.08, 0.06, 0.05):
	set(value):
		hair_color = value
		rebuild()
## Neon hair: the hair glows in its own colour.
@export var hair_glow := false:
	set(value):
		hair_glow = value
		rebuild()
@export_group("Style")
## A second clothes colour, used by the top's pattern.
@export var accent_color := Color(0, 0, 0):
	set(value):
		accent_color = value
		rebuild()
@export_enum("plain", "stripe", "split", "chevron") var top_pattern := "plain":
	set(value):
		top_pattern = value
		rebuild()
## Any of: face, neck, left_arm, right_arm, hands. Arms only show if the sleeves are bare
## (sleeve_color the same as skin_color).
@export var tattoos: PackedStringArray = []:
	set(value):
		tattoos = value
		rebuild()
@export var tattoo_color := Color(0.05, 0.05, 0.08):
	set(value):
		tattoo_color = value
		rebuild()
## Tattoos drawn in light-up ink.
@export var tattoo_glow := false:
	set(value):
		tattoo_glow = value
		rebuild()
## Any of: ears, nose, septum, brow, lip.
@export var piercings: PackedStringArray = []:
	set(value):
		piercings = value
		rebuild()
## Any of: goggles, glasses, coat, visor, hydraulic_arm, shoulder_pads, apron, backpack,
## headset, prosthetic_arm, chest_plate, jacket, long_coat, skirt, hood, scarf, bag,
## umbrella. Scarves and umbrellas are in the accent_color.
@export var gear: PackedStringArray = []:
	set(value):
		gear = value
		rebuild()
## Looping animation to play when standing still, for example "Idle_FoldArms".
@export var idle_animation := "Idle"
## Gives the person a body that others bump into. Off for the player, who has their own.
@export var solid := false
## Seated poses ("Sitting_...") put a chair under the person. Turn this off for someone
## who sits on something already there, such as a stool or a crate.
@export var bring_chair := true

static var painted_meshes := {}
## The body and hair models already loaded, by path. Holding on to them means they are read
## from disk once, not again for every person, which made streets take seconds to open.
static var models := {}
static var animation_libraries: Array[AnimationLibrary] = []

var body: Node3D
var skeleton: Skeleton3D
var animation_player: AnimationPlayer
var is_acting := false
var current_loop := ""
var relaxed_legs: SkeletonModifier3D
var chair: Node3D
## The long coat's skirt, if this person wears one.
var coat_skirt: MeshInstance3D


func _ready() -> void:
	rebuild()
	if solid and not Engine.is_editor_hint():
		add_solid_body()


## A capsule that moves with the person, so the player can't walk through them.
func add_solid_body() -> void:
	var solid_body := AnimatableBody3D.new()
	# Follow the person directly as they walk. With syncing on, the body stayed where they started.
	solid_body.sync_to_physics = false
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	solid_body.add_child(shape)
	add_child(solid_body)


## Builds the body, clothes and gear from the settings above.
func rebuild() -> void:
	if not is_inside_tree():
		return
	if body:
		body.free()
	body = load_model(FEMALE_BODY if female else MALE_BODY).instantiate()
	# The body faces +Z; turn it so the person faces -Z like everything else in the game.
	body.rotation.y = PI
	add_child(body)
	skeleton = body.find_children("*", "Skeleton3D")[0]
	dress()
	add_shoes()
	add_hair()
	for item in gear:
		add_gear(item)
	# After the clothes, so their sleeves can be taken off too.
	if "prosthetic_arm" in gear:
		add_prosthetic_arm(Color(1, 0.15, 0.6))
	for piercing in piercings:
		add_piercing(piercing)
	set_up_animations()


static func load_model(path: String) -> PackedScene:
	if not models.has(path):
		models[path] = load(path)
	return models[path]


func dress() -> void:
	var mesh_instance: MeshInstance3D
	for part: MeshInstance3D in skeleton.find_children("*", "MeshInstance3D"):
		if part.name.to_lower().begins_with("superhero"):
			mesh_instance = part
		elif part.name == "Eyebrows":
			var brows: StandardMaterial3D = part.mesh.surface_get_material(0).duplicate()
			brows.albedo_color = hair_color.lightened(0.2)
			part.set_surface_override_material(0, brows)
	mesh_instance.mesh = get_painted_mesh(mesh_instance)

	var clothes := ShaderMaterial.new()
	clothes.shader = CLOTHES_SHADER
	set_edges(clothes)
	clothes.set_shader_parameter("skin_texture", SKIN_TEXTURES[female])
	clothes.set_shader_parameter("skin_normal", SKIN_NORMALS[female])
	clothes.set_shader_parameter("seam_color", seam_color)
	clothes.set_shader_parameter("skin_color", skin_color)
	clothes.set_shader_parameter("top_color", top_color)
	clothes.set_shader_parameter("sleeve_color", sleeve_color)
	clothes.set_shader_parameter("hand_color", hand_color)
	clothes.set_shader_parameter("bottom_color", bottom_color)
	clothes.set_shader_parameter("shoe_color", shoe_color)
	clothes.set_shader_parameter("accent_color", accent_color)
	clothes.set_shader_parameter("top_pattern", ["plain", "stripe", "split", "chevron"].find(top_pattern))
	var places := 0
	for place in tattoos:
		places |= TATTOO_PLACES[place]
	clothes.set_shader_parameter("tattoo_places", places)
	clothes.set_shader_parameter("tattoo_color", tattoo_color)
	clothes.set_shader_parameter("tattoo_glow", tattoo_glow)
	clothes.set_shader_parameter("eye_height", EYE_HEIGHT[female])
	mesh_instance.set_surface_override_material(0, clothes)


## The body's feet are bare, toes and all, so a shoe goes over each.
func add_shoes() -> void:
	for side: Array in [["l", 1.0], ["r", -1.0]]:
		attach("foot_" + side[0], sphere(0.5), shoe_color, Vector3(side[1] * 0.125, 0.042, 0.0), Vector3.ZERO,
				Vector3(0.125, 0.12, 0.31))


## Copies the body mesh with each vertex's standing position kept in CUSTOM0, so clothes,
## patterns and tattoos stay put on the body as it moves. Done once per body and shared
## by everyone.
func get_painted_mesh(mesh_instance: MeshInstance3D) -> ArrayMesh:
	var key := mesh_instance.mesh.resource_path + str(female)
	if painted_meshes.has(key):
		return painted_meshes[key]
	var source: ArrayMesh = mesh_instance.mesh
	var painted := ArrayMesh.new()
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		# Keep the source's layout (such as eight bone weights per vertex), without its compression.
		var flags := source.surface_get_format(surface) & ~Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
		if surface == 0:
			arrays[Mesh.ARRAY_CUSTOM0] = get_standing_positions(arrays, mesh_instance)
			flags |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		painted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
		painted.surface_set_name(surface, source.surface_get_name(surface))
	painted_meshes[key] = painted
	return painted


## Each vertex's place on the standing body, in metres (facing +Z, feet at zero).
func get_standing_positions(arrays: Array, mesh_instance: MeshInstance3D) -> PackedFloat32Array:
	var to_body := skeleton.transform * mesh_instance.transform
	var positions := PackedFloat32Array()
	for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		var on_body := to_body * vertex
		positions.append_array([on_body.x, on_body.y, on_body.z, 0.0])
	return positions


func set_edges(material: ShaderMaterial) -> void:
	for edge: String in EDGES[female]:
		material.set_shader_parameter(edge, EDGES[female][edge])


## Which piece is at a point of the standing body, the same way regions.gdshaderinc does it.
static func region_at(p: Vector3, of_female: bool) -> int:
	var edges: Dictionary = EDGES[of_female]
	if p.y > edges.neck_height - (p.z + 0.05) * 0.3 and absf(p.x) < 0.15:
		return REGION_SKIN
	if absf(p.x) > edges.shoulder_width and p.y > edges.neck_height - 0.2:
		return REGION_HAND if absf(p.x) > edges.wrist_width else REGION_SLEEVE
	if p.y > edges.waist_height:
		return REGION_TOP
	return REGION_BOTTOM if p.y > edges.ankle_height else REGION_SHOE


## A Helix prosthetic right arm from the shoulder to the fingertips: a thin dark frame with
## white plates on it and fat joints lit in `glow`. It follows the body's own arm bones.
func add_prosthetic_arm(glow: Color) -> void:
	var metal := Color(0.1, 0.11, 0.13)
	var white := Color(0.62, 0.66, 0.72)
	for part: MeshInstance3D in skeleton.find_children("*", "MeshInstance3D", false, false):
		var clothes: Material = part.material_override if part.material_override else part.get_surface_override_material(0)
		if clothes is ShaderMaterial:
			clothes.set_shader_parameter("no_right_arm", true)
	var shoulder := rest_position("upperarm_r")
	var elbow := rest_position("lowerarm_r")
	var wrist := rest_position("hand_r")
	attach("upperarm_r", sphere(0.085), metal, shoulder)
	attach("upperarm_r", sphere(0.06), glow, shoulder + Vector3(-0.03, 0.02, 0.04), Vector3.ZERO, Vector3.ONE, true)
	for limb: Array in [["upperarm_r", shoulder, elbow, 0.066], ["lowerarm_r", elbow, wrist, 0.056]]:
		var from: Vector3 = limb[1]
		var to: Vector3 = limb[2]
		attach_limb(limb[0], from, to, 0.028, metal)
		# Two pistons beside the bar, and a plate with a gap of bare frame at each end.
		for side: float in [-0.042, 0.042]:
			attach_limb(limb[0], from + Vector3(0, side, 0), to + Vector3(0, side, 0), 0.012, metal)
		attach_limb(limb[0], from.lerp(to, 0.28), from.lerp(to, 0.72), limb[3], white)
		attach_limb(limb[0], from.lerp(to, 0.47), from.lerp(to, 0.53), limb[3] + 0.006, glow, true)
	attach("lowerarm_r", sphere(0.058), glow, elbow, Vector3.ZERO, Vector3.ONE, true)
	attach("hand_r", sphere(0.036), glow, wrist, Vector3.ZERO, Vector3.ONE, true)
	attach_limb("hand_r", wrist, wrist.lerp(rest_position("middle_01_r"), 0.95), 0.034, metal)
	for finger in ["thumb", "index", "middle", "ring", "pinky"]:
		for joint in [1, 2]:
			var bone := "%s_0%d_r" % [finger, joint]
			attach_limb(bone, rest_position(bone), rest_position("%s_0%d_r" % [finger, joint + 1]), 0.014, metal if joint == 1 else white)
			attach(bone, sphere(0.015), glow, rest_position(bone), Vector3.ZERO, Vector3.ONE, true)


## A rounded pack with a front pocket, and a strap over each shoulder.
func add_backpack() -> void:
	var canvas := Color(0.18, 0.2, 0.17)
	var bag := CapsuleMesh.new()
	bag.radius = 0.08
	bag.height = 0.36
	attach("spine_03", bag, canvas, Vector3(0, 1.29, -0.18), Vector3.ZERO, Vector3(1.6, 1.0, 0.9))
	attach("spine_03", bag, canvas.lightened(0.08), Vector3(0, 1.23, -0.245), Vector3.ZERO, Vector3(1.2, 0.55, 0.45))
	for side: float in [-0.1, 0.1]:
		attach("spine_03", box(Vector3(0.035, 0.02, 0.2)), canvas.darkened(0.4), Vector3(side, EYE_HEIGHT[female] - 0.22, -0.04))
		attach("spine_03", box(Vector3(0.035, 0.2, 0.015)), canvas.darkened(0.4), Vector3(side, EYE_HEIGHT[female] - 0.33, 0.085),
				Vector3(-0.12, 0, 0))


## Where a bone sits on the body standing straight, in the body's own space.
func rest_position(bone_name: String) -> Vector3:
	return (skeleton.transform * skeleton.get_bone_global_rest(skeleton.find_bone(bone_name))).origin


## A rod on a bone, from one point of the standing body to another.
func attach_limb(bone_name: String, from: Vector3, to: Vector3, radius: float, color: Color, glow := false) -> void:
	var turn := Basis(Quaternion(Vector3.UP, (to - from).normalized())).get_euler()
	attach(bone_name, cylinder(radius, from.distance_to(to)), color, (from + to) / 2.0, turn, Vector3.ONE, glow)


## Puts a mesh on a bone. The position and turn are given in the body's own space
## (metres, standing straight, facing +Z), which is easier to picture than bone space.
func attach(bone_name: String, mesh: Mesh, color: Color, position_on_body: Vector3,
		turn := Vector3.ZERO, size := Vector3.ONE, glow := false) -> MeshInstance3D:
	var bone := skeleton.find_bone(bone_name)
	var attachment := BoneAttachment3D.new()
	attachment.bone_idx = bone
	skeleton.add_child(attachment)

	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = cloth(color, glow)
	var bone_on_body := skeleton.transform * skeleton.get_bone_global_rest(bone)
	var wanted := Transform3D(Basis.from_euler(turn).scaled(size), position_on_body)
	part.transform = bone_on_body.affine_inverse() * wanted
	attachment.add_child(part)
	return part


func sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 20
	mesh.rings = 10
	return mesh


func box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


func cylinder(radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 1
	return mesh


func add_hair() -> void:
	var top := 1.70 if not female else 1.65
	match hair:
		"mohawk":
			# A tall crest of spikes from the forehead to the back of the head; the sides are shaved.
			for i in 7:
				var z := 0.07 - i * 0.03
				var height := 0.16 - absf(i - 2.5) * 0.015
				var spike := CylinderMesh.new()
				spike.top_radius = 0.0
				spike.bottom_radius = 0.035
				spike.height = height
				spike.radial_segments = 8
				spike.rings = 1
				attach("Head", spike, hair_color, Vector3(0, top + 0.08 + height * 0.4, z), Vector3(-0.25 - i * 0.12, 0, 0),
						Vector3(0.6, 1.0, 1.0), hair_glow)
		"twin_tails":
			add_hair_model("Hair_Buns")
			for side in [-1.0, 1.0]:
				attach("Head", cylinder(0.035, 0.42), hair_color, Vector3(side * 0.11, top - 0.12, -0.06), Vector3(0, 0, side * 0.15),
						Vector3.ONE, hair_glow)
		"beanie":
			attach("Head", sphere(0.105), hair_color, Vector3(0, top + 0.045, -0.03), Vector3.ZERO, Vector3(1.0, 0.85, 1.1))
			attach("Head", cylinder(0.104, 0.035), hair_color.darkened(0.2), Vector3(0, top - 0.005, -0.03))
		"helmet":
			attach("Head", sphere(0.125), hair_color, Vector3(0, top - 0.005, -0.02), Vector3.ZERO, Vector3(1.0, 1.05, 1.1))
			attach("Head", box(Vector3(0.2, 0.035, 0.02)), seam_color, Vector3(0, top - 0.01, 0.11), Vector3.ZERO, Vector3.ONE, true)
		"none":
			pass
		_:
			add_hair_model(HAIR_MODELS[hair][1 if female else 0])


## Puts one of the hair models on the head, coloured with hair_color.
func add_hair_model(model_name: String) -> void:
	var offset := Vector3.ZERO
	var made_for_female := model_name in FEMALE_HAIR
	if female and not made_for_female:
		offset = FEMALE_HEAD_OFFSET
	elif made_for_female and not female:
		offset = -FEMALE_HEAD_OFFSET
	var bone := skeleton.find_bone("Head")
	var attachment := BoneAttachment3D.new()
	attachment.bone_idx = bone
	skeleton.add_child(attachment)
	var model: Node3D = load_model(HAIR_FOLDER % model_name).instantiate()
	var bone_on_body := skeleton.transform * skeleton.get_bone_global_rest(bone)
	model.transform = bone_on_body.affine_inverse() * Transform3D(Basis.IDENTITY, offset) * model.transform
	attachment.add_child(model)
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D"):
		var material: StandardMaterial3D = part.mesh.surface_get_material(0).duplicate()
		material.albedo_color = hair_color.lightened(0.35)
		if hair_glow:
			material.emission_enabled = true
			material.emission = hair_color
			material.emission_energy_multiplier = 1.2
		part.set_surface_override_material(0, material)


## The body's own mesh, which clothing layers are shaped and skinned from.
func get_body_mesh() -> MeshInstance3D:
	for part: MeshInstance3D in skeleton.find_children("*", "MeshInstance3D", false):
		if part.name.to_lower().begins_with("superhero"):
			return part
	return null


## Puts on a mesh that bends with the body.
func wear(mesh: ArrayMesh, material: Material) -> MeshInstance3D:
	var body_mesh := get_body_mesh()
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.transform = body_mesh.transform
	part.skin = body_mesh.skin
	skeleton.add_child(part)
	part.skeleton = NodePath("..")
	return part


## A tube hanging from the hips, such as a skirt or the tails of a coat.
func wear_hanging(rings: Array, gap: float, color: Color) -> MeshInstance3D:
	var body_mesh := get_body_mesh()
	var to_mesh := (skeleton.transform * body_mesh.transform).affine_inverse()
	return wear(Clothing.hang_from_hips(Clothing.wrap(rings, gap), body_mesh.skin, to_mesh), cloth(color))


func cloth(color: Color, glow := false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.65
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.rim_enabled = true
	material.rim = 0.25
	if glow:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 3.0
	return material


## Raises the right hand and puts an umbrella in it.
func add_umbrella() -> void:
	var arm := ArmPose.new()
	arm.aims = {
		"upperarm_r": ["lowerarm_r", Vector3(-0.15, -0.9, 0.3)],
		"lowerarm_r": ["hand_r", Vector3(0.25, 0.75, 0.6)],
	}
	skeleton.add_child(arm)
	# Held upright, so it goes on the body rather than the swinging hand.
	var canopy := MeshInstance3D.new()
	canopy.mesh = Clothing.wrap([[2.2, 0.01, 0.01], [2.13, 0.33, 0.33], [1.99, 0.56, 0.56]])
	canopy.material_override = cloth(accent_color)
	canopy.position = Vector3(-0.14, 0, 0.16)
	body.add_child(canopy)
	var handle := MeshInstance3D.new()
	handle.mesh = cylinder(0.012, 1.0)
	handle.material_override = cloth(Color(0.3, 0.3, 0.34))
	handle.position = Vector3(-0.17, 1.7, 0.27)
	body.add_child(handle)


func add_gear(item: String) -> void:
	var eye_height: float = EYE_HEIGHT[female]
	match item:
		"goggles":
			# Pushed up on the forehead, the way Jax wears them in the workshop.
			attach("Head", box(Vector3(0.21, 0.025, 0.04)), Color(0.15, 0.12, 0.1), Vector3(0, eye_height + 0.085, 0.03))
			for side in [-1.0, 1.0]:
				attach("Head", cylinder(0.028, 0.03), Color(1, 0.6, 0.15), Vector3(side * 0.045, eye_height + 0.09, 0.065),
						Vector3(PI / 2, 0, 0), Vector3.ONE, true)
		"glasses":
			for side in [-1.0, 1.0]:
				attach("Head", cylinder(0.022, 0.008), Color(0.7, 0.75, 0.8), Vector3(side * 0.034, eye_height + 0.005, 0.095),
						Vector3(PI / 2, 0, 0))
		"visor":
			attach("Head", box(Vector3(0.2, 0.035, 0.03)), seam_color, Vector3(0, eye_height - 0.01, 0.085), Vector3.ZERO, Vector3.ONE, true)
		"coat":
			# A long coat: a flared skirt from the waist down to the knees.
			var skirt := CylinderMesh.new()
			skirt.top_radius = 0.17
			skirt.bottom_radius = 0.26
			skirt.height = 0.6
			coat_skirt = attach("pelvis", skirt, top_color, Vector3(0, 0.72, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.75))
		"shoulder_pads":
			for side in ["l", "r"]:
				var x := 0.2 if side == "l" else -0.2
				attach("upperarm_" + side, sphere(0.09), top_color.lightened(0.1), Vector3(x, 1.5, -0.03), Vector3.ZERO, Vector3(1.2, 0.7, 1.1))
		"hydraulic_arm":
			# Corso Vey's right arm: pistons along the forearm and a heavy clamp for a hand.
			attach("lowerarm_r", cylinder(0.05, 0.3), Color(0.25, 0.26, 0.28), Vector3(-0.6, 1.44, -0.07), Vector3(0, 0, PI / 2))
			attach("lowerarm_r", cylinder(0.02, 0.32), Color(0.75, 0.75, 0.78), Vector3(-0.6, 1.49, -0.07), Vector3(0, 0, PI / 2))
			attach("hand_r", box(Vector3(0.14, 0.11, 0.12)), Color(0.2, 0.21, 0.23), Vector3(-0.82, 1.43, -0.07))
			attach("upperarm_r", cylinder(0.008, 0.25), Color(1, 0.15, 0.6), Vector3(-0.3, 1.5, 0.0), Vector3(0, 0, PI / 2), Vector3.ONE, true)
		"headset":
			# A pit engineer's headset: a band over the head and a microphone at the mouth.
			var black := Color(0.1, 0.1, 0.12)
			attach("Head", box(Vector3(0.1, 0.014, 0.03)), black, Vector3(0, eye_height + 0.125, -0.02))
			for side: float in [-1.0, 1.0]:
				attach("Head", box(Vector3(0.014, 0.13, 0.03)), black, Vector3(side * 0.072, eye_height + 0.07, -0.02),
						Vector3(0, 0, side * 0.42))
				attach("Head", box(Vector3(0.022, 0.065, 0.055)), black, Vector3(side * 0.092, eye_height - 0.01, -0.02))
			attach("Head", box(Vector3(0.01, 0.01, 0.12)), black, Vector3(0.082, eye_height - 0.075, 0.04))
		"chest_plate":
			# A Warden robot's armoured chest, with its Helix cell glowing in the middle.
			attach("spine_03", box(Vector3(0.36, 0.3, 0.12)), top_color.lightened(0.1), Vector3(0, 1.32, 0.09))
			attach("spine_03", cylinder(0.04, 0.02), seam_color, Vector3(0, 1.32, 0.155), Vector3(PI / 2, 0, 0), Vector3.ONE, true)
		"apron":
			# A negative depth turns the tube round, so it wraps the front and is open behind.
			wear_hanging([[1.32, 0.13, -0.15], [1.05, 0.19, -0.17], [0.6, 0.23, -0.2]], 4.0, Color(0.6, 0.56, 0.48))
		"backpack":
			add_backpack()
		"jacket", "long_coat":
			var jacket := ShaderMaterial.new()
			jacket.shader = JACKET_SHADER
			jacket.set_shader_parameter("jacket_color", jacket_color)
			set_edges(jacket)
			wear(Clothing.jacket(get_body_mesh().mesh, female), jacket)
			if item == "long_coat":
				coat_skirt = wear_hanging([[1.04, 0.19, 0.16], [0.8, 0.25, 0.2], [0.5, 0.29, 0.23]], 0.9, jacket_color)
			# The collar, turned up round the neck.
			attach("neck_01", Clothing.wrap([[0.05, 0.085, 0.085], [-0.03, 0.11, 0.1]], 1.6), jacket_color,
					Vector3(0, eye_height - 0.17, -0.02))
		"skirt":
			wear_hanging([[1.05, 0.165, 0.14], [0.86, 0.24, 0.2], [0.64, 0.27, 0.23]], 0.0, bottom_color)
		"hood":
			attach("Head", Clothing.wrap([[0.16, 0.02, 0.02], [0.13, 0.1, 0.11], [0.03, 0.135, 0.145], [-0.09, 0.12, 0.13],
					[-0.19, 0.15, 0.13]], 2.0), jacket_color, Vector3(0, eye_height, -0.015))
		"scarf":
			attach("neck_01", Clothing.wrap([[0.045, 0.07, 0.07], [0.0, 0.105, 0.105], [-0.05, 0.09, 0.09]]), accent_color,
					Vector3(0, eye_height - 0.17, -0.01))
			attach("spine_03", box(Vector3(0.09, 0.3, 0.02)), accent_color, Vector3(0.06, eye_height - 0.36, 0.15),
					Vector3(0, 0, 0.08))
		"bag":
			attach("pelvis", box(Vector3(0.12, 0.22, 0.28)), jacket_color.lightened(0.15), Vector3(0.25, 0.98, 0.0))
			attach("spine_02", box(Vector3(0.035, 0.66, 0.012)), Color(0.08, 0.07, 0.06), Vector3(0.05, 1.27, 0.15),
					Vector3(0, 0, -0.55))
		"umbrella":
			add_umbrella()


## Small metal rings and studs on the face, placed from measurements of the head.
func add_piercing(place: String) -> void:
	var eye: float = EYE_HEIGHT[female]
	var metal := Color(0.85, 0.87, 0.9)
	match place:
		"ears":
			for side in [-1.0, 1.0]:
				# Two rings down each ear, with a stud above them.
				attach("Head", torus(0.012), metal, Vector3(side * 0.082, eye - 0.045, -0.018), Vector3(0, PI / 2, PI / 2))
				attach("Head", torus(0.009), metal, Vector3(side * 0.087, eye - 0.025, -0.024), Vector3(0, PI / 2, PI / 2))
				attach("Head", sphere(0.005), seam_color, Vector3(side * 0.091, eye - 0.005, -0.03), Vector3.ZERO, Vector3.ONE, true)
		"nose":
			attach("Head", torus(0.008), metal, Vector3(0.018, eye - 0.045, 0.106), Vector3(0, 0.4, PI / 2))
		"septum":
			attach("Head", torus(0.009), metal, Vector3(0, eye - 0.058, 0.108), Vector3(PI / 2, 0, 0))
		"brow":
			for y in [0.02, 0.035]:
				attach("Head", sphere(0.0045), metal, Vector3(0.045, eye + y, 0.084))
		"lip":
			attach("Head", torus(0.008), metal, Vector3(0.012, eye - 0.085, 0.094), Vector3(0, 0, PI / 2))


func torus(radius: float) -> TorusMesh:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - 0.0025
	mesh.outer_radius = radius
	mesh.rings = 16
	mesh.ring_segments = 6
	return mesh


func set_up_animations() -> void:
	if animation_libraries.is_empty():
		for path in ANIMATION_FILES:
			var source: Node = load(path).instantiate()
			var source_player: AnimationPlayer = source.find_children("*", "AnimationPlayer")[0]
			animation_libraries.append(source_player.get_animation_library(""))
			source.free()

	# The male body comes with its own player; use one player for every body.
	for old_player in body.find_children("*", "AnimationPlayer"):
		old_player.free()
	animation_player = AnimationPlayer.new()
	body.add_child(animation_player)
	animation_player.root_node = animation_player.get_path_to(body)
	animation_player.add_animation_library("", animation_libraries[0])
	animation_player.add_animation_library("more", animation_libraries[1])
	animation_player.animation_finished.connect(_on_animation_finished)
	relaxed_legs = RelaxedLegs.new()
	relaxed_legs.influence = 0.0
	skeleton.add_child(relaxed_legs)
	current_loop = ""
	play_loop(idle_animation)


## Plays a looping animation, blending from the last one. Does nothing if it is already playing.
func play_loop(animation_name: String, blend := 0.2, speed := 1.0) -> void:
	if not animation_player or is_acting:
		return
	if animation_name != current_loop:
		current_loop = animation_name
		animation_player.play(get_animation_path(animation_name), blend)
		var relaxed := 1.0 if animation_name in RELAXED_IDLES else 0.0
		create_tween().tween_property(relaxed_legs, "influence", relaxed, blend)
		# Wait for the position, which is often set just after the person is added.
		update_chair.call_deferred()
	animation_player.speed_scale = speed


## Plays an animation once, then goes back to looping.
func play_action(animation_name: String, blend := 0.1, speed := 1.0) -> void:
	if not animation_player:
		return
	is_acting = true
	current_loop = ""
	relaxed_legs.influence = 0.0
	animation_player.play(get_animation_path(animation_name), blend)
	animation_player.speed_scale = speed


func get_animation_path(animation_name: String) -> String:
	if animation_player.has_animation(animation_name):
		return animation_name
	return "more/" + animation_name


func _on_animation_finished(_animation_name: String) -> void:
	is_acting = false


## Picks idle, walk, jog or sprint from how fast the person is moving.
func animate(speed: float, on_floor: bool, _delta: float) -> void:
	if not on_floor:
		play_loop("Jump", 0.15)
	elif speed < 0.4:
		play_loop(idle_animation)
	elif speed < 2.5:
		play_loop("Walk", 0.2, speed / WALK_SPEED)
	elif speed < 6.0:
		play_loop("Jog_Fwd", 0.2, speed / JOG_SPEED)
	else:
		play_loop("Sprint", 0.2, speed / SPRINT_SPEED)


## A punch for a light attack, a hook or uppercut for a heavy one.
func swing(use_right_arm: bool, heavy: bool) -> void:
	if heavy:
		play_action("Melee_Hook" if use_right_arm else "Melee_Uppercut", 0.08, 1.3)
	else:
		play_action("Punch_Cross" if use_right_arm else "Punch_Jab", 0.05, 1.5)


func guard() -> void:
	play_action("Idle_Shield_Break", 0.05, 2.0)


## A chair under anyone in a seated pose. Someone placed higher than half a metre
## is sitting up on something already, such as a bench, so gets no chair.
func update_chair() -> void:
	var seated := current_loop.begins_with("Sitting") and bring_chair and position.y < 0.5
	if seated and not chair:
		chair = Furniture.make("chair", 0.9, Color(0.45, 0.42, 0.4))
		# The seat goes under the hips, which sit a third of a metre behind the feet.
		chair.position = Vector3(0, 0, 0.3)
		add_child(chair)
	if chair:
		chair.visible = seated
	fit_clothes_to_seat()


## A long coat's stiff skirt would poke down through the seat, so it's put away while sitting.
func fit_clothes_to_seat() -> void:
	if is_instance_valid(coat_skirt):
		coat_skirt.visible = not current_loop.begins_with("Sitting")


## For cutscenes and NPCs: stands still in a pose such as "Idle_Talking" or "Sitting_Idle".
func set_pose(animation_name: String) -> void:
	is_acting = false
	idle_animation = animation_name
	play_loop(animation_name)
