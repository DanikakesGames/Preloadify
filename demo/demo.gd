extends Node3D
## Shows each effect at the press of a button, and counts the shaders Godot has to build on the spot

## Each effect: its scene, where it goes, and whether it's highlighted
const EFFECTS := {
	"Blob": ["res://demo/effects/blob.tscn", Vector3(-3.0, 0.5, 0.0), false],
	"Highlighted blob": ["res://demo/effects/blob.tscn", Vector3(-1.0, 0.5, 0.0), true],
	"Shiny ring": ["res://demo/effects/shiny.tscn", Vector3(1.0, 0.5, 0.0), false],
	"3D sparks": ["res://demo/effects/sparks_3d.tscn", Vector3(3.0, 0.0, 0.0), false],
	"2D sparks": ["res://demo/effects/sparks_2d.tscn", Vector2(320.0, 220.0), false],
	"2D badge": ["res://demo/effects/badge.tscn", Vector2(960.0, 220.0), false],
}

@onready var _buttons: HBoxContainer = %Buttons
@onready var _report: Label = %Report


func _ready() -> void:
	for effect: String in EFFECTS:
		var button := Button.new()
		button.text = effect
		button.pressed.connect(func():
			button.disabled = true
			_report.text = "Building..."
			var result := await show_effect(effect)
			_report.text = "%s: %d shaders built, longest frame %.1f ms" % [effect, result[0], result[1]])
		_buttons.add_child(button)


## Shows an effect, and returns how many shaders were built on the spot and the longest frame, in milliseconds
func show_effect(effect: String) -> Array:
	var before := _count()
	var node: Node = load(EFFECTS[effect][0]).instantiate()
	node.set("position", EFFECTS[effect][1])
	add_child(node)
	if EFFECTS[effect][2]:
		(node as GeometryInstance3D).material_overlay = load("res://demo/effects/highlight.tres")
	var longest := 0.0
	var last := Time.get_ticks_usec()
	for i in 10:
		await RenderingServer.frame_post_draw
		longest = maxf(longest, (Time.get_ticks_usec() - last) / 1000.0)
		last = Time.get_ticks_usec()
	return [_count() - before, longest]


static func _count() -> int:
	var total := 0
	for kind in [RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS,
			RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH,
			RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE,
			RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW]:
		total += RenderingServer.get_rendering_info(kind)
	return total
