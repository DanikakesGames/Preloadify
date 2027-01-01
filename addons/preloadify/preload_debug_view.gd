class_name PreloadDebugView
extends ColorRect
## Covers a loading screen with a close look at each asset as it's drawn, and a list of how many shaders each one built.
## PreloadScreen adds it when its Debug View is on.

const WARNING := Color(1.0, 0.45, 0.4)
const QUIET := Color(1.0, 1.0, 1.0, 0.5)

var job: PreloadJob

var _picture := TextureRect.new()
var _name := Label.new()
var _log := VBoxContainer.new()
## Shaders built before the current asset was first drawn, or -1 when it hasn't been drawn
var _before := -1
var _total := 0


func _init(the_job: PreloadJob) -> void:
	job = the_job
	job.drawing.connect(_on_drawing)
	job.progressed.connect(_on_progressed)


func _ready() -> void:
	color = Color(0.09, 0.09, 0.11)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var rows := VBoxContainer.new()
	rows.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	add_child(rows)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override(&"separation", 24)
	rows.add_child(columns)
	# The newest line stays at the bottom, and old ones run off the top
	var window := Control.new()
	window.clip_contents = true
	window.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(window)
	_log.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_log.grow_vertical = Control.GROW_DIRECTION_BEGIN
	window.add_child(_log)
	_picture.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_picture.size_flags_stretch_ratio = 2.0
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	columns.add_child(_picture)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.add_theme_font_size_override(&"font_size", 20)
	rows.add_child(_name)


func _on_drawing(asset: String) -> void:
	_picture.texture = job.get_picture()
	_name.text = asset
	if _before < 0:
		_before = PreloadJob.count_shaders()


func _on_progressed(_ratio: float, asset: String) -> void:
	if asset == "":
		print("Preloadify: %d shaders built in all" % _total)
		_picture.texture = null
		return
	if job.failed.has(asset):
		_add_line(asset, "couldn't load", WARNING)
	elif _before < 0:
		_add_line(asset, "loaded", QUIET)
	else:
		var built := PreloadJob.count_shaders() - _before
		_total += built
		_add_line(asset, "drawn, %d shaders" % built, Color.WHITE if built > 0 else QUIET)
	_before = -1


func _add_line(asset: String, what: String, line_color: Color) -> void:
	print("Preloadify: %s: %s" % [asset, what])
	var line := Label.new()
	line.text = "%s: %s" % [asset.get_file(), what]
	line.modulate = line_color
	line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_log.add_child(line)
