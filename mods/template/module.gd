extends Node


@export_file("*.tscn") var target_scene: String


func _ready() -> void:
	MenuSounds.music.stream = load("uid://dergcpn8f5cju")
	MenuSounds.scroll.stream = load("uid://bmt2cyc46u6om")
	MenuSounds.confirm.stream = load("uid://cw4cxfwsg33fg")
	MenuSounds.cancel.stream = load("uid://ks4syot2ec3p")
	SceneManager.replace_transitions_with(load("uid://6c6svnfsdils"))

	if ResourceLoader.exists(target_scene):
		SceneManager.swap_to_file(target_scene)
	else:
		printerr("Failed to load module with any scene, no scene specified or found! (%s)" % target_scene)
