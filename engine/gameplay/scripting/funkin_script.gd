class_name FunkinScript
extends Node


@warning_ignore_start("unused_parameter")

var conductor: Conductor:
	get:
		return Conductor.instance

var game: Game:
	get:
		return Game.instance

var player: Character:
	set(value):
		if game:
			game.player = value
	get:
		if game:
			return game.player
		else:
			return null

var opponent: Character:
	set(value):
		if game:
			game.opponent = value
	get:
		if game:
			return game.opponent
		else:
			return null

var spectator: Character:
	set(value):
		if game:
			game.spectator = value
	get:
		if game:
			return game.spectator
		else:
			return null

var stage: Stage:
	set(value):
		if game:
			game.stage = value
	get:
		if game:
			return game.stage
		else:
			return null

var camera: FunkinCamera2D:
	get:
		return FunkinCamera2D.instance


var hud: Node:
	get:
		if game:
			return game.hud
		else:
			return null

var player_strumline: Strumline2D:
	get:
		if hud and "player_strumline" in hud and hud.player_strumline is Strumline2D:
			return hud.player_strumline
		else:
			return null

var opponent_strumline: Strumline2D:
	get:
		if hud and "opponent_strumline" in hud and hud.opponent_strumline is Strumline2D:
			return hud.opponent_strumline
		else:
			return null


var asset_loader: AssetLoader
var event_manager: EventManager
var rating_manager: RatingManager
var countdown_container: CountdownContainer


func _init() -> void:
	await tree_entered
	_initialize_variables()


func _ready_post() -> void:
	pass


func _on_beat_hit(beat: int) -> void:
	pass


func _on_step_hit(step: int) -> void:
	pass


func _on_measure_hit(measure: int) -> void:
	pass


func _on_song_start() -> void:
	pass


func _on_song_finished() -> void:
	pass


func _on_back_to_menus() -> void:
	pass


func _on_event_prepare(event: EventData) -> void:
	pass


func _on_event_hit(event: EventData) -> void:
	pass


func _on_note_prepare(note: NoteData, strumline_key: StringName) -> void:
	pass


func _on_note_hit(note: NoteData, strumline_key: StringName) -> void:
	pass


func _on_note_missed(note: NoteData, strumline_key: StringName) -> void:
	pass


func _on_note_spawned(note: Note2D, strumline_key: StringName) -> void:
	pass


func _initialize_variables() -> void:
	if conductor:
		conductor.beat_hit.connect(_on_beat_hit)
		conductor.step_hit.connect(_on_step_hit)
		conductor.measure_hit.connect(_on_measure_hit)

	if game:
		game.ready_post.connect(_ready_post)
		game.song_start.connect(_on_song_start)
		game.song_finished.connect(_on_song_finished)
		game.back_to_menus.connect(_on_back_to_menus)

		for strumline_id: StringName in game.strumlines:
			var strumline := game.strumlines[strumline_id]
			strumline.note_prepare.connect(_on_note_prepare.bind(strumline_id))
			strumline.note_hit.connect(_on_note_hit.bind(strumline_id))
			strumline.note_missed.connect(_on_note_missed.bind(strumline_id))

	if player_strumline:
		player_strumline.note_spawned.connect(_on_note_spawned.bind(&"player"))

	if opponent_strumline:
		opponent_strumline.note_spawned.connect(_on_note_spawned.bind(&"opponent"))

	event_manager = get_tree().get_first_node_in_group(&"EventManager")
	if event_manager:
		event_manager.event_hit.connect(_on_event_hit)
		event_manager.event_prepare.connect(_on_event_prepare)

	asset_loader = get_tree().get_first_node_in_group(&"AssetLoader")
	rating_manager = get_tree().get_first_node_in_group(&"RatingManager")
	countdown_container = get_tree().get_first_node_in_group(&"CountdownContainer")
