extends MenuBar


@export var chart_editor: Node

@export var chart: PopupMenu
@export var songs: PopupMenu

var songs_folder: String


func _ready() -> void:
	update_songs_folder()
	chart_editor.songs_folder_changed.connect(update_songs_folder)


func update_songs_folder() -> void:
	if chart_editor:
		songs_folder = chart_editor.get(&"songs_folder")

	songs.clear(true)

	var list_entries := ResourceLoader.list_directory(songs_folder)
	for entry: String in list_entries:
		if not entry.ends_with("/"):
			continue

		var song_name := entry.get_base_dir()
		var difficulties: Array[String]

		var meta_path := "%s/%s/meta.tres" % [songs_folder, song_name]
		var charts_path := "%s/%s/charts" % [songs_folder, song_name]
		if ResourceLoader.exists(meta_path):
			var meta: SongMetadata = load(meta_path)
			for diff: String in meta.difficulties:
				if meta.difficulty_song_overrides.has(diff):
					continue
				difficulties.append(diff)
		elif DirAccess.dir_exists_absolute(charts_path):
			var possible_diffs := ResourceLoader.list_directory(charts_path)
			for possible_diff: String in possible_diffs:
				if not possible_diff.ends_with("/"):
					difficulties.append(possible_diff.get_basename())
		else:
			printerr("Song with name %s in folder %s has no charts, skipping in open list." % [song_name, songs_folder])
			continue

		var song_popup := PopupMenu.new()
		song_popup.name = song_name

		for difficulty: String in difficulties:
			song_popup.add_item(difficulty)

		song_popup.index_pressed.connect(func(index: int) -> void:
			chart_editor.song_name = song_name
			chart_editor.difficulty = song_popup.get_item_text(index)
			chart_editor.songs_folder = songs_folder
			chart_editor.load_chart_from_current()
			chart_editor.load_tracks_from_current()
		)

		songs.add_submenu_node_item(song_name, song_popup)

	chart.remove_item(1)
	chart.add_submenu_node_item("Open", songs, 1)
	chart.set_item_index(chart.item_count - 1, 1)
