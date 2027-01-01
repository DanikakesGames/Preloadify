class_name Preloadify
extends RefCounted
## Loads assets and builds their shaders ahead of time.
##
## [codeblock]
## await Preloadify.run(preload("res://preload_list.tres"))
## [/codeblock]
## For a progress bar, use start() and connect to the job's progressed signal, or use the ready-made PreloadScreen.

## Everything kept in memory: path -> resource
static var _loaded: Dictionary = {}
## Bare materials and shaders, held so that Godot doesn't throw their built shaders away: id -> resource
static var _shaders: Dictionary = {}


## Preloads everything in `list`. Await it.
static func run(list: PreloadList) -> void:
	await start(list).finished


## Starts preloading `list` and returns the job, which has progressed and finished signals. `extra_paths` are loaded
## and kept, but not drawn.
static func start(list: PreloadList, extra_paths := PackedStringArray()) -> PreloadJob:
	var job := PreloadJob.new()
	job.list = list
	job.extra_paths = extra_paths
	# Deferred, so that it also works from _ready()
	(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(job)
	return job


static func is_loaded(path: String) -> bool:
	return _loaded.has(path)


## Lets one kept asset go. Its shaders stay built.
static func release(path: String) -> void:
	_loaded.erase(path)


## Lets everything go, built shaders included
static func release_all() -> void:
	_loaded.clear()
	_shaders.clear()


static func _keep(path: String, resource: Resource) -> void:
	_loaded[path] = resource


## Keeps a material's shader built, without keeping its textures in memory
static func _keep_shader(material: Material) -> void:
	while material != null and !_shaders.has(material.get_instance_id()):
		var id := material.get_instance_id()
		if material is ShaderMaterial:
			_shaders[id] = (material as ShaderMaterial).shader
		else:
			var bare := material.duplicate() as Material
			if bare is BaseMaterial3D:
				for texture in BaseMaterial3D.TEXTURE_MAX:
					(bare as BaseMaterial3D).set_texture(texture, null)
			if !(bare is ParticleProcessMaterial or bare is CanvasItemMaterial):
				bare.next_pass = null
			# A copy only holds on to its shader once it has been given an id by the renderer
			bare.get_rid()
			_shaders[id] = bare
		material = material.next_pass
