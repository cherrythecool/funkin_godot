extends OptionButton


func _on_chart_editor_snap_changed(value: float) -> void:
	var approximate_snap := roundf(16.0 / value)
	var snap_string := str(int(approximate_snap))

	for index: int in item_count:
		var item_text := get_item_text(index)
		if item_text == snap_string:
			select(index)
			break
