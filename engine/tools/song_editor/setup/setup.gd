extends PanelContainer


@export var pick_folder_dialog: FileDialog
@export var difficulties: HBoxContainer
@export var folder_label: Label

var songs_folder: String = "res://mods/funkin/songs/"
var folder_name: String = ""
var metadata := SongMetadata.new()
var difficulty_scene: PackedScene = load("uid://u8lay6p5d7dw")


func _ready() -> void:
	folder_label.text = songs_folder
	metadata.difficulties = []


func _on_pick_button_pressed() -> void:
	pick_folder_dialog.popup_centered()


func _on_create_folder_button_pressed() -> void:
	if folder_name.is_empty():
		printerr("Need song folder name to make song folder")
		return

	var base_path := "%s%s" % [songs_folder, folder_name]
	var charts_path := "%s/charts/" % base_path
	var tracks_path := "%s/tracks/" % base_path
	var meta_path := "%s/meta.tres" % base_path
	var assets_path := "%s/assets.tres" % base_path

	if not DirAccess.dir_exists_absolute(base_path):
		DirAccess.make_dir_recursive_absolute(base_path)
	if not DirAccess.dir_exists_absolute(charts_path):
		DirAccess.make_dir_recursive_absolute(charts_path)
	if not DirAccess.dir_exists_absolute(tracks_path):
		DirAccess.make_dir_recursive_absolute(tracks_path)

	var saved_meta := metadata.duplicate()
	saved_meta.take_over_path(meta_path)
	ResourceSaver.save(saved_meta, meta_path)

	if not ResourceLoader.exists(assets_path):
		ResourceSaver.save(SongAssets.new(), assets_path, ResourceSaver.FLAG_CHANGE_PATH)


func _on_pick_folder_dialog_dir_selected(dir: String) -> void:
	songs_folder = dir
	folder_label.text = songs_folder


func _on_folder_name_text_changed(new_text: String) -> void:
	folder_name = new_text.strip_edges()


func _on_display_name_text_changed(new_text: String) -> void:
	metadata.display_name = new_text


func _on_mix_name_text_changed(new_text: String) -> void:
	metadata.mix = new_text


func _on_new_difficulty_pressed() -> void:
	var new_diff: Control = difficulty_scene.instantiate()
	difficulties.add_child(new_diff)
	difficulties.move_child(new_diff, difficulties.get_child_count() - 2)

	var index: int = metadata.difficulties.size()
	metadata.difficulties.push_back("")

	var file_edit: LineEdit = new_diff.get_node(^"FileName")
	var remove: Button = new_diff.get_node(^"RemoveButton")
	new_diff.set_meta(&"index", index)

	remove.pressed.connect(func() -> void:
		difficulties.remove_child(new_diff)
		new_diff.queue_free()
		metadata.difficulties.remove_at(new_diff.get_meta(&"index"))
		update_difficulty_indexes.call_deferred()
	)

	file_edit.text_changed.connect(func(new_text: String) -> void:
		metadata.difficulties[new_diff.get_meta(&"index")] = new_text
	)


func update_difficulty_indexes() -> void:
	for i: int in difficulties.get_child_count() - 1:
		difficulties.get_child(i).set_meta(&"index", i)
