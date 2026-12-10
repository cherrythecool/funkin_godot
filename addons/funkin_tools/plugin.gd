@tool
extends EditorPlugin


var dock: EditorDock
var main_screen: Control


func _enter_tree() -> void:
	dock = EditorDock.new()
	main_screen = load("res://addons/funkin_tools/main_screen.tscn").instantiate()
	dock.add_child(main_screen)

	dock.title = "Funkin' Tools"
	dock.dock_icon = load("res://addons/funkin_tools/plugin_icon.svg")
	dock.default_slot = EditorDock.DOCK_SLOT_MAIN_SCREEN
	dock.available_layouts = EditorDock.DOCK_LAYOUT_ALL

	add_dock(dock)

	_make_visible(false)


func _exit_tree() -> void:
	if dock:
		remove_dock(dock)
		dock = null


func _get_plugin_name() -> String:
	return "Funkin' Tools"


func _get_plugin_icon() -> Texture2D:
	return load("res://addons/funkin_tools/plugin_icon.svg")
