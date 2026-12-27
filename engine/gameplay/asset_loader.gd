class_name AssetLoader
extends Node


@export_group("Change Song", "song_")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var song_change := false
@export var song_name: StringName = &""
@export var song_difficulty: StringName = &""
@export_dir var song_folder: String = ""

@export var assets: SongAssets

@export var song_player: AudioStreamPlayer

@export_group("Parents of Assets")
@export var characters_parent: Node
@export var stage_parent: Node
@export var hud_parent: Node
@export var scripts_parent: Node
@export var note_types_parent: Node


func _ready() -> void:
	if song_change:
		if not song_name.is_empty():
			Game.load_settings[&"song_name"] = song_name

		if not song_difficulty.is_empty():
			Game.load_settings[&"song_difficulty"] = song_difficulty

		if not song_folder.is_empty():
			Game.load_settings[&"songs_folder"] = song_folder
	else:
		song_name = Game.load_settings[&"song_name"]
		song_difficulty = Game.load_settings[&"song_difficulty"]
		song_folder = Game.load_settings[&"songs_folder"]

	if Game.instance:
		Game.instance.chart_loaded.connect(load_note_types)


func clear_assets() -> void:
	assets = null


func load_assets() -> void:
	if ResourceLoader.exists("%s/%s/assets.tres" % [song_folder, song_name]):
		assets = load("%s/%s/assets.tres" % [song_folder, song_name])
	if not is_instance_valid(assets):
		assets = SongAssets.new()

	if not is_instance_valid(assets):
		printerr("Tried to load assets without any assets!")
		return

	var player: Character = Game.instance.player
	var opponent: Character = Game.instance.opponent
	var spectator: Character = Game.instance.spectator

	# loading characters
	if is_instance_valid(characters_parent):
		player = assets.get_player().instantiate()
		if Game.instance.strumlines.has(&"player"):
			player.strumline = Game.instance.strumlines[&"player"]

		opponent = assets.get_opponent().instantiate()
		if Game.instance.strumlines.has(&"opponent"):
			opponent.strumline = Game.instance.strumlines[&"opponent"]

		spectator = assets.get_spectator().instantiate()
		if Game.instance.strumlines.has(&"spectator"):
			spectator.strumline = Game.instance.strumlines[&"spectator"]

		Game.instance.player = player
		Game.instance.opponent = opponent
		Game.instance.spectator = spectator

		characters_parent.add_child(spectator)
		characters_parent.add_child(player)
		characters_parent.add_child(opponent)

	# loading stage
	if is_instance_valid(stage_parent):
		var stage: Stage = assets.get_stage().instantiate()
		Game.instance.stage = stage

		if player:
			if stage.spawn_player:
				stage.spawn_player.adjust_character(player, true)
			if not player.starts_as_player:
				player.scale *= Vector2(-1.0, 1.0)

		if opponent:
			if stage.spawn_opponent:
				stage.spawn_opponent.adjust_character(opponent)
			if opponent.starts_as_player:
				opponent.scale *= Vector2(-1.0, 1.0)

		if spectator:
			if stage.spawn_spectator:
				stage.spawn_spectator.adjust_character(spectator)

		if is_instance_valid(stage_parent):
			stage_parent.add_child(stage)

	# loading hud
	if is_instance_valid(hud_parent):
		var hud: Node = assets.get_hud().instantiate()
		var hud_skin := assets.get_hud_skin()
		if "hud_skin" in hud:
			hud.hud_skin = hud_skin

		Game.instance.hud = hud
		hud_parent.add_child(hud)

		if "player_strumline" in hud and hud.player_strumline is Strumline2D:
			hud.player_strumline.skin = assets.get_player_note_skin()
		if "opponent_strumline" in hud and hud.opponent_strumline is Strumline2D:
			hud.opponent_strumline.skin = assets.get_opponent_note_skin()

		Game.instance.pause_menu = hud_skin.get_pause_menu()


func load_scripts(song: String, songs_folder: String) -> void:
	if not is_instance_valid(scripts_parent):
		printerr("Tried to load scripts without parent node!")
		return

	# load scripts from songs folder by default like tracks
	var script_path := "%s/%s/scripts" % [songs_folder, song]
	var files := ResourceLoader.list_directory(script_path)
	for file: String in files:
		var resource: Resource = load("%s/%s" % [script_path, file])
		if resource is PackedScene:
			var script: PackedScene = resource as PackedScene
			var script_instance: Node = script.instantiate()
			scripts_parent.add_child(script_instance)

	if not is_instance_valid(assets):
		return

	for script: PackedScene in assets.scripts:
		if not is_instance_valid(script):
			continue

		var script_instance: Node = script.instantiate()
		scripts_parent.add_child(script_instance)


func load_note_types(chart: Chart) -> void:
	var types: Array[StringName] = []
	for strumline: Strumline in chart.strumlines.values():
		for type: StringName in strumline.note_types:
			if type not in types:
				types.append(type)

	if types.is_empty() or not is_instance_valid(note_types_parent):
		return

	if is_instance_valid(assets):
		for type: StringName in assets.note_types:
			if type in types:
				var note_type := assets.note_types[type].instantiate()
				note_types_parent.add_child(note_type)
				types.erase(type)

	# js in case that was all, no need to dir search
	if types.is_empty():
		return

	# load types from notes/types folder in module by default +
	# base game ones if the mod doesn't override
	var type_paths: PackedStringArray = [
		"res://mods/%s/notes/types" % ModSwitcher.current_module,
		"res://mods/%s/notes_types" % ModSwitcher.current_module,
		"res://mods/%s/notes" % ModSwitcher.current_module,
		"res://engine/gameplay/notes/types",
	]

	var handled: Array[StringName] = [&"default"]

	for type: StringName in types:
		var found := false
		for types_path: String in type_paths:
			var path := "%s/%s.tscn" % [types_path, type]
			if not ResourceLoader.exists(path, "PackedScene"):
				path = "%s/%s.tscn" % [types_path, type.to_snake_case()]

			if not ResourceLoader.exists(path, "PackedScene"):
				continue

			var scene: PackedScene = load(path)
			var note_type := scene.instantiate()
			note_types_parent.add_child(note_type)
			found = true
			break

		if (not found) and type not in handled:
			push_warning("Missing note type with name '%s', tried snake case as well as full type name" % type)
