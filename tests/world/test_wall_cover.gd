extends GutTest
## Every wall of the map hides what is behind it, and the glass never does.

const OFFICE_MAP := preload("res://game/world/office_map.tscn")


func test_every_wall_of_the_map_gets_a_cover() -> void:
	var map: Node3D = add_child_autofree(OFFICE_MAP.instantiate())
	await wait_process_frames(3)
	var walls := get_tree().get_nodes_in_group(WallCover.GROUP)
	assert_eq(
		walls.size(), 8, "the office, the balcony, the stairs, the reception, the street, 3 regions"
	)
	for wall in walls:
		assert_true(map.is_ancestor_of(wall))
		var covers := wall.find_children("*", "OccluderInstance3D", false, false)
		assert_eq(covers.size(), 1, wall.name)
		var shape: ArrayOccluder3D = (covers[0] as OccluderInstance3D).occluder
		assert_gt(shape.vertices.size(), 0, wall.name)


func test_no_piece_of_the_map_is_drawn_beyond_the_range() -> void:
	var map: Node3D = add_child_autofree(OFFICE_MAP.instantiate())
	await wait_process_frames(3)
	var endless := map.find_children("*", "GeometryInstance3D", true, false).filter(
		func(piece: GeometryInstance3D) -> bool:
			var end := piece.visibility_range_end
			return end <= 0.0 or end > WallCover.RANGE
	)
	assert_eq(endless, [])


func test_the_glass_covers_nothing() -> void:
	var map: Node3D = add_child_autofree(OFFICE_MAP.instantiate())
	for path: String in ["Glass", "Reception/Glass"]:
		assert_false(map.get_node(path).is_in_group(WallCover.GROUP), path)
