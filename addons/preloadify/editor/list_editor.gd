@tool
extends VBoxContainer
## The part of the Inspector where assets are added to a PreloadList and set up. Files and folders can be dropped on it.

const ScanDialog := preload("scan_dialog.gd")

enum Option { ENABLED, OVERLAYS, SEE_THROUGH, RUN_SCRIPTS, KEEP_LOADED = 9, ALL_SETTINGS = 10 }
const OPTIONS := {Option.ENABLED: "enabled", Option.OVERLAYS: "with_overlays", Option.SEE_THROUGH: "see_through",
		Option.RUN_SCRIPTS: "run_scripts"}
const OPTION_NAMES := {Option.ENABLED: "On", Option.OVERLAYS: "Overlays", Option.SEE_THROUGH: "See-through",
		Option.RUN_SCRIPTS: "Run Scripts"}

var list: PreloadList
var undo_redo: EditorUndoRedoManager

var _rows: VBoxContainer
var _title: Label


func _ready() -> void:
	var buttons := HFlowContainer.new()
	add_child(buttons)
	_add_button(buttons, "Add Assets", "Add", _pick.bind(EditorFileDialog.FILE_MODE_OPEN_FILES))
	_add_button(buttons, "Add Folder", "Folder", _pick.bind(EditorFileDialog.FILE_MODE_OPEN_DIR))
	_add_button(buttons, "Scan Project", "Search", _scan)
	_title = Label.new()
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_title)
	_rows = VBoxContainer.new()
	add_child(_rows)
	list.changed.connect(_refresh)
	_refresh()


func _add_button(to: Node, text: String, icon: String, pressed: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.icon = get_theme_icon(icon, &"EditorIcons")
	button.pressed.connect(pressed)
	to.add_child(button)


func _refresh() -> void:
	for row in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	_title.text = "Drop files or folders here" if list.entries.is_empty() else "%d in the list. Drop files or folders to add more." % list.entries.size()
	for entry in list.entries:
		if entry != null:
			_rows.add_child(_make_row(entry))


func _make_row(entry: PreloadEntry) -> Control:
	var row := HBoxContainer.new()
	row.modulate.a = 1.0 if entry.enabled else 0.4
	var path := entry.get_asset_path()
	var missing := path == "" or !(entry.is_folder() or ResourceLoader.exists(path))
	var icon := TextureRect.new()
	icon.texture = _icon_for(path, entry.is_folder(), missing)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	row.add_child(icon)
	var label := Button.new()
	label.flat = true
	label.alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = path.trim_suffix("/").get_file() + ("/" if entry.is_folder() else "") if path != "" else entry.asset
	label.tooltip_text = ("Missing: " if missing else "") + (path if path != "" else entry.asset)
	label.pressed.connect(func(): EditorInterface.get_file_system_dock().navigate_to_path(path))
	row.add_child(label)
	if entry.keep == PreloadEntry.Keep.SHADERS_ONLY:
		var note := Label.new()
		note.text = "shaders only"
		note.modulate.a = 0.6
		row.add_child(note)
	var more := MenuButton.new()
	more.icon = get_theme_icon(&"GuiTabMenuHl", &"EditorIcons")
	more.tooltip_text = "Options"
	var menu := more.get_popup()
	for option: int in OPTIONS:
		menu.add_check_item(OPTION_NAMES[option], option)
		menu.set_item_checked(menu.get_item_index(option), entry.get(OPTIONS[option]))
	menu.add_check_item("Keep Loaded", Option.KEEP_LOADED)
	menu.set_item_checked(menu.get_item_index(Option.KEEP_LOADED), entry.keep == PreloadEntry.Keep.LOADED)
	menu.set_item_tooltip(menu.get_item_index(Option.KEEP_LOADED),
			"On: stays in memory, so using it is instant.\nOff: only its built shaders stay. Good for big scenes.")
	menu.add_separator()
	menu.add_item("All Settings", Option.ALL_SETTINGS)
	menu.id_pressed.connect(_on_option.bind(entry))
	row.add_child(more)
	var remove := Button.new()
	remove.flat = true
	remove.icon = get_theme_icon(&"Remove", &"EditorIcons")
	remove.tooltip_text = "Remove from the list"
	remove.pressed.connect(func():
		var left := list.entries.duplicate()
		left.erase(entry)
		_set_entries("Remove from preload list", left))
	row.add_child(remove)
	return row


func _icon_for(path: String, is_folder: bool, missing: bool) -> Texture2D:
	if missing:
		return get_theme_icon(&"StatusWarning", &"EditorIcons")
	if is_folder:
		return get_theme_icon(&"Folder", &"EditorIcons")
	var type := EditorInterface.get_resource_filesystem().get_file_type(path)
	return get_theme_icon(type if has_theme_icon(type, &"EditorIcons") else &"File", &"EditorIcons")


func _on_option(option: int, entry: PreloadEntry) -> void:
	if option == Option.ALL_SETTINGS:
		EditorInterface.edit_resource(entry)
	elif option == Option.KEEP_LOADED:
		_set_on(entry, "keep", PreloadEntry.Keep.SHADERS_ONLY if entry.keep == PreloadEntry.Keep.LOADED else PreloadEntry.Keep.LOADED)
	else:
		_set_on(entry, OPTIONS[option], !entry.get(OPTIONS[option]))


func _set_on(entry: PreloadEntry, property: String, value: Variant) -> void:
	undo_redo.create_action("Change preload entry", UndoRedo.MERGE_DISABLE, list)
	undo_redo.add_do_property(entry, property, value)
	undo_redo.add_undo_property(entry, property, entry.get(property))
	undo_redo.add_do_method(list, "emit_changed")
	undo_redo.add_undo_method(list, "emit_changed")
	undo_redo.commit_action()


func _set_entries(action: String, entries: Array[PreloadEntry]) -> void:
	undo_redo.create_action(action, UndoRedo.MERGE_DISABLE, list)
	undo_redo.add_do_property(list, "entries", entries)
	undo_redo.add_undo_property(list, "entries", list.entries.duplicate())
	undo_redo.add_do_method(list, "emit_changed")
	undo_redo.add_undo_method(list, "emit_changed")
	undo_redo.commit_action()


## Adds files and folders (ending in "/") that aren't in the list yet
func add_assets(paths: PackedStringArray) -> void:
	var listed := {}
	for entry in list.entries:
		if entry != null:
			listed[entry.get_asset_path()] = true
	var entries := list.entries.duplicate()
	for path in paths:
		if listed.has(path) or path == list.resource_path:
			continue
		listed[path] = true
		# By uid, so moving the file doesn't break the list
		var id := ResourceLoader.get_resource_uid(path) if !path.ends_with("/") else ResourceUID.INVALID_ID
		entries.append(PreloadEntry.create(ResourceUID.id_to_text(id) if id != ResourceUID.INVALID_ID else path))
	if entries.size() > list.entries.size():
		_set_entries("Add to preload list", entries)


func _pick(mode: EditorFileDialog.FileMode) -> void:
	var dialog := EditorFileDialog.new()
	dialog.access = EditorFileDialog.ACCESS_RESOURCES
	dialog.file_mode = mode
	dialog.files_selected.connect(add_assets)
	dialog.dir_selected.connect(func(folder: String): add_assets([folder.trim_suffix("/") + "/"]))
	dialog.visibility_changed.connect(func():
		if !dialog.visible:
			dialog.queue_free())
	EditorInterface.popup_dialog_centered_ratio(dialog, 0.6)


func _scan() -> void:
	var dialog := ScanDialog.new()
	dialog.list = list
	dialog.picked.connect(add_assets)
	EditorInterface.popup_dialog_centered(dialog, Vector2i(720, 640))


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("type", "") in ["files", "files_and_dirs"]


func _drop_data(_at: Vector2, data: Variant) -> void:
	add_assets(PackedStringArray(data["files"]))
