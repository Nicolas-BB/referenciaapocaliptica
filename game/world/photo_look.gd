class_name PhotoLook
extends Node
## Takes the color off the map during the photo, and gives it back little by little, as a picture
## being developed (PES-61, N183-A). Only the 3D map changes: the life, the ammo and the texts are
## drawn apart, and keep their colors (H45-A).
## The map already goes through the color adjustment of its Environment, so this costs nothing.

@export var power_ups: PowerUps

var _environment: Environment
var _saturation := 1.0  # of the map, out of the photo


func _ready() -> void:
	_environment = get_viewport().find_world_3d().environment
	if _environment == null or not _environment.adjustment_enabled:
		set_process(false)  # the test maps
		return
	_saturation = _environment.adjustment_saturation


func _process(_delta: float) -> void:
	var color := PowerUpRules.photo_color(power_ups.photo_left)
	_environment.adjustment_saturation = _saturation * color


## The Environment outlives this scene, when leaving the match loads it again (L8-A).
func _exit_tree() -> void:
	if _environment != null:
		_environment.adjustment_saturation = _saturation
