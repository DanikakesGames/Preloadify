@tool
extends EditorInspectorPlugin
## Shows the list editor in place of the plain array of entries

const ListEditor := preload("list_editor.gd")

var undo_redo: EditorUndoRedoManager


func _can_handle(object: Object) -> bool:
	return object is PreloadList


func _parse_property(object: Object, _type: Variant.Type, name: String, _hint: PropertyHint, _hint_text: String,
		_usage: int, _wide: bool) -> bool:
	if name != "entries":
		return false
	var editor := ListEditor.new()
	editor.list = object
	editor.undo_redo = undo_redo
	add_custom_control(editor)
	return true
