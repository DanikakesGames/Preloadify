class_name PreloadItem
extends RefCounted
## One thing to draw: a scene, or a stand-in wearing a material, shader or whatever else an asset holds.

## Far enough that everything counts as in view wherever it is, so big scenes don't need fitting to the camera
const CULL_MARGIN := 16384.0
const ALWAYS_IN_VIEW := Rect2(-16384.0, -16384.0, 32768.0, 32768.0)
const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.,:;!?'\"()+-*/%&@#"

var node: Node
## Drawn with this environment instead of the list's
var environment: Environment


func _init(the_node: Node, the_environment: Environment = null) -> void:
	node = the_node
	environment = the_environment


## Everything to draw for a loaded asset. Empty for assets that only need loading, such as sounds and textures.
static func make(resource: Resource, entry: PreloadEntry, list: PreloadList) -> Array[PreloadItem]:
	var items: Array[PreloadItem] = []
	if resource is PackedScene:
		_add_scene(items, resource, entry, list)
	elif resource is Material:
		if _mode_of(resource) == Shader.MODE_FOG and !_has_fog():
			return items
		Preloadify._keep_shader(resource)
		_add_material(items, resource)
	elif resource is Shader:
		var material := ShaderMaterial.new()
		material.shader = resource
		Preloadify._keep_shader(material)
		_add_material(items, material)
	elif resource is Mesh:
		items.append(PreloadItem.new(_mesh(resource)))
	elif resource is MultiMesh:
		var many := MultiMeshInstance3D.new()
		many.multimesh = resource
		items.append(PreloadItem.new(many))
	elif resource is Environment:
		items.append(PreloadItem.new(_mesh(SphereMesh.new()), resource))
	elif resource is Sky:
		items.append(_with_sky(resource))
	elif resource is Font:
		var label := Label.new()
		label.text = LETTERS
		label.add_theme_font_override(&"font", resource)
		items.append(PreloadItem.new(label))
	elif resource is StyleBox:
		var panel := Panel.new()
		panel.size = Vector2(64.0, 64.0)
		panel.add_theme_stylebox_override(&"panel", resource)
		items.append(PreloadItem.new(panel))
	# Loose meshes and shaders can wear the overlays too
	if entry.with_overlays and resource is Mesh:
		for overlay in list.overlays:
			var mesh := _mesh(resource)
			mesh.material_overlay = overlay
			items.append(PreloadItem.new(mesh))
	return items


static func _add_material(items: Array[PreloadItem], material: Material) -> void:
	match _mode_of(material):
		Shader.MODE_SPATIAL:
			var ball := _mesh(SphereMesh.new())
			ball.material_override = material
			items.append(PreloadItem.new(ball))
		Shader.MODE_CANVAS_ITEM:
			# Once as a plain rectangle and once as a texture, which are drawn differently
			var rect := ColorRect.new()
			rect.size = Vector2(64.0, 64.0)
			rect.material = material
			items.append(PreloadItem.new(rect))
			var sprite := Sprite2D.new()
			sprite.texture = PlaceholderTexture2D.new()
			sprite.material = material
			items.append(PreloadItem.new(sprite))
		Shader.MODE_PARTICLES:
			var in_3d := GPUParticles3D.new()
			in_3d.process_material = material
			in_3d.draw_pass_1 = QuadMesh.new()
			items.append(PreloadItem.new(in_3d))
			var in_2d := GPUParticles2D.new()
			in_2d.process_material = material
			items.append(PreloadItem.new(in_2d))
		Shader.MODE_SKY:
			var sky := Sky.new()
			sky.sky_material = material
			items.append(_with_sky(sky))
		Shader.MODE_FOG when _has_fog():
			var fog := FogVolume.new()
			fog.material = material
			var foggy := Environment.new()
			foggy.volumetric_fog_enabled = true
			items.append(PreloadItem.new(fog, foggy))


## Only Forward+ draws fog volumes
static func _has_fog() -> bool:
	return RenderingServer.get_current_rendering_method() == "forward_plus"


## Which kind of thing a material goes on, as a Shader.Mode
static func _mode_of(material: Material) -> int:
	if material is ShaderMaterial:
		var shader := (material as ShaderMaterial).shader
		return shader.get_mode() if shader != null else -1
	if material is BaseMaterial3D:
		return Shader.MODE_SPATIAL
	if material is CanvasItemMaterial:
		return Shader.MODE_CANVAS_ITEM
	if material is ParticleProcessMaterial:
		return Shader.MODE_PARTICLES
	if material is FogMaterial:
		return Shader.MODE_FOG
	if material is PanoramaSkyMaterial or material is ProceduralSkyMaterial or material is PhysicalSkyMaterial:
		return Shader.MODE_SKY
	return -1


static func _mesh(mesh: Mesh) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	for surface in mesh.get_surface_count():
		Preloadify._keep_shader(mesh.surface_get_material(surface))
	return instance


static func _with_sky(sky: Sky) -> PreloadItem:
	var outside := Environment.new()
	outside.background_mode = Environment.BG_SKY
	outside.sky = sky
	return PreloadItem.new(_mesh(SphereMesh.new()), outside)


static func _add_scene(items: Array[PreloadItem], scene: PackedScene, entry: PreloadEntry, list: PreloadList) -> void:
	# Each look: [overlay, override, see-through]
	var looks: Array = [[null, null, false]]
	if entry.see_through:
		looks.append([null, null, true])
	if entry.with_overlays:
		for overlay in list.overlays:
			looks.append([overlay, null, false])
			if entry.see_through:
				looks.append([overlay, null, true])
		for override in list.overrides:
			looks.append([null, override, false])
	for look: Array in looks:
		var root := scene.instantiate()
		if root == null:
			return
		if entry.prepare != null:
			entry.prepare._prepare(root)
		if root is Window:
			# A window would open on screen, so what's in it is drawn on its own
			var inside := Control.new()
			for child in root.get_children():
				child.owner = null
				root.remove_child(child)
				inside.add_child(child)
			root.free()
			root = inside
		if look != looks[0] and !entry.run_scripts:
			_drop_2d(root)
		var drawn := {}
		var parts := everything_in(root)
		for part in parts:
			_quieten(part, entry.run_scripts)
		for part in parts:
			_dress(part, look, drawn)
		items.append(PreloadItem.new(root))


## Takes the menus and other 2D parts out of a copy. Overlays and the rest only change 3D parts, so the first copy
## has already drawn these.
static func _drop_2d(root: Node) -> void:
	for child in root.get_children():
		if child is CanvasItem or child is CanvasLayer or child is Viewport:
			root.remove_child(child)
			child.free()
		else:
			_drop_2d(child)


static func everything_in(root: Node) -> Array[Node]:
	var all: Array[Node] = [root]
	all.append_array(root.find_children("*", "", true, false))
	return all


## Stops a node from doing anything but being drawn
static func _quieten(part: Node, run_scripts: bool) -> void:
	if !run_scripts and part.get_script() != null:
		# Signals set up in the scene would call functions that are gone
		for connection in part.get_incoming_connections():
			# Godot's own ones, such as a container's to what's in it, aren't saved in the scene and have to stay
			if connection["flags"] & CONNECT_PERSIST:
				(connection["signal"] as Signal).disconnect(connection["callable"])
		part.set_script(null)
	if part is AudioStreamPlayer or part is AudioStreamPlayer2D or part is AudioStreamPlayer3D or part is VideoStreamPlayer:
		part.set("autoplay", false)
	elif part is Timer:
		(part as Timer).autostart = false
	elif part is AnimationPlayer:
		(part as AnimationPlayer).autoplay = ""
	elif part is Camera3D:
		(part as Camera3D).current = false
	elif part is Camera2D:
		(part as Camera2D).enabled = false
	elif part is WorldEnvironment:
		(part as WorldEnvironment).environment = null
		(part as WorldEnvironment).camera_attributes = null
	elif part is Light3D:
		# The stage has its own lights, and there's a limit on how many can shine at once
		(part as Light3D).light_energy = 0.0
		(part as Light3D).shadow_enabled = false
	elif part is CollisionObject3D or part is CollisionObject2D:
		part.process_mode = Node.PROCESS_MODE_DISABLED
	elif part is Window:
		(part as Window).visible = false
	elif part is MultiplayerSynchronizer or part is MultiplayerSpawner:
		part.set("root_path" if part is MultiplayerSynchronizer else "spawn_path", NodePath())


## Makes sure a node is drawn, with the given look, and keeps its shaders
static func _dress(part: Node, look: Array, drawn: Dictionary) -> void:
	if part is Node3D or part is CanvasItem or part is CanvasLayer:
		part.set("visible", true)
	if part is GPUParticles3D or part is GPUParticles2D or part is CPUParticles3D or part is CPUParticles2D:
		part.process_mode = Node.PROCESS_MODE_ALWAYS
		part.set("emitting", true)
		if "process_material" in part:
			Preloadify._keep_shader(part.get("process_material"))
	if part is CanvasItem:
		Preloadify._keep_shader((part as CanvasItem).material)
	if part is not GeometryInstance3D:
		return
	var geometry := part as GeometryInstance3D
	# A script that was just stopped may have given the renderer a material that went with it. These put back the node's own.
	geometry.material_override = geometry.material_override
	geometry.material_overlay = geometry.material_overlay
	geometry.extra_cull_margin = CULL_MARGIN
	geometry.visibility_range_begin = 0.0
	geometry.visibility_range_end = 0.0
	Preloadify._keep_shader(geometry.material_override)
	Preloadify._keep_shader(geometry.material_overlay)
	if geometry is GPUParticles3D:
		for i in (geometry as GPUParticles3D).draw_passes:
			_keep_mesh((geometry as GPUParticles3D).get_draw_pass_mesh(i))
	elif geometry is MeshInstance3D and (geometry as MeshInstance3D).mesh != null:
		var instance := geometry as MeshInstance3D
		# A piece used many times over, like a level's walls, is drawn once: again would build nothing new
		var piece := [instance.mesh, instance.skin, instance.material_overlay, instance.transparency > 0.0,
				instance.transform.basis.determinant() < 0.0]
		for surface in instance.mesh.get_surface_count():
			var material := instance.get_active_material(surface)
			piece.append(material)
			Preloadify._keep_shader(material)
		if drawn.has(piece):
			instance.layers = 0
			return
		drawn[piece] = true
	if look[0] != null:
		geometry.material_overlay = look[0]
		Preloadify._keep_shader(look[0])
	if look[1] != null:
		if geometry is MeshInstance3D and geometry.material_override == null and (geometry as MeshInstance3D).mesh != null:
			# Godot logs errors when a skinned mesh's whole material is swapped like this as it's made
			for surface in (geometry as MeshInstance3D).mesh.get_surface_count():
				(geometry as MeshInstance3D).set_surface_override_material(surface, look[1])
		else:
			geometry.material_override = look[1]
		Preloadify._keep_shader(look[1])
	if look[2]:
		geometry.transparency = maxf(geometry.transparency, 0.5)


static func _keep_mesh(mesh: Mesh) -> void:
	if mesh != null:
		for surface in mesh.get_surface_count():
			Preloadify._keep_shader(mesh.surface_get_material(surface))


## Called once the node is in the hidden view
func shown() -> void:
	for part in everything_in(node):
		if part is TileMapLayer:
			_fit_tiles(part)
		elif part is CanvasItem:
			RenderingServer.canvas_item_set_custom_rect((part as CanvasItem).get_canvas_item(), true, ALWAYS_IN_VIEW)
		if part is GeometryInstance3D:
			# Loose stand-ins haven't been through _dress
			(part as GeometryInstance3D).extra_cull_margin = CULL_MARGIN
		# Again, for materials that the scene's scripts have just made
		_keep_part(part)


static func _keep_part(part: Node) -> void:
	if part is CanvasItem:
		Preloadify._keep_shader((part as CanvasItem).material)
	if part is GeometryInstance3D:
		Preloadify._keep_shader((part as GeometryInstance3D).material_override)
		Preloadify._keep_shader((part as GeometryInstance3D).material_overlay)
	if part is MeshInstance3D and (part as MeshInstance3D).mesh != null:
		for surface in (part as MeshInstance3D).mesh.get_surface_count():
			Preloadify._keep_shader((part as MeshInstance3D).get_active_material(surface))
	if part is GPUParticles3D or part is GPUParticles2D:
		Preloadify._keep_shader(part.get("process_material"))


## Tiles are drawn in blocks that are skipped when out of view, so the whole layer is shrunk to fit
func _fit_tiles(tiles: TileMapLayer) -> void:
	var used := tiles.get_used_rect()
	if used.size == Vector2i.ZERO or tiles.tile_set == null:
		return
	var from := tiles.map_to_local(used.position)
	var size := (tiles.map_to_local(used.end) - from).abs()
	var fit := float(PreloadStage.SIZE.x) * 0.8 / maxf(maxf(size.x, size.y), 1.0)
	tiles.global_transform = Transform2D(0.0, Vector2.ONE * fit, 0.0, -from * fit + Vector2.ONE * 40.0)
