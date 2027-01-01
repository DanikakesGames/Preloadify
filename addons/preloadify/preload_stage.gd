class_name PreloadStage
extends Node
## The hidden view that Preloadify draws in, set up like the game's own window so that the same shaders get built.
## Has a camera and a light of each kind. Its world is its own, so nothing in it touches the game.

const SIZE := Vector2i(512, 512)

var list: PreloadList
## Moves the camera to fit each thing, for the debug view
var close_up := false

var _view: SubViewport
var _camera: Camera3D
var _environment: Environment
## The same world again on a clear background, if the list asks for it
var _clear_view: SubViewport
var _light_2d: PointLight2D


func _ready() -> void:
	_view = _make_view()
	_match_window(_view, get_tree().root)
	if close_up:
		_view.size = SIZE * 2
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


func get_picture() -> Texture2D:
	return _view.get_texture()


## Draws `items` for a few frames, or for `seconds` if that's longer, then frees them
func draw(items: Array[PreloadItem], seconds := 0.0) -> void:
	var started := Time.get_ticks_msec()
	for item in items:
		_view.add_child(item.node)
		item.shown()
		if item.environment != null:
			_camera.environment = item.environment
		if close_up:
			_fit_3d(item.node)
			_fit_2d(item.node)
	for frame in maxi(list.frames, 2):
		# Lit from halfway, so 2D things are drawn both unlit and lit
		_light_2d.enabled = list.lights_2d and frame >= maxi(list.frames, 2) / 2
		await RenderingServer.frame_post_draw
	while Time.get_ticks_msec() - started < seconds * 1000.0:
		await RenderingServer.frame_post_draw
	_camera.environment = _environment
	for item in items:
		if is_instance_valid(item.node):
			item.node.queue_free()


func _fit_3d(root: Node) -> void:
	var bounds := AABB()
	for part in PreloadItem.everything_in(root):
		if part is GeometryInstance3D:
			var box := (part as GeometryInstance3D).get_aabb()
			if part is GPUParticles3D or part is CPUParticles3D:
				# They fly further than they say
				box = box.merge(AABB(Vector3.ONE * -2.0, Vector3.ONE * 4.0))
			box = (part as GeometryInstance3D).global_transform * box
			bounds = box if bounds.size == Vector3.ZERO else bounds.merge(box)
	var radius := maxf(bounds.size.length() * 0.5, 0.1)
	var distance := radius * 1.1 / sin(deg_to_rad(_camera.fov * 0.5))
	_camera.far = maxf(distance + radius * 2.0, 100.0)
	_camera.look_at_from_position(bounds.get_center() + Vector3(0.4, 0.4, 1.0).normalized() * distance, bounds.get_center())


func _fit_2d(root: Node) -> void:
	var bounds := Rect2()
	for part in PreloadItem.everything_in(root):
		var box := Rect2()
		if part is Control:
			box = (part as Control).get_global_rect()
		elif part is TileMapLayer:
			# These have already been shrunk to fit
			box = Rect2(Vector2.ZERO, SIZE)
		elif part is Sprite2D or part is AnimatedSprite2D:
			box = (part as Node2D).global_transform * (Rect2(-32.0, -32.0, 64.0, 64.0) if part is AnimatedSprite2D
					else (part as Sprite2D).get_rect())
		elif part is Node2D:
			box = (part as Node2D).global_transform * Rect2(-100.0, -100.0, 200.0, 200.0)
		if box.has_area():
			bounds = bounds.merge(box) if bounds.has_area() else box
	if !bounds.has_area():
		return
	var room := Vector2(_view.size)
	var fit := minf(minf(room.x / bounds.size.x, room.y / bounds.size.y) * 0.9, 6.0)
	_view.canvas_transform = Transform2D(0.0, Vector2.ONE * fit, 0.0, room * 0.5 - bounds.get_center() * fit)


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
