@tool
class_name PreloadPrepare
extends Resource
## Extend this to change a scene before Preloadify draws it, such as to give it a material that a script normally adds.


## Called with the scene's root before it's added to the tree
func _prepare(_root: Node) -> void:
	pass
