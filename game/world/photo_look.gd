class_name PhotoLook
extends Node
## Takes the color off the map during the photo, and gives it back little by little, as a picture
## being developed (PES-61, N183-A). Only the 3D map changes: the life, the ammo and the texts are
## drawn apart, and keep their colors (H45-A).
## The map already goes through the color adjustment of its Environment, so this costs nothing. A
## PC with the adjustment off, to run lighter, only turns it on during the photo (X316-Ok).

@export var power_ups: PowerUps

var _environment: Environment
var _saturation := 1.0  # of the map, out of the photo
var _in_photo := false


func _ready() -> void:
	_environment = get_viewport().find_world_3d().environment
	if _environment == null:
		set_process(false)
		return
	_saturation = _environment.adjustment_saturation


func _process(_delta: float) -> void:
	var color := PowerUpRules.photo_color(power_ups.photo_left)
	if color < 1.0:
		_in_photo = true
		_environment.adjustment_enabled = true
		_environment.adjustment_saturation = _saturation * color
	elif _in_photo:
		_give_color_back()


## The Environment outlives this scene, when leaving the match loads it again (L8-A).
func _exit_tree() -> void:
	if _in_photo:
		_give_color_back()


func _give_color_back() -> void:
	_in_photo = false
	_environment.adjustment_enabled = Options.color_effects
	_environment.adjustment_saturation = _saturation
