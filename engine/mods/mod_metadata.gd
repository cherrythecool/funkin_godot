class_name ModMetadata
extends Resource


@export_group("Mod Info")
@export var display_name: String = ""
@export var version: String = "1.0.0"

@export_group("Window", "window_")
@export var window_title: String = ""
@export var window_icon: Image = null


func get_window_icon() -> Image:
	if not window_icon:
		window_icon = load("uid://6hlha56pn1t4")

	return window_icon
