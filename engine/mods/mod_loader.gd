class_name ModLoader
extends Node


static var current_meta: ModMetadata

@export_group("Hardcoded Scene", "hardcoded_")

## When enabled, this scene will only load the given [member hardcoded_scene_path]
## and disable mods & mod switching at the same time.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var hardcoded_enabled := false

## Path to the scene that will be loaded if [member hardcoded_enabled] is on.
@export_file("*.tscn") var hardcoded_scene_path := ""


static func exists(module_name: String) -> bool:
	return ResourceLoader.exists("res://mods/%s/module.tscn" % module_name)


static func update_window(custom_meta: ModMetadata = null) -> void:
	var meta := current_meta
	if custom_meta:
		meta = custom_meta

	DisplayServer.window_set_title.call_deferred(meta.window_title)
	DisplayServer.set_icon.call_deferred(meta.get_window_icon())


static func load_mod(module_name: String) -> void:
	var target_path := "res://mods/%s/module.tscn" % module_name
	var meta_path := "res://mods/%s/meta.tres" % module_name

	if ResourceLoader.exists(meta_path):
		current_meta = load(meta_path)
	else:
		current_meta = load("uid://djmm418i14dmh")

	if ResourceLoader.exists(target_path):
		SceneManager.swap_to_file(target_path)
	else:
		SceneManager.swap_to_file("uid://b1avobaxkcjon")

	update_window()


func _enter_tree() -> void:
	if hardcoded_enabled:
		ModSwitcher.queue_free()
		SceneManager.swap_to_file(hardcoded_scene_path)
	else:
		await ready
		if ModLoader.exists(SaveData.get_save_value(&"module", "current_module", "funkin")):
			load_mod(SaveData.get_save_value(&"module", "current_module", "funkin"))
		else:
			load_mod("template")
