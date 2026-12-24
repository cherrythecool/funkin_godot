extends Window


@export var chart_editor: Control
@export var song_volume_slider: HSlider
@export var hitsound_volume_slider: HSlider


func _on_close_requested() -> void:
	hide()


func _on_save_button_pressed() -> void:
	_on_close_requested()


func _on_song_volume_slider_value_changed(value: float) -> void:
	chart_editor.song_volume = value / 100.0
	chart_editor.song_player.volume_linear = value / 100.0


func _on_hitsound_volume_slider_value_changed(value: float) -> void:
	chart_editor.hitsound_volume = value / 100.0
	chart_editor.hitsound_volume_changed.emit()
