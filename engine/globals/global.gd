extends Node


var fullscreened: bool = false:
	set(value):
		if main_window.unresizable:
			return

		if not Engine.is_embedded_in_editor():
			main_window.mode = Window.MODE_EXCLUSIVE_FULLSCREEN if value else Window.MODE_WINDOWED
	get:
		if Engine.is_embedded_in_editor():
			return false
		else:
			return main_window.mode != Window.MODE_WINDOWED

var game_size: Vector2:
	get:
		return get_viewport().get_visible_rect().size

var version: String = "Unknown"
var was_paused: bool = false
var main_window: Window = null

var is_mobile: bool = false
var use_high_dpi: bool = false
var disable_pausing: bool = false


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS

	# clear color without changing in editor
	RenderingServer.set_default_clear_color(Color.BLACK)

	main_window = get_window()
	main_window.focus_entered.connect(_on_focus_enter)
	main_window.focus_exited.connect(_on_focus_exit)

	version = ProjectSettings.get_setting("application/config/version")
	is_mobile = DisplayServer.is_touchscreen_available() and OS.has_feature("mobile")

	SaveData.save_changed.connect(_on_save_changed)
	SaveData.save_loaded.connect(_on_save_loaded)


func _on_focus_enter() -> void:
	if not SaveData.get_save_value(&"core", "pause_when_unfocused"):
		return

	if disable_pausing:
		return

	get_tree().paused = was_paused


func _on_focus_exit() -> void:
	if not SaveData.get_save_value(&"core", "pause_when_unfocused"):
		return

	was_paused = get_tree().paused

	if disable_pausing:
		return

	get_tree().paused = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_pressed():
		return

	if event.is_action(&"menu_fullscreen"):
		fullscreened = not fullscreened
		get_viewport().set_input_as_handled()
	elif event.is_action(&"menu_reload"):
		SceneManager.reload_current_scene()
		get_viewport().set_input_as_handled()


func _on_save_changed(file: StringName, key: Variant) -> void:
	var value: Variant = SaveData.get_save_value(file, key)
	if file != &"core" or value == null:
		return

	match key:
		"max_fps":
			Engine.max_fps = value
		"vsync_enabled":
			if value:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ADAPTIVE)
			else:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _on_save_loaded(file: StringName) -> void:
	if file != &"core":
		return

	use_high_dpi = (
		(not Engine.is_embedded_in_editor()) and
		OS.has_feature("pc") and
		ProjectSettings.get_setting("display/window/dpi/allow_hidpi", true) and
		SaveData.get_save_value(&"core", "scale_with_dpi", true)
	)

	if use_high_dpi:
		var dpi_scale: float = DisplayServer.screen_get_scale()
		if dpi_scale != 1.0:
			get_window().size *= dpi_scale
			get_window().move_to_center()
