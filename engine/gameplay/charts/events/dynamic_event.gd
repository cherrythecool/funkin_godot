class_name DynamicEvent
extends EventData



func _init(
	name_: StringName = &"oops",
	time_: float = 0,
	data_: Variant = [],
) -> void:
	name = name_
	time = time_
	data[&"values"] = data_
