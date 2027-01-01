@tool
class_name PreloadList
extends Resource
## What Preloadify loads and draws ahead of time. Select one in the FileSystem dock to edit it in the Inspector.

@export var entries: Array[PreloadEntry] = []

@export_group("Looks")
## Materials your game draws over things (material_overlay), such as a highlight. Used by entries with "Overlays" on.
@export var overlays: Array[Material] = []
## Materials your game draws in place of a mesh's own, such as a cloak. Used by entries with "Overlays" on.
@export var overrides: Array[Material] = []
## The environment your game uses. Effects such as reflections and SDFGI change which shaders are needed.
@export var environment: Environment
## Draw 2D things under a Light2D as well
@export var lights_2d := true
## Draw 3D things in a view with a clear background as well, as item previews and small screens often have
@export var clear_background := false
## The smoothing used in that clear view
@export var clear_background_msaa := Viewport.MSAA_DISABLED

@export_group("Speed")
## How many things are drawn at once. Smaller batches move the progress bar more smoothly.
@export_range(1, 64) var batch_size := 8
## How many frames each batch is drawn for
@export_range(2, 10) var frames := 3


## Adds an asset or a folder from code
func add(path: String, keep := PreloadEntry.Keep.LOADED) -> PreloadEntry:
	var entry := PreloadEntry.create(path, keep)
	entries.append(entry)
	return entry
