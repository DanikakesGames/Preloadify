extends MeshInstance3D
## Its look comes from its script, so its entry in the list has Run Scripts on


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.metallic = 1.0
	material.roughness = 0.15
	material.clearcoat_enabled = true
	material.rim_enabled = true
	material.albedo_color = Color(0.9, 0.4, 0.8)
	material_override = material
