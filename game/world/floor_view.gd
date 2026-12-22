class_name FloorView
extends Node3D
## A part of the map drawn only while the camera of this PC is on its floor or below, to spare the
## weak PCs: the street under the office is never seen from upstairs. Only the picture goes away;
## the collisions, the zombies and the sounds stay.

## m over the origin of the node: with the camera higher than this, nothing is drawn.
@export var height := 4.0


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	visible = camera != null and camera.global_position.y < global_position.y + height
