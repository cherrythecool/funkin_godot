class_name ChartEditor
extends Control


static var chart: Chart
static var metadata: SongMetadata
static var last_play_time: float = -1

static var song_name: StringName = &"bopeebo_erect"
static var difficulty: StringName = &"nightmare"
static var songs_folder: String = "res://mods/funkin/songs/":
	set(v):
		if songs_folder != v:
			songs_folder = v

		if not songs_folder.ends_with("/"):
			songs_folder = songs_folder + "/"

static var note_snapping: float = 1.0

static var hitsounds: bool = false
static var song_volume: float = 1.0
static var hitsound_volume: float = 1.0

signal chart_loaded
signal time_shifted
signal snap_changed(value: float)
signal hitsounds_changed(value: bool)
signal hitsound_volume_changed
signal songs_folder_changed

@export var song_player: AudioStreamPlayer
@export var strumlines: HBoxContainer
@export var note_snap_option: OptionButton
@export var songs_folder_dialog: FileDialog

@export_group("Toasts")
@export var saved_toast: PanelContainer

@export_group("Popup Menus")
@export var file: PopupMenu
@export var edit: PopupMenu
@export var view: PopupMenu

@export_group("Windows")
@export var new_window: Window
@export var edit_chart_metadata_window: Window
@export var sound_settings_window: Window
@export var save_chart_as_window: Window

@export_group("Sound Effects")
@export var save_sound: AudioStreamPlayer

var saved_toast_tween: Tween
var strumline_scene: PackedScene = load("uid://cqfutljqtrg70")


func _ready() -> void:
	setup_shortcuts()

	if is_instance_valid(ModSwitcher):
		ModSwitcher.switched_mod.connect(func(_new_mod: String) -> void:
			clear_game_settings()
		)

	if not chart:
		load_chart_from_current()

	if chart:
		chart_loaded.connect(_on_chart_loaded)
		chart_loaded.emit()

	load_tracks_from_current()
	song_player.finished.connect(_on_song_finished)
	song_player.volume_linear = song_volume

	snap_changed.emit(note_snapping)
	hitsounds_changed.emit(hitsounds)
	hitsound_volume_changed.emit()

	for index: int in view.item_count:
		if view.get_item_text(index) == "Hitsounds":
			view.set_item_checked(index, hitsounds)
			break


func _exit_tree() -> void:
	Conductor.active = true


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return

	if event is InputEventPanGesture:
		if event.delta.abs().y > 0.0:
			shift_time(-event.delta.y * Conductor.beat_delta)

	if event.is_action_pressed(&"chart_playtest"):
		Game.load_settings[&"chart"] = chart
		Game.load_settings[&"chart_keep"] = true
		Game.load_settings[&"songs_folder"] = songs_folder
		Game.load_settings[&"song_name"] = song_name
		Game.load_settings[&"song_difficulty"] = difficulty.to_lower()
		Game.load_settings[&"mode_name"] = "Chart Playtest"
		Game.load_settings[&"exit_scene_path"] = get_tree().current_scene.scene_file_path
		Game.load_settings[&"playlist"].clear()

		last_play_time = Conductor.raw_time
		if Input.is_action_pressed(&"shift"):
			Game.load_settings[&"start_time"] = last_play_time

		SceneManager.transition_to_file(SongLoader.get_scene_path(song_name, songs_folder))

	if event.is_action_pressed(&"chart_play_pause"):
		if (not song_player.playing) and (not song_player.stream_paused):
			if Conductor.raw_time < Conductor.target_length:
				song_player.play(Conductor.raw_time)
				Conductor.active = true
		else:
			song_player.stream_paused = not song_player.stream_paused
			Conductor.active = not song_player.stream_paused

	if event.is_action(&"chart_scroll_up") and event.is_pressed():
		shift_time(-Conductor.beat_delta / 4.0)
	if event.is_action(&"chart_scroll_down") and event.is_pressed():
		shift_time(Conductor.beat_delta / 4.0)


func load_chart_from_current() -> void:
	chart = Chart.load_chart(
		"%s%s" % [
			songs_folder,
			song_name,
		],
		difficulty,
	)
	metadata = SongMetadata.load_from_song(song_name, songs_folder)

	if chart:
		chart_loaded.emit()


func load_tracks_from_current() -> void:
	MenuSounds.music.stop()
	song_player.stream = Tracks.load_tracks(
		song_name,
		songs_folder,
	)


func shift_time(amount: float) -> void:
	if Conductor.active:
		Conductor.active = false
		Conductor.target_audio.stream_paused = true

	Conductor.raw_time = clampf(Conductor.raw_time + amount, 0.0, Conductor.target_length)
	Conductor.calculate_beat()
	Conductor.target_audio.stop()
	Conductor.target_audio.seek(Conductor.raw_time)
	time_shifted.emit()


func _on_chart_loaded() -> void:
	Conductor.reset()
	Conductor.target_audio = song_player
	Conductor.append_timing_changes(chart.timing_changes)
	Conductor.active = false

	if last_play_time != -1:
		Conductor.raw_time = last_play_time
		Conductor.target_audio.play(Conductor.raw_time)
		Conductor.target_audio.stream_paused = true
		Conductor.calculate_beat()
		last_play_time = -1

	if not strumlines:
		return

	FunkinUtils.free_children_from(strumlines)

	var keys := chart.strumlines.keys()
	keys.sort_custom(func(a: StringName, b: StringName) -> bool:
		return chart.strumlines[a].editor_index < chart.strumlines[b].editor_index
	)

	for strumline_key: StringName in keys:
		var strumline := chart.strumlines[strumline_key]
		var strumline_node: Node = strumline_scene.instantiate()
		strumline_node.chart_editor = self
		strumline_node.target = strumline
		strumline_node.target_key = strumline_key
		strumline_node.moved_left.connect(update_editor_indexes)
		strumline_node.moved_right.connect(update_editor_indexes)

		time_shifted.connect(strumline_node._on_time_shifted)
		snap_changed.connect(strumline_node._on_snap_changed)
		hitsounds_changed.connect(strumline_node._on_hitsounds_changed)
		hitsound_volume_changed.connect(strumline_node._on_hitsound_volume_changed)
		strumlines.add_child(strumline_node)

	hitsounds_changed.emit(hitsounds)
	update_editor_indexes()


func _on_song_finished() -> void:
	song_player.stream_paused = true
	Conductor.active = false
	Conductor.raw_time = Conductor.target_length
	Conductor.calculate_beat()


func _on_note_snap_option_selected(index: int) -> void:
	note_snapping = 16.0 / float(note_snap_option.get_item_text(index))
	snap_changed.emit(note_snapping)


func _on_file_index_pressed(index: int) -> void:
	var item_text := file.get_item_text(index)
	match item_text:
		"New":
			new_window.reset_and_open()
		"Close":
			clear_game_settings()
			SceneManager.swap_to_file("uid://bwcdjku7iww5m")
		"Set Songs Folder":
			songs_folder_dialog.popup_centered()
		"Save":
			var charts_path := "%s%s/charts" % [songs_folder, song_name]
			var save_path := "%s/%s.res" % [charts_path, difficulty]
			if not DirAccess.dir_exists_absolute(charts_path):
				DirAccess.make_dir_recursive_absolute(charts_path)

			chart.take_over_path(save_path)
			chart.prepare_for_save()
			ResourceSaver.save(chart, save_path, ResourceSaver.FLAG_COMPRESS)

			saved_toast.show()
			saved_toast.modulate.a = 1.0

			saved_toast_tween = FunkinUtils.replace_tween(self, saved_toast_tween)
			saved_toast_tween.tween_property(saved_toast, ^"modulate:a", 0.0, 1.0).set_delay(0.5)
			saved_toast_tween.tween_property(saved_toast, ^"visible", false, 0)

			save_sound.play()
		"Save As":
			save_chart_as_window.popup_centered()


func _on_edit_index_pressed(index: int) -> void:
	var item_text := edit.get_item_text(index)
	match item_text:
		"Edit Chart Metadata":
			edit_chart_metadata_window.popup()
		"Undo":
			pass
		"Redo":
			pass


func _on_songs_folder_dialog_dir_selected(dir: String) -> void:
	songs_folder = dir
	songs_folder_changed.emit()


func update_editor_indexes() -> void:
	for index: int in strumlines.get_child_count():
		var node := strumlines.get_child(index)
		var target: Strumline = node.target
		target.editor_index = index


func _on_view_index_pressed(index: int) -> void:
	var item_text := view.get_item_text(index)
	match item_text:
		"Hitsounds":
			hitsounds = not hitsounds
			hitsounds_changed.emit(hitsounds)
			view.set_item_checked(index, hitsounds)
		"Sound Settings":
			sound_settings_window.song_volume_slider.value = song_player.volume_linear * 100.0
			sound_settings_window.hitsound_volume_slider.value = hitsound_volume * 100.0
			sound_settings_window.popup()


func clear_game_settings() -> void:
	chart = null
	metadata = null
	last_play_time = -1
	Game.load_settings[&"chart"] = null
	Game.load_settings[&"chart_keep"] = false


func setup_shortcuts() -> void:
	var save_shortcut := Shortcut.new()
	var save_key_event := InputEventKey.new()
	save_key_event.keycode = KEY_S
	save_key_event.ctrl_pressed = true
	save_key_event.command_or_control_autoremap = true # Swaps Ctrl for Command on Mac.
	save_shortcut.events = [save_key_event]
	file.set_item_shortcut(2, save_shortcut)
