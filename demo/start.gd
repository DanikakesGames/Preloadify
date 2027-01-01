extends Control
## Opens the demo with or without preloading, to compare the two

const GAME := "res://demo/demo.tscn"


@onready var _debug: CheckBox = $Rows/Debug


func _on_with_pressed() -> void:
	var screen: PreloadScreen = load("res://addons/preloadify/preload_screen.tscn").instantiate()
	screen.list = load("res://demo/preload_list.tres")
	screen.next_scene = GAME
	screen.show_asset_names = true
	screen.debug_view = _debug.button_pressed
	screen.debug_seconds = 1.0
	add_child(screen)


func _on_without_pressed() -> void:
	get_tree().change_scene_to_file(GAME)
