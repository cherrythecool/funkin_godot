extends Window


@export var chart_editor: Control
@export var songs_folder_line: LineEdit
@export var song_name_edit: LineEdit
@export var difficulty_name_edit: LineEdit
@export var save_button: Button

var song_name: String = "":
	set(v):
		if song_name != v:
			song_name = v
			update_disabled()

var difficulty: String = "":
	set(v):
		if difficulty != v:
			difficulty = v
			update_disabled()


func reset_and_open() -> void:
	song_name = ""
	song_name_edit.text = ""
	show()


func update_disabled() -> void:
	save_button.disabled = (
		song_name.strip_edges().is_empty() or
		difficulty.strip_edges().is_empty()
	)


func _on_close_requested() -> void:
	hide()


func _on_cancel_button_pressed() -> void:
	_on_close_requested()


func _on_chart_editor_songs_folder_changed() -> void:
	songs_folder_line.text = chart_editor.songs_folder


func _on_song_name_edit_text_changed(new_text: String) -> void:
	song_name = new_text


func _on_difficulty_name_edit_text_changed(new_text: String) -> void:
	difficulty = new_text


func _on_create_button_pressed() -> void:
	if save_button.disabled:
		return

	_on_close_requested()

	var base_path := "%s%s" % [chart_editor.songs_folder, song_name]
	var chart_path := "%s/charts/%s.res" % [base_path, difficulty]
	var charts_path := "%s/charts/" % base_path
	if not DirAccess.dir_exists_absolute(charts_path):
		DirAccess.make_dir_recursive_absolute(charts_path)

	var chart: Chart = chart_editor.chart
	chart.prepare_for_save()
	chart.take_over_path(chart_path)
	ResourceSaver.save(chart, chart_path, ResourceSaver.FLAG_COMPRESS)

	chart_editor.song_name = song_name
	chart_editor.difficulty = difficulty
	chart_editor.load_chart_from_current()
	chart_editor.load_tracks_from_current()
