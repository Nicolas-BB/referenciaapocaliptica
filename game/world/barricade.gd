class_name Barricade
extends Node3D
## An entry in an outside wall, where the zombies come in (RF-24, W8-A, W9-A): a window, with a
## dark frame, or a hole in the wall, a little narrower (X15-A). The opening is cut out of the
## wall in the map; this node brings the dark yard outside it (W10-A), where the zombies
## appear, and an invisible blocker in the opening, on a physics layer only the players
## collide with, so they never leave. The origin of the node is on the floor, in the middle of
## the opening, on the inner face of the wall, and +Z points inside.
## The horde draws the entry of each zombie, which walks in through it (Z30-A).

const GROUP := &"barricades"

## A window or a hole in the wall: the same rules, another look (W8-A).
@export var kind := BarricadeRules.Kind.WINDOW

@onready var _blocker_shape: BoxShape3D = ($Blocker/Shape as CollisionShape3D).shape
@onready var _frame: Node3D = $Frame


func _ready() -> void:
	_frame.visible = kind == BarricadeRules.Kind.WINDOW
	_blocker_shape.size.x = BarricadeRules.width(kind)


## Where a zombie of this entry appears, in the yard (W10-A).
func spawn_position() -> Vector3:
	return to_global(BarricadeRules.SPAWN_POINT)


## In front of the opening, outside: the first point of the way in (Z30-A).
func outside_position() -> Vector3:
	return to_global(BarricadeRules.OUTSIDE_POINT)


## Through the opening, inside: from here on, the zombie chases the players.
func inside_position() -> Vector3:
	return to_global(BarricadeRules.INSIDE_POINT)
