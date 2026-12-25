extends RefCounted
## Turns a Person into a still mesh with few triangles, coloured vertex by vertex, so that
## grandstands can hold thousands of them. They keep the person's own body, hair and clothes.

const ArmPose := preload("res://characters/arm_pose.gd")
const PersonScript := preload("res://characters/person.gd")
const SHADER := """
shader_type spatial;
render_mode cull_disabled;

// How high the cheering ones hop, in metres.
uniform float hop = 0.0;

void vertex() {
	VERTEX.y += max(sin(TIME * 6.0 + float(INSTANCE_ID) * 2.4), 0.0) * hop;
}

void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(2.2));
	// Vertices with no alpha glow, such as neon hair and visors.
	// A little light of their own too, so the crowd still reads at night.
	EMISSION = ALBEDO * ((1.0 - COLOR.a) * 2.0 + 0.35);
	ROUGHNESS = 0.75;
	RIM = 0.25;
}
"""

## Each source mesh's triangles, thinned out, by [mesh, how many to keep].
static var thinned := {}


static func material(hop: float) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = SHADER
	var crowd := ShaderMaterial.new()
	crowd.shader = shader
	crowd.set_shader_parameter("hop", hop)
	return crowd


## The person as they stand now, keeping about `detail` of each part's triangles.
## The person must be in the tree.
static func bake(person: PersonScript, arms_up: bool, detail: float) -> ArrayMesh:
	var skeleton := person.skeleton
	person.animation_player.seek(0.5, true)
	if arms_up:
		for side: Array in [["r", -1.0], ["l", 1.0]]:
			ArmPose.aim(skeleton, "upperarm_" + side[0], "lowerarm_" + side[0], Vector3(side[1] * 0.6, 0.8, 0))
			ArmPose.aim(skeleton, "lowerarm_" + side[0], "hand_" + side[0], Vector3(side[1] * 0.2, 1.0, 0.2))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var to_person := person.body.transform * skeleton.transform
	for part: MeshInstance3D in skeleton.find_children("*", "MeshInstance3D", true, false):
		# A jacket would poke in and out of the body with so few triangles, so the body is
		# painted with it instead.
		if part.material_override is ShaderMaterial:
			continue
		if part.get_parent() == skeleton:
			add_skinned(surface, person, part, to_person, detail)
		else:
			# Hair and gear ride on one bone.
			var place := part.transform
			var node: Node3D = part.get_parent()
			while not node is BoneAttachment3D:
				place = node.transform * place
				node = node.get_parent()
			var bone := skeleton.get_bone_global_pose((node as BoneAttachment3D).bone_idx)
			add_rigid(surface, part, to_person * bone * place, detail)
	return surface.commit()


static func add_skinned(surface: SurfaceTool, person: PersonScript, part: MeshInstance3D, to_person: Transform3D,
		detail: float) -> void:
	var skeleton := person.skeleton
	var arrays := part.mesh.surface_get_arrays(0)
	var poses: Array[Transform3D] = []
	for bind in part.skin.get_bind_count():
		var bone := skeleton.find_bone(part.skin.get_bind_name(bind))
		poses.append(to_person * skeleton.get_bone_global_pose(bone) * part.skin.get_bind_pose(bind))
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var influences := bones.size() / vertices.size()
	var is_body := part.name.to_lower().begins_with("superhero")
	var paint := part.material_override as StandardMaterial3D
	for i in get_triangles(part.mesh, detail):
		var at := Vector3.ZERO
		var normal := Vector3.ZERO
		for j in influences:
			var weight := weights[i * influences + j]
			if weight > 0.0:
				var pose := poses[bones[i * influences + j]]
				at += pose * vertices[i] * weight
				normal += pose.basis * normals[i] * weight
		var color := Color(0.12, 0.08, 0.07)
		if is_body:
			color = get_body_color(person, arrays, i)
		elif paint:
			color = paint.albedo_color
		elif part.name == "Eyebrows":
			color = person.hair_color
		surface.set_color(color)
		surface.set_normal(normal.normalized())
		surface.add_vertex(at)


static func add_rigid(surface: SurfaceTool, part: MeshInstance3D, place: Transform3D, detail: float) -> void:
	var arrays := part.mesh.surface_get_arrays(0)
	var paint := part.material_override as StandardMaterial3D
	if not paint:
		paint = part.get_surface_override_material(0) as StandardMaterial3D
	var color := paint.albedo_color
	if part.name.begins_with("Hair"):
		color = color.darkened(0.3)
	color.a = 0.0 if paint.emission_enabled else 1.0
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in get_triangles(part.mesh, detail):
		surface.set_color(color)
		surface.set_normal((place.basis * normals[i]).normalized())
		surface.add_vertex(place * vertices[i])


## The colour person.gdshader gives a vertex of the body.
static func get_body_color(person: PersonScript, arrays: Array, i: int) -> Color:
	var standing: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
	var at := Vector3(standing[i * 4], standing[i * 4 + 1], standing[i * 4 + 2])
	match PersonScript.region_at(at, person.female):
		PersonScript.REGION_SKIN:
			return person.skin_color
		PersonScript.REGION_SLEEVE:
			var covered: bool = "jacket" in person.gear or "long_coat" in person.gear
			return person.jacket_color if covered else person.sleeve_color
		PersonScript.REGION_HAND:
			return person.hand_color
		PersonScript.REGION_BOTTOM:
			return person.bottom_color
		PersonScript.REGION_SHOE:
			return person.shoe_color
	var accent: bool = person.top_pattern == "split" and at.x > 0.0 \
			or person.top_pattern in ["stripe", "chevron"] and at.y > 1.25 and at.y < 1.37
	if "jacket" in person.gear or "long_coat" in person.gear:
		return person.jacket_color
	return person.accent_color if accent else person.top_color


## The mesh's triangle list, thinned to about `detail` of the original.
static func get_triangles(mesh: Mesh, detail: float) -> PackedInt32Array:
	var key := [mesh, detail]
	if thinned.has(key):
		return thinned[key]
	var arrays := mesh.surface_get_arrays(0)
	var triangles: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var wanted := maxi(int(triangles.size() * detail), 60)
	if triangles.size() > wanted:
		var importer := ImporterMesh.new()
		var flags: int = (mesh as ArrayMesh).surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS \
				if mesh is ArrayMesh else 0
		importer.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, null, "", flags)
		importer.generate_lods(60.0, 60.0, [])
		for i in importer.get_surface_lod_count(0):
			triangles = importer.get_surface_lod_indices(0, i)
			if triangles.size() <= wanted:
				break
	thinned[key] = triangles
	return triangles
