class_name ShadowLight
extends Light3D
## A light of the map that casts shadows, unless the options of this PC turn them off (X111-A).


func _ready() -> void:
	Options.changed.connect(_apply_options)
	_apply_options()


func _apply_options() -> void:
	shadow_enabled = Options.shadows
