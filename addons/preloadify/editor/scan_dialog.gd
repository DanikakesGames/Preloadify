@tool
extends ConfirmationDialog
## Lists what a scan of the project found, to tick what goes in the list

signal picked(paths: PackedStringArray)

const ProjectScan := preload("project_scan.gd")

var list: PreloadList

var _tree: Tree


func _ready() -> void:
	title = "Scan Project"
	ok_button_text = "Add to List"
	var rows := VBoxContainer.new()
	add_child(rows)
	var hint := Label.new()
	hint.text = "These draw with their own shaders, materials or particles. Untick anything you don't need early."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size.x = 400.0
	rows.add_child(hint)
	_tree = Tree.new()
	_tree.hide_root = true
	_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tree.item_edited.connect(_on_ticked)
	rows.add_child(_tree)
	confirmed.connect(_on_confirmed)
	visibility_changed.connect(func():
		if !visible:
			queue_free())
	_fill()


func _fill() -> void:
	var listed: Array = []
	for entry in list.entries:
		if entry != null:
			listed.append_array(entry.get_files())
	var found := ProjectScan.scan(listed)
	var root := _tree.create_item()
	var count := 0
	for group: String in found:
		if found[group].is_empty():
			continue
		var on: bool = group not in ProjectScan.OFF_AT_FIRST
		var top := _add_row(root, "%s (%d)" % [group, found[group].size()], on)
		top.collapsed = !on
		for path: String in found[group]:
			_add_row(top, path.trim_prefix("res://"), on).set_metadata(0, path)
			count += 1
	if count == 0:
		_tree.create_item(root).set_text(0, "Nothing new found")
		get_ok_button().disabled = true


func _add_row(to: TreeItem, text: String, on: bool) -> TreeItem:
	var row := _tree.create_item(to)
	row.set_cell_mode(0, TreeItem.CELL_MODE_CHECK)
	row.set_editable(0, true)
	row.set_checked(0, on)
	row.set_text(0, text)
	return row


## Ticking a group ticks everything in it
func _on_ticked() -> void:
	var row := _tree.get_edited()
	for child in row.get_children():
		child.set_checked(0, row.is_checked(0))


func _on_confirmed() -> void:
	var paths := PackedStringArray()
	for top in _tree.get_root().get_children():
		for row in top.get_children():
			if row.is_checked(0):
				paths.append(row.get_metadata(0))
	picked.emit(paths)
