class_name PreloadScreen
extends CanvasLayer
## A ready-made loading screen. Make preload_screen.tscn (or a scene that inherits it) your main scene, pick a list
## and the scene to open next, and it does the rest. Or add it over your game and wait for its done signal.

signal done

## What to preload
@export var list: PreloadList
## The scene to open afterwards. It's loaded along with the rest. Leave it empty to stay in the current scene.
@export_file("*.tscn", "*.scn") var next_scene := ""
@export var message := "Loading..."
## Shows which asset it's on, which helps while you're setting up
@export var show_asset_names := false
## The shortest time the screen stays up, in seconds
@export var shortest_time := 1.0
@export var fade_time := 0.4
@export_group("Debug")
## Shows each asset up close as it's drawn, and how many shaders it built. Exported release builds ignore it.
@export var debug_view := false
## How long each thing stays in view, in seconds
@export_range(0.0, 5.0, 0.05, "or_greater") var debug_seconds := 0.3

var _target := 0.0

@onready var _screen: Control = %Screen
@onready var _bar: ProgressBar = %Bar
@onready var _message: Label = %Message
@onready var _asset: Label = %Asset


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_message.text = message
	_asset.visible = show_asset_names
	_asset.text = ""
	_run()


func _run() -> void:
	# The screen has to be up before the heavy work starts
	await _drawn()
	await _drawn()
	var started := Time.get_ticks_msec()
	var next := PreloadEntry.create(next_scene).get_asset_path() if next_scene != "" else ""
	var job := Preloadify.start(list, PackedStringArray([next]) if next != "" else PackedStringArray())
	job.progressed.connect(_on_progressed)
	if debug_view and OS.is_debug_build():
		job.debug = true
		job.debug_seconds = debug_seconds
		_screen.add_child(PreloadDebugView.new(job))
	await job.finished
	while _bar.value < 0.99 or Time.get_ticks_msec() - started < shortest_time * 1000.0:
		await get_tree().process_frame
	if next != "":
		var scene := Preloadify._loaded.get(next) as PackedScene
		if scene != null:
			# Stays on top while the next scene appears underneath
			if get_tree().current_scene == self:
				get_tree().current_scene = null
			if get_parent() != get_tree().root:
				reparent(get_tree().root)
			get_tree().change_scene_to_packed(scene)
			await get_tree().process_frame
			await _drawn()
		# The game holds on to its own scene from here
		Preloadify.release(next)
	var fade := create_tween()
	fade.tween_property(_screen, "modulate:a", 0.0, fade_time)
	await fade.finished
	done.emit()
	queue_free()


func _on_progressed(ratio: float, asset: String) -> void:
	_target = ratio
	if asset != "":
		_asset.text = asset.get_file()


func _process(delta: float) -> void:
	_bar.value = move_toward(lerpf(_bar.value, _target, 1.0 - exp(-delta * 10.0)), _target, delta * 0.1)


## Waits for the next frame to be drawn. With no window nothing ever is, so it waits a frame instead.
func _drawn() -> void:
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw
