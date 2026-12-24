extends FunkinScript


func _on_note_prepare(note: NoteData, _strumline_key: StringName) -> void:
	if note.type != &"No Animation" and note.type != &"noanim":
		return

	note.sing_animations = false
	note.miss_animations = false
