extends Control


@export var bumps: bool = false
@export var bump_amount: Vector2 = Vector2(0.03, 0.03)
@export var bump_interval: int = 4
@export var zoom_lerping: bool = true

@export var player_strumline: Strumline2D
@export var opponent_strumline: Strumline2D

@export var health_bar: CanvasItem
@export var countdown_container: CanvasItem
@export var time_bar: ProgressBar
@export var rating_container: Node2D

@export var hud_skin: HUDSkin:
	set(v):
		hud_skin = v
		rating_textures = hud_skin.get_rating_textures()

var game: Game

var downscroll: bool = false:
	set(value):
		downscroll = value
		set_downscroll(value)

var middlescroll: bool = false:
	set(value):
		middlescroll = value
		set_middlescroll(value)

var rating_tween: Tween
var rating_textures: Dictionary[StringName, Texture2D] = {}
var toggle_visible := true

signal setup
signal downscroll_changed(downscroll: bool)


func _ready() -> void:
	if is_instance_valid(Game.instance):
		game = Game.instance
		game.hud_setup.connect(_on_setup)
	else:
		process_mode = Node.PROCESS_MODE_DISABLED
		return

	Conductor.beat_hit.connect(_on_beat_hit)

	downscroll = SaveData.get_save_value(&"core", "downscroll")
	middlescroll = SaveData.get_save_value(&"core", "middlescroll")


func _on_setup() -> void:
	if rating_container and not rating_container.hud_skin:
		rating_container.hud_skin = hud_skin

	if countdown_container and not countdown_container.hud_skin:
		countdown_container.hud_skin = hud_skin

	var strumlines := game.strumlines
	if player_strumline:
		if strumlines.has(&"player"):
			var plr_strums := strumlines[&"player"]
			player_strumline.parent = plr_strums
		else:
			player_strumline.hide()

	if strumlines.has(&"opponent"):
		var opp_strums := strumlines[&"opponent"]
		opp_strums.note_hit.connect(_on_first_opponent_note, CONNECT_ONE_SHOT)

		if opponent_strumline:
			opponent_strumline.parent = opp_strums
	else:
		if opponent_strumline:
			opponent_strumline.hide()

	set_downscroll(downscroll)
	setup.emit()


func _on_beat_hit(beat: int) -> void:
	if beat <= 0 or not (game.playing and bumps):
		return

	if beat % bump_interval == 0:
		scale += bump_amount


func _process(delta: float) -> void:
	if not (game.playing and zoom_lerping):
		return

	scale = scale.lerp(Vector2.ONE, delta * 3.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_game_hud"):
		toggle_visible = not toggle_visible

		if health_bar:
			health_bar.visible = toggle_visible

		if rating_container:
			if not rating_container.visible:
				rating_container.modulate.a = 0.0

			rating_container.visible = toggle_visible

		if countdown_container:
			countdown_container.visible = toggle_visible

		if time_bar:
			time_bar.visible = toggle_visible and SaveData.get_save_value(&"core", "time_bar_show")


func _on_first_opponent_note(_note: NoteData) -> void:
	bumps = true


func set_downscroll(value: bool) -> void:
	if player_strumline:
		player_strumline.downscroll = value
		player_strumline.position.y = 720.0 - 100.0 if value else 100.0

	if opponent_strumline:
		opponent_strumline.downscroll = value
		opponent_strumline.position.y = 720.0 - 100.0 if value else 100.0

	downscroll_changed.emit(value)


func set_middlescroll(value: bool) -> void:
	if player_strumline:
		player_strumline.position.x = 640.0 if value else 960.0

	if opponent_strumline:
		opponent_strumline.visible = not value
		opponent_strumline.position.x = 320.0
