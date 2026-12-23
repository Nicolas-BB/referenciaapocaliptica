extends GutTest
## Tests for how game/world/field.gd divides the open ground (W63-A).

const WHOLE := Rect2(-100, -80, 200, 160)
const HOLE := Rect2(60, -20, 40, 50)


func test_the_parts_around_the_first_stop_cover_the_rest_once() -> void:
	var parts := Field.around(WHOLE, HOLE)
	var area := HOLE.get_area()
	for part in parts:
		area += part.get_area()
		assert_false(part.intersects(HOLE))
	assert_almost_eq(area, WHOLE.get_area(), 0.01)


func test_the_pieces_are_small_and_cover_the_whole() -> void:
	var pieces := Field.split(WHOLE, 56.0)
	var area := 0.0
	for piece in pieces:
		area += piece.get_area()
		assert_lte(piece.size.x, 56.0)
		assert_lte(piece.size.y, 56.0)
	assert_eq(pieces.size(), 12)
	assert_almost_eq(area, WHOLE.get_area(), 0.01)
