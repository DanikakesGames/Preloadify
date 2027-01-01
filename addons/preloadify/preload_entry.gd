@tool
class_name PreloadEntry
extends Resource
## One asset in a PreloadList: a file of any type, or a folder with everything in it.

enum Keep {
	LOADED, ## Stays in memory, so using it later is instant
	SHADERS_ONLY, ## Only its built shaders stay. Use it for big scenes that you load again later
}

## The file to preload, or a folder ending in "/". Can be a res:// path or a uid://.
@export_file var asset := ""
@export var keep := Keep.LOADED
@export var enabled := true

@export_group("Drawing")
## Also draw it with each of the list's overlays and overrides
@export var with_overlays := false
## Also draw its 3D meshes see-through, for things that fade in or out
@export var see_through := false
## Leave the scene's scripts on while it's drawn. Turn this on if a script makes the look, such as adding materials
## in _ready(). Off, the scene's _ready() and _process() never run.
@export var run_scripts := false
## Changes the scene before it's drawn, without running its scripts
@export var prepare: PreloadPrepare


static func create(path: String, how_to_keep := Keep.LOADED) -> PreloadEntry:
	var entry := PreloadEntry.new()
	entry.asset = path
	entry.keep = how_to_keep
	return entry


func is_folder() -> bool:
	return asset.ends_with("/")


## The asset's res:// path, or "" if its uid is unknown
func get_asset_path() -> String:
	if !asset.begins_with("uid://"):
		return asset
	var id := ResourceUID.text_to_id(asset)
	return ResourceUID.get_id_path(id) if ResourceUID.has_id(id) else ""


## Every file this entry stands for: itself, or everything in its folder
func get_files() -> PackedStringArray:
	var files := PackedStringArray()
	if is_folder():
		_find_files(asset, files)
	elif asset != "":
		var path := get_asset_path()
		files.append(path if path != "" else asset)
	return files


static func _find_files(folder: String, into: PackedStringArray) -> void:
	for file in ResourceLoader.list_directory(folder):
		if file.ends_with("/"):
			_find_files(folder.path_join(file), into)
		elif file.get_extension() not in ["gd", "cs", "gdextension"] and ResourceLoader.exists(folder.path_join(file)):
			into.append(folder.path_join(file))
