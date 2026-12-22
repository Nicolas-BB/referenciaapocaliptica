class_name Rain
extends Node3D
## The sound of the rain (N121-A): every AudioStreamPlayer3D inside this node plays it, from its
## own place in the map, and each one from another moment of the sound. Every PC plays its own,
## in the match and behind the main menu (X176-A).


func _ready() -> void:
	var places := get_children()
	for i in places.size():
		var place := places[i] as AudioStreamPlayer3D
		place.max_distance = StormRules.RAIN_RANGE
		place.unit_size = StormRules.RAIN_UNIT_SIZE
		place.play(StormRules.rain_start(i, places.size(), place.stream.get_length()))
