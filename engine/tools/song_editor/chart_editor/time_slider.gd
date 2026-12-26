extends HSlider


@export var chart_editor: Control

var dragging := false


func _ready() -> void:
	drag_started.connect(_on_drag_started)
	drag_ended.connect(_on_drag_ended)


func _process(_delta: float) -> void:
	if dragging:
		return

	value = Conductor.time / Conductor.target_length


func _on_drag_started() -> void:
	dragging = true


func _on_drag_ended(value_changed_: bool) -> void:
	dragging = false

	if not value_changed_:
		return

	chart_editor.shift_time((value * Conductor.target_length) - Conductor.time)
