@tool
extends RefCounted
## Finds what in a project is likely to need preloading: everything that draws with its own shader or particles.

const PARTICLES := "Particle effects"
const SHADERS := "Shaders"
const MATERIALS := "Materials"
const SCENES := "Scenes with their own materials"
const MODELS := "Imported models"
## Off to begin with, since most games have many
const OFF_AT_FIRST := [MODELS]

const PARTICLE_NODES := ["GPUParticles3D", "GPUParticles2D", "CPUParticles3D", "CPUParticles2D"]
const MATERIAL_PROPERTIES := ["material", "material_override", "material_overlay", "process_material"]


## Everything found, as group -> paths. Leaves out `skip` and the addons folder.
static func scan(skip: Array) -> Dictionary:
	var found := {PARTICLES: [], SHADERS: [], MATERIALS: [], SCENES: [], MODELS: []}
	_scan_folder(EditorInterface.get_resource_filesystem().get_filesystem(), skip, found)
	return found


static func _scan_folder(folder: EditorFileSystemDirectory, skip: Array, found: Dictionary) -> void:
	if folder == null or folder.get_path() == "res://addons/":
		return
	for i in folder.get_file_count():
		var path := folder.get_file_path(i)
		if path in skip:
			continue
		var group := group_of(path, folder.get_file_type(i))
		if group != "":
			found[group].append(path)
	for i in folder.get_subdir_count():
		_scan_folder(folder.get_subdir(i), skip, found)


static func group_of(path: String, type: String) -> String:
	if type in ["Shader", "VisualShader"]:
		return SHADERS
	if type == "PackedScene":
		return _group_of_scene(path)
	return MATERIALS if ClassDB.is_parent_class(type, "Material") else ""


static func _group_of_scene(path: String) -> String:
	if path.get_extension() not in ["tscn", "scn"]:
		return MODELS
	var scene := ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_REUSE) as PackedScene
	if scene == null:
		return ""
	var state := scene.get_state()
	var group := ""
	for node in state.get_node_count():
		if String(state.get_node_type(node)) in PARTICLE_NODES:
			return PARTICLES
		for i in state.get_node_property_count(node):
			var property := String(state.get_node_property_name(node, i))
			if property in MATERIAL_PROPERTIES or property.begins_with("surface_material_override/"):
				group = SCENES
	return group
