class_name Chart
extends Resource


@export var strumlines: Dictionary[StringName, Strumline] = {}
@export var events: Array[EventData] = []
@export var timing_changes: Array[TimingChange] = []
@export var scroll_speed: float = 1.0


static func sort_by_time(a: Variant, b: Variant) -> bool:
	return a.time < b.time


static func sort_events(a: EventData, b: EventData) -> bool:
	if (
		is_equal_approx(a.time, 0.0) and
		is_equal_approx(a.time, b.time) and
		a.trigger_before_countdown != b.trigger_before_countdown
	):
		return a.trigger_before_countdown
	else:
		return sort_by_time(a, b)


static func load_chart(song_folder: String, difficulty: StringName) -> Chart:
	if not song_folder.ends_with("/"):
		song_folder = song_folder + "/"

	difficulty = difficulty.to_lower()

	if ResourceLoader.exists("%scharts/%s.res" % [song_folder, difficulty]):
		return load("%scharts/%s.res" % [song_folder, difficulty])
	elif VSliceChart.is_vslice(song_folder, difficulty):
		return VSliceChart.load_vslice(song_folder, difficulty)
	elif LegacyFunkinChart.is_legacy(song_folder, difficulty):
		return LegacyFunkinChart.load_legacy(song_folder, difficulty)
	elif CodenameChart.is_codename(song_folder, difficulty):
		return CodenameChart.load_codename(song_folder, difficulty)
	else:
		return failed_load(song_folder, difficulty)


static func failed_load(song_folder: String, difficulty: StringName) -> Chart:
	printerr("Song %s with difficulty %s could not be found" % [song_folder, difficulty])
	return null


func _init() -> void:
	strumlines[&"player"] = Strumline.new()
	strumlines[&"player"].editor_index = -3

	strumlines[&"opponent"] = Strumline.new()
	strumlines[&"opponent"].editor_index = -2

	strumlines[&"spectator"] = Strumline.new()
	strumlines[&"spectator"].editor_index = -1


func sort() -> void:
	for key: StringName in strumlines:
		strumlines[key].sort_notes()

	timing_changes.sort_custom(sort_by_time)
	events.sort_custom(sort_events)


func remove_stacked_notes(min_time: float = 0.005) -> int:
	var total_stacked: int = 0

	for key: StringName in strumlines:
		var strumline := strumlines[key]
		var notes: Array[NoteData] = strumline.notes
		var last_times: Dictionary[int, float] = {}

		var index: int = 0
		while index < notes.size() and not notes.is_empty():
			var note: NoteData = notes[index]
			if not last_times.has(note.direction):
				last_times[note.direction] = note.time
				index += 1
				continue

			if absf(note.time - last_times[note.direction]) <= min_time:
				notes.remove_at(index)
				total_stacked += 1
				continue

			last_times[note.direction] = note.time
			index += 1

	return total_stacked


func generate_default_events() -> void:
	var found_camera_pan: bool = false
	for event: EventData in events:
		if event is CameraPan and event.time <= 0.001:
			found_camera_pan = true
			break

	if not found_camera_pan:
		events.push_front(CameraPan.new())


func snap_starting_events() -> void:
	for event: EventData in events:
		if event.time <= 0.001 and event.trigger_before_countdown:
			event.time = 0.0


func set_timings() -> void:
	for change: TimingChange in timing_changes:
		change.measure = Conductor.get_measure_at_time(change.time, timing_changes)
		change.beat = Conductor.get_beat_at_time(change.time, timing_changes)
		change.step = Conductor.get_step_at_time(change.time, timing_changes)

	for strumline: Strumline in strumlines.values():
		for note: NoteData in strumline.notes:
			NoteData.set_timings(note, timing_changes)


func prepare_for_save() -> void:
	remove_stacked_notes()
	generate_default_events()
	snap_starting_events()
	sort()
	set_timings()
