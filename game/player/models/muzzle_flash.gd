class_name MuzzleFlash
extends Node3D
## The fire out of a gun with real bullets (G46-A): each time it shows, it turns to another angle
## and changes its size a little, so that a burst does not look like one still picture. The gun
## shows it and hides it.

const SCENE := "res://game/player/models/muzzle_flash.tscn"


func _ready() -> void:
	visibility_changed.connect(_change)


## One for the menu to show for a moment, for the video card to prepare.
static func sample() -> Node3D:
	return (load(SCENE) as PackedScene).instantiate()


func _change() -> void:
	if is_visible_in_tree():
		rotation.z = randf() * TAU
		scale = Vector3.ONE * randf_range(0.8, 1.2)
