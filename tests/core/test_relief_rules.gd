extends GutTest
## Tests for the edge of a picture with thickness in game/core/relief_rules.gd.

const EDGE := 0.5


func test_an_empty_or_full_picture_has_no_edge() -> void:
	assert_eq(ReliefRules.outline(_picture([]), EDGE).size(), 0)
	var full := Image.create_empty(6, 6, false, Image.FORMAT_RGBA8)
	full.fill(Color.WHITE)
	assert_eq(ReliefRules.outline(full, EDGE).size(), 0)


func test_the_edge_of_a_shape_closes() -> void:
	var pieces := ReliefRules.outline(_picture([Rect2i(2, 2, 4, 3)]), EDGE)
	assert_gt(pieces.size(), 0)
	assert_true(_closes(pieces))


func test_a_hole_has_its_own_edge() -> void:
	var ring := _picture([Rect2i(1, 1, 7, 7)])
	var without_hole := ReliefRules.outline(ring, EDGE).size()
	ring.fill_rect(Rect2i(3, 3, 3, 3), Color.TRANSPARENT)
	var pieces := ReliefRules.outline(ring, EDGE)
	assert_gt(pieces.size(), without_hole)
	assert_true(_closes(pieces))


func test_shapes_that_touch_by_a_corner_close() -> void:
	for first_row: int in [2, 4]:
		var pieces := ReliefRules.outline(
			_picture([Rect2i(2, first_row, 2, 2), Rect2i(4, 6 - first_row, 2, 2)]), EDGE
		)
		assert_true(_closes(pieces))


func test_the_picture_stays_on_the_right() -> void:
	var middle := Vector2(4.0, 4.0)
	for piece in ReliefRules.outline(_picture([Rect2i(2, 2, 4, 4)]), EDGE):
		var walk := piece[1] - piece[0]
		assert_gt(walk.cross(middle - piece[0]), 0.0)


func _picture(shapes: Array) -> Image:
	var image := Image.create_empty(9, 9, false, Image.FORMAT_RGBA8)
	for shape: Rect2i in shapes:
		image.fill_rect(shape, Color.WHITE)
	return image


## True when every piece goes on from the end of another one.
func _closes(pieces: Array[PackedVector2Array]) -> bool:
	var starts: Array[Vector2] = []
	var ends: Array[Vector2] = []
	for piece in pieces:
		starts.append(piece[0].snappedf(0.001))
		ends.append(piece[1].snappedf(0.001))
	starts.sort()
	ends.sort()
	return starts == ends
