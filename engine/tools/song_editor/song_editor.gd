extends Control


static var last_tab_selected: int = 1

@export var tabs: TabContainer


func _ready() -> void:
	Global.disable_pausing = true
	tabs.current_tab = last_tab_selected
	tabs.tab_selected.connect(_on_tabs_tab_selected)


func _exit_tree() -> void:
	Global.disable_pausing = false


func _on_tabs_tab_selected(tab: int) -> void:
	last_tab_selected = tab
