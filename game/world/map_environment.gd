extends WorldEnvironment
## The glow of the lights and the color adjustment of a map, unless the options of this PC turn
## them off (X316-Ok). The two go together: with any of them on, Godot draws the whole picture once
## more, and that is what weighs. The photo still takes the color off (see [PhotoLook]).


func _ready() -> void:
	Options.changed.connect(_apply_options)
	_apply_options()


func _apply_options() -> void:
	environment.glow_enabled = Options.color_effects
	environment.adjustment_enabled = Options.color_effects
