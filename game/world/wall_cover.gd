class_name WallCover
extends Node
## Whatever is behind a wall is not drawn, to spare the weak PCs. One of these goes in each map, and
## gives the engine the exact shape of all the walls in it, with the holes of the doors and of the
## windows. The walls are the CSG blocks of [constant GROUP]: the glass must stay out of it.
## Only the picture changes; the collisions, the zombies and the sounds stay.
##
## It also stops drawing each piece of the map beyond [constant RANGE]. The engine takes whatever is
## further than the camera sees as hidden, but measures it in another way: with no range, a far
## building would vanish near the sides of the screen and blink as the player turns.

const GROUP := &"wall_covers"
const RANGE := 150.0  # m to the middle of the piece: as far as the camera of the player sees


func _ready() -> void:
	# The engine only puts the blocks together at the end of this frame.
	get_tree().process_frame.connect(_cover_all, CONNECT_ONE_SHOT)


func _cover_all() -> void:
	if not is_inside_tree():
		return
	var map := get_parent()
	for piece: GeometryInstance3D in map.find_children("*", "GeometryInstance3D", true, false):
		if piece.visibility_range_end == 0.0:
			piece.visibility_range_end = RANGE
	for walls: CSGShape3D in get_tree().get_nodes_in_group(GROUP):
		if map.is_ancestor_of(walls):
			_cover(walls)


func _cover(walls: CSGShape3D) -> void:
	var corners := walls.bake_static_mesh().get_faces()
	var shape := ArrayOccluder3D.new()
	shape.set_arrays(corners, PackedInt32Array(range(corners.size())))
	var cover := OccluderInstance3D.new()
	cover.occluder = shape
	walls.add_child(cover)
