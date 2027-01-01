class_name PreloadStage
extends Node
## The hidden view that Preloadify draws in, set up like the game's own window so that the same shaders get built.
## Has a camera and a light of each kind. Its world is its own, so nothing in it touches the game.

const SIZE := Vector2i(512, 512)

var list: PreloadList

var _view: SubViewport
var _camera: Camera3D
var _environment: Environment
## The same world again on a clear background, if the list asks for it
var _clear_view: SubViewport
var _light_2d: PointLight2D


func _ready() -> void:
	_view = _make_view()
	_match_window(_view, get_tree().root)
	_view.own_world_3d = true
	_camera = _view.get_camera_3d()
	_environment = list.environment
	if _environment == null:
		var path: String = ProjectSettings.get_setting("rendering/environment/defaults/default_environment", "")
		_environment = load(path) if path != "" and ResourceLoader.exists(path) else Environment.new()
	_camera.environment = _environment
	_add_lights()
	if list.clear_background:
		_clear_view = _make_view()
		_clear_view.transparent_bg = true
		_clear_view.msaa_3d = list.clear_background_msaa
		_clear_view.world_3d = _view.world_3d
		if _clear_view.world_3d == null:
			_clear_view.world_3d = _view.find_world_3d()


## Draws `items` for a few frames, then frees them
func draw(items: Array[PreloadItem]) -> void:
	for item in items:
		_view.add_child(item.node)
		item.shown()
		if item.environment != null:
			_camera.environment = item.environment
	for frame in maxi(list.frames, 2):
		# Lit from halfway, so 2D things are drawn both unlit and lit
		_light_2d.enabled = list.lights_2d and frame >= maxi(list.frames, 2) / 2
		await RenderingServer.frame_post_draw
	_camera.environment = _environment
	for item in items:
		if is_instance_valid(item.node):
			item.node.queue_free()


func _make_view() -> SubViewport:
	var view := SubViewport.new()
	view.size = SIZE
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.gui_disable_input = true
	view.gui_embed_subwindows = true
	view.audio_listener_enable_2d = false
	view.audio_listener_enable_3d = false
	add_child(view)
	var camera := Camera3D.new()
	camera.cull_mask = 0xFFFFF
	view.add_child(camera)
	camera.current = true
	return view


## Copies every setting that changes which shaders are needed
static func _match_window(view: SubViewport, window: Window) -> void:
	for property in ["msaa_2d", "msaa_3d", "screen_space_aa", "use_taa", "use_debanding", "use_hdr_2d", "transparent_bg",
			"scaling_3d_mode", "scaling_3d_scale", "positional_shadow_atlas_size", "positional_shadow_atlas_16_bits",
			"canvas_item_default_texture_filter", "vrs_mode"]:
		view.set(property, window.get(property))


func _add_lights() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45.0, 30.0, 0.0)
	var omni := OmniLight3D.new()
	omni.omni_range = 50.0
	var spot := SpotLight3D.new()
	spot.spot_range = 50.0
	for light: Light3D in [sun, omni, spot]:
		light.shadow_enabled = true
		_view.add_child(light)
	var white := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	white.fill(Color.WHITE)
	_light_2d = PointLight2D.new()
	_light_2d.texture = ImageTexture.create_from_image(white)
	_light_2d.texture_scale = 256.0
	_light_2d.range_layer_min = -512
	_light_2d.range_layer_max = 512
	_light_2d.range_item_cull_mask = 0xFFFFF
	_light_2d.enabled = false
	_view.add_child(_light_2d)
