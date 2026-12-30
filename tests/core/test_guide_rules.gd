extends GutTest
## Tests for the cat that guides the group, in game/core/guide_rules.gd (RF-30).

const FAR := Vector3(500, 0, 0)

var _puzzles: Array[Vector3] = [Vector3.ZERO, Vector3(100, 0, 0)]


func test_the_region_is_the_closest_puzzle_within_reach() -> void:
	assert_eq(GuideRules.region_of(Vector3(10, 0, 0), _puzzles), 0)
	assert_eq(GuideRules.region_of(Vector3(60, 0, 0), _puzzles), 1)
	assert_eq(GuideRules.region_of(FAR, _puzzles), -1)
	assert_eq(GuideRules.region_of(Vector3.ZERO, []), -1, "a map with no puzzle")


func test_goes_with_most_of_the_group() -> void:
	assert_eq(GuideRules.busiest([1, 0, 1], 0), 1)
	assert_eq(GuideRules.busiest([1, 0], 0), 0, "a tie does not move it")
	assert_eq(GuideRules.busiest([1, -1, -1], 0), 1, "who is in no region does not count")
	assert_eq(GuideRules.busiest([-1], 0), -1)
	assert_eq(GuideRules.busiest([], 0), -1)


func test_waits_for_who_falls_behind() -> void:
	assert_false(GuideRules.must_wait(false, 9.9))
	assert_true(GuideRules.must_wait(false, 10.1))
	assert_true(GuideRules.must_wait(true, 9.0), "only goes on when they are close")
	assert_false(GuideRules.must_wait(true, 6.9))


func test_measures_to_the_closest_player() -> void:
	assert_eq(GuideRules.closest(Vector3.ZERO, [FAR, Vector3(3, 0, 4)]), 5.0)
	assert_eq(GuideRules.closest(Vector3.ZERO, []), INF)


func test_picks_the_closest_clue_not_shown_yet() -> void:
	var clues: Array[Vector3] = [Vector3(9, 0, 0), Vector3(2, 0, 0), Vector3(5, 0, 0)]
	assert_eq(GuideRules.next_clue(clues, [], Vector3.ZERO), 1)
	assert_eq(GuideRules.next_clue(clues, [clues[1]], Vector3.ZERO), 2)
	assert_eq(GuideRules.next_clue(clues, clues, Vector3.ZERO), -1)


func test_walks_round_the_corners_of_the_path() -> void:
	var path := PackedVector3Array([Vector3.ZERO, Vector3(4, 0, 0), Vector3(4, 0, 4)])
	assert_eq(GuideRules.length(path), 8.0)
	assert_eq(GuideRules.advance(path, 6.0)[0], Vector3(4, 0, 2))
	assert_eq(GuideRules.advance(path, 6.0).size(), 2)
	assert_eq(GuideRules.advance(path, 50.0), PackedVector3Array([Vector3(4, 0, 4)]))
	assert_eq(path.size(), 3, "the path given stays as it was")


func test_stops_short_of_the_clue() -> void:
	var path := PackedVector3Array([Vector3.ZERO, Vector3(4, 0, 0)])
	assert_eq(GuideRules.shorten(path, 1.0)[-1], Vector3(3, 0, 0))
	assert_eq(GuideRules.shorten(path, 9.0), PackedVector3Array([Vector3.ZERO]))
