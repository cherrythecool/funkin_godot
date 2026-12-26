extends CanvasLayer


signal switched_mod(new_mod: String)

@export var mods_replace_contents := false

@export var selected := 0
@export var disabled := false
@export var module_panel: PackedScene = load("uid://bqv4nkj1rm3om")

@export_group("References")
@export var root: Panel
@export var open_folder: Button
@export var scroll_container: ScrollContainer
@export var mod_container: VBoxContainer

var mods_path: String = "./mods"
var current_module: String
var current_modules: Array


func _ready() -> void:
	if is_queued_for_deletion():
		return

	if OS.has_feature("mobile"):
		mods_path = "user://mods"

	if OS.has_feature("editor"):
		open_folder.hide()

	hide()

	SaveData.set_default_save(&"module", {
		"current_module": "funkin",
	})

	SaveData.load_save(&"module")
	SaveData.save_changed.connect(_on_save_changed)
	current_module = SaveData.get_save_value(&"module", "current_module")

	load_mods_folder()
	load_modules_list()

	if current_modules.has(current_module):
		selected = current_modules.find(current_module)


func _input(event: InputEvent) -> void:
	if disabled:
		return

	if event.is_action_pressed(&"mod_switch"):
		visible = not visible

		if visible:
			load_modules_list()
			recreate_panels()
			change_selection()

		get_viewport().set_input_as_handled()

	if not visible:
		return

	if event.is_action_pressed(&"menu_up"):
		get_viewport().set_input_as_handled()
		change_selection(-1)
	elif event.is_action_pressed(&"menu_down"):
		get_viewport().set_input_as_handled()
		change_selection(1)
	elif event.is_action_pressed(&"menu_accept"):
		get_viewport().set_input_as_handled()
		hide()
		SaveData.set_save_value(&"module", "current_module", current_modules[selected])
		SceneManager._return_scene_path = ""
		ModLoader.load_mod(current_modules[selected])
		switched_mod.emit(current_modules[selected])
	elif event.is_action_pressed(&"menu_cancel"):
		get_viewport().set_input_as_handled()
		hide()


func load_mods_folder() -> void:
	if disabled or OS.has_feature("editor"):
		return

	var dir: DirAccess
	if OS.has_feature("mobile"):
		dir = DirAccess.open("user://")
	else:
		dir = DirAccess.open("./")

	if not dir:
		printerr("Failed to open mods parent directory! Cannot load any modules!")
		return

	dir.make_dir("mods")

	var mods_dir := DirAccess.open(mods_path)
	if not mods_dir:
		printerr("Failed to open mods directory! Cannot load any modules!")
		return

	var mods := Array(mods_dir.get_files())
	mods = mods.filter(module_pck_filter)

	for mod: String in mods:
		var path := "%s/%s" % [mods_path, mod]
		var success := ProjectSettings.load_resource_pack(path, mods_replace_contents)
		if not success:
			printerr("Failed to load resource pack at path %s!" % path)
		else:
			print("Successfully loaded resource pack at path %s!" % path)


func load_modules_list() -> void:
	current_modules = Array(ResourceLoader.list_directory("res://mods"))
	current_modules = current_modules.filter(module_path_filter)
	current_modules.sort()

	# Remove all the `/`s
	for i: int in current_modules.size():
		current_modules[i] = current_modules[i].left(-1)


func module_path_filter(path: String) -> bool:
	if not path.ends_with("/"):
		return false
	else:
		return ResourceLoader.exists("res://mods/%smodule.tscn" % path)


func module_pck_filter(path: String) -> bool:
	return path.get_extension() == "pck"


func recreate_panels() -> void:
	FunkinUtils.free_children_from(mod_container)

	for module: String in current_modules:
		var metadata := ModMetadata.new()
		metadata.display_name = module

		if ResourceLoader.exists("res://mods/%s/meta.tres" % module):
			metadata = load("res://mods/%s/meta.tres" % module)

		var panel := module_panel.instantiate()
		panel.name = &"module_%s" % module
		panel.get_node(^"ModuleName").text = metadata.display_name
		mod_container.add_child(panel)

	if Global.game_size.y >= 76.0:
		root.size.y = 44.0 + clampf(mod_container.get_minimum_size().y, 40.0, Global.game_size.y - 44.0)
	else:
		root.size.y = 76.0

	root.position.y = (Global.game_size.y - root.size.y) / 2.0


func change_selection(amount: int = 0) -> void:
	if current_modules.is_empty():
		selected = 0
		return

	selected = clampi(selected + amount, 0, current_modules.size() - 1)

	for i: int in mod_container.get_child_count():
		var node := mod_container.get_child(i)
		var selected_panel := node.get_node(^"SelectedPanel")
		var module_name := node.get_node(^"ModuleName")

		if selected == i:
			selected_panel.show()
			module_name.modulate.a = 1.0
			scroll_container.ensure_control_visible(selected_panel)
		else:
			selected_panel.hide()
			module_name.modulate.a = 0.6


func _on_open_folder_pressed() -> void:
	if OS.has_feature("editor"):
		return

	var dir := DirAccess.open(mods_path)
	if not dir:
		printerr("Error opening mods directory: %s" % DirAccess.get_open_error())
		return

	OS.shell_show_in_file_manager(dir.get_current_dir())


func _on_save_changed(file: StringName, key: Variant) -> void:
	if file == &"module" and key == "current_module":
		current_module = SaveData.get_save_value(&"module", "current_module")
