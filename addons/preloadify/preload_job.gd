class_name PreloadJob
extends Node
## One run of a PreloadList, made by Preloadify.start(). Frees itself when it's done.

## How far along it is, from 0 to 1, and the asset it just finished
signal progressed(ratio: float, asset: String)
signal finished

## How many files load at the same time
const LOADING_AT_ONCE := 8
## The most frames to wait at the end for shaders still building in the background
const SETTLE_FRAMES := 60

var list: PreloadList
## Files to load and keep, but not draw
var extra_paths := PackedStringArray()
## Files that couldn't be loaded
var failed := PackedStringArray()

## What to load, in order: [path, entry], with a null entry for extra_paths
var _queue: Array = []
## How many of the queue have been asked for
var _requested := 0
var _total := 0
var _done := 0
var _stage: PreloadStage


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run()


func _run() -> void:
	_fill_queue()
	# With no window nothing is drawn, so there are no shaders to build
	if list != null and DisplayServer.get_name() != "headless":
		_stage = PreloadStage.new()
		_stage.list = list
		add_child(_stage)
	var waiting: Array[PreloadItem] = []
	var batch := maxi(list.batch_size, 1) if list != null else 1
	while !_queue.is_empty():
		# Each file is asked for once: asking again leaks
		while _requested < mini(LOADING_AT_ONCE, _queue.size()):
			ResourceLoader.load_threaded_request(_queue[_requested][0])
			_requested += 1
		var next: Array = _queue.pop_front()
		_requested -= 1
		var resource := await _load(next[0])
		_done += 1
		if resource == null:
			failed.append(next[0])
			push_warning("Preloadify couldn't load %s" % next[0])
		else:
			var entry := next[1] as PreloadEntry
			if entry == null or entry.keep == PreloadEntry.Keep.LOADED:
				Preloadify._keep(next[0], resource)
			if _stage != null and entry != null:
				waiting.append_array(PreloadItem.make(resource, entry, list))
		while waiting.size() >= batch or (_queue.is_empty() and !waiting.is_empty()):
			await _stage.draw(waiting.slice(0, batch))
			waiting = waiting.slice(batch)
		progressed.emit(float(_done) / _total, next[0])
	if _stage != null:
		await _settle()
	progressed.emit(1.0, "")
	finished.emit()
	queue_free()


func _fill_queue() -> void:
	var added := {}
	if list != null:
		for entry in list.entries:
			if entry == null or !entry.enabled:
				continue
			for path in entry.get_files():
				if !added.has(path):
					added[path] = true
					_queue.append([path, entry])
	for path in extra_paths:
		if !added.has(path):
			added[path] = true
			_queue.append([path, null])
	_total = maxi(_queue.size(), 1)


func _load(path: String) -> Resource:
	while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	# Collected even when it failed, so that nothing is left over
	return ResourceLoader.load_threaded_get(path)


## Waits until Godot has stopped building shaders in the background
func _settle() -> void:
	var before := _built()
	var quiet := 0
	for i in SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
		var now := _built()
		quiet = quiet + 1 if now == before else 0
		before = now
		if quiet >= 3:
			return


static func _built() -> int:
	return (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW)
			+ RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION))
