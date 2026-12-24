extends Window


@export var chart_editor: Control
@export var scroll_speed_box: SpinBox
@export var bpm_box: SpinBox


func _on_close_requested() -> void:
	hide()


func _on_save_button_pressed() -> void:
	_on_close_requested()


func _on_scroll_speed_box_value_changed(value: float) -> void:
	chart_editor.chart.scroll_speed = value


func _on_bpm_box_value_changed(value: float) -> void:
	var chart: Chart = chart_editor.chart
	if chart.timing_changes.is_empty():
		printerr("Please add timing changes next time")

		var tc := TimingChange.new()
		tc.time = 0
		tc.bpm = value
		tc.bpm_changed = true
		chart.timing_changes.push_back(tc)
		return

	chart.timing_changes[0].time = 0
	chart.timing_changes[0].bpm = value
	chart.timing_changes[0].bpm_changed = true
	chart.set_timings()


func _on_chart_editor_chart_loaded() -> void:
	var chart: Chart = chart_editor.chart
	scroll_speed_box.value = chart.scroll_speed

	if chart.timing_changes.is_empty():
		printerr("Please add timing changes holy shit")
		return

	for tc: TimingChange in chart.timing_changes:
		if tc.bpm_changed:
			bpm_box.value = tc.bpm
			break
