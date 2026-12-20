@tool
extends EditorScenePostImport
## Runs when a city kit piece is imported.
## The kit stores dirt masks in vertex colours; Godot would paint them on as red, so switch that off.


func _post_import(scene: Node) -> Object:
	for mesh_instance: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var mesh := mesh_instance.mesh
		for surface in mesh.get_surface_count():
			var material := mesh.surface_get_material(surface) as BaseMaterial3D
			if material:
				material.vertex_color_use_as_albedo = false
	return scene
