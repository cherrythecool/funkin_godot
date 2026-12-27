extends Window


@export var chart_editor: Control
@export var songs_folder_line: LineEdit
@export var song_name_edit: LineEdit
@export var difficulty_name_edit: LineEdit
@export var bpm_box: SpinBox
@export var scroll_speed_box: SpinBox
@export var create_button: Button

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

var initial_bpm: float = 100
var scroll_speed: float = 2.6


func reset_and_open() -> void:
	song_name = ""
	initial_bpm = 100
	scroll_speed = 2.6

	song_name_edit.text = ""
	bpm_box.value = 100
	scroll_speed_box.value = 2.6
	show()


func update_disabled() -> void:
	create_button.disabled = (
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


func _on_bpm_box_value_changed(value: float) -> void:
	initial_bpm = value


func _on_scroll_speed_box_value_changed(value: float) -> void:
	scroll_speed = value


func _on_create_button_pressed() -> void:
	if create_button.disabled:
		return

	_on_close_requested()

	var base_path := "%s%s" % [chart_editor.songs_folder, song_name]
	var chart_path := "%s/charts/%s.res" % [base_path, difficulty]
	if ResourceLoader.exists(chart_path, "Chart"):
		printerr("Can't make new chart over existing chart, delete the chart or open it!")
		return

	var charts_path := "%s/charts/" % base_path
	if not DirAccess.dir_exists_absolute(charts_path):
		DirAccess.make_dir_recursive_absolute(charts_path)

	var initial_change := TimingChange.new()
	initial_change.time = 0
	initial_change.bpm = initial_bpm
	initial_change.bpm_changed = true

	var chart := Chart.new()
	chart.scroll_speed = scroll_speed
	chart.timing_changes.push_front(initial_change)
	chart.prepare_for_save()
	chart.take_over_path(chart_path)
	ResourceSaver.save(chart, chart_path, ResourceSaver.FLAG_COMPRESS)

	chart_editor.song_name = song_name
	chart_editor.difficulty = difficulty
	chart_editor.load_chart_from_current()
	chart_editor.load_tracks_from_current()
