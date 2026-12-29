extends TabContainer


func _ready() -> void:
	for index: int in get_tab_count():
		set_tab_tooltip(index, get_tab_control(index).tooltip_text)
