extends GutTest
## Tests for the rules of the build mode: names, grid and places (PES-42, N89-A).

const BuildRules := preload("res://game/dev/build_rules.gd")


func test_the_parts_of_a_piece_have_its_name_and_more_words() -> void:
	assert_true(BuildRules.is_part("Desk1", "Desk1LegWest"))
	assert_true(BuildRules.is_part("HallTable", "HallTableObstacle"))


func test_other_pieces_are_not_parts() -> void:
	assert_false(BuildRules.is_part("Desk1", "Desk1"))
	assert_false(BuildRules.is_part("Desk1", "Desk10"))
	assert_false(BuildRules.is_part("HallTable", "HallTable2Obstacle"))
	assert_false(BuildRules.is_part("Desk1", "Desk2LegWest"))


func test_a_copy_gets_the_first_free_number() -> void:
	assert_eq(BuildRules.copy_name("Desk2", ["Desk1", "Desk2"]), "Desk3")
	assert_eq(BuildRules.copy_name("Fern", ["Fern"]), "Fern2")
	assert_eq(BuildRules.copy_name("Fern2", ["Fern", "Fern1", "Fern2"]), "Fern3")


func test_pieces_stay_on_the_grid() -> void:
	var place := BuildRules.snapped_place(Vector3(1.234, 0.75, -2.66), Vector3.ZERO)
	assert_almost_eq(place, Vector3(1.2, 0.75, -2.7), Vector3.ONE * 0.0001)


func test_a_piece_by_a_wall_keeps_touching_it() -> void:
	var place := BuildRules.snapped_place(Vector3(5.97, 1, 2.34), Vector3.LEFT)
	assert_almost_eq(place, Vector3(5.97, 1, 2.3), Vector3.ONE * 0.0001)


func test_a_piece_turns_around_its_anchor() -> void:
	var from := Transform3D(Basis.IDENTITY, Vector3(1, 0, 0))
	var now := BuildRules.moved(from, Vector3.ZERO, Vector3(5, 0, 0), PI / 2.0)
	assert_almost_eq(now.origin, Vector3(5, 0, -1), Vector3.ONE * 0.0001)


func test_the_turn_between_two_walls() -> void:
	var angle := BuildRules.wall_turn(Vector3.BACK, Vector3.LEFT)
	var front := Basis(Vector3.UP, angle) * Vector3.BACK
	assert_almost_eq(front, Vector3.LEFT, Vector3.ONE * 0.0001)


func test_a_monitor_is_on_top_of_a_turned_desk() -> void:
	var box := AABB(Vector3(-1, -0.05, -0.3), Vector3(2, 0.1, 0.6))
	var place := Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(5, 0.7, 0))
	assert_true(BuildRules.rests_on(Vector3(5, 0.75, 0.8), box, place))
	assert_false(BuildRules.rests_on(Vector3(5.8, 0.75, 0), box, place), "beside it")
	assert_false(BuildRules.rests_on(Vector3(5, 0, 0), box, place), "under it")
	assert_false(BuildRules.rests_on(Vector3(5, 1.2, 0), box, place), "above it")


func test_a_box_has_twelve_edges() -> void:
	var edges := BuildRules.edges(AABB(Vector3.ZERO, Vector3.ONE), Transform3D.IDENTITY)
	assert_eq(edges.size(), 24)
