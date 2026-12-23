extends GutTest
## Tests for the pose of a zombie hanging from the bus in game/core/climb_rules.gd.

const UPPER := 0.24
const LOWER := 0.22


func test_the_elbow_keeps_the_length_of_the_arm() -> void:
	for hand: Vector3 in [Vector3(0.3, 0.2, 0), Vector3(0, 0.35, 0.1), Vector3(-0.1, -0.3, 0.2)]:
		var elbow := ClimbRules.elbow(Vector3.ZERO, hand, UPPER, LOWER, Vector3.DOWN)
		assert_almost_eq(elbow.length(), UPPER, 0.001)
		assert_almost_eq(elbow.distance_to(hand), LOWER, 0.001)


func test_the_elbow_bends_the_way_it_is_told() -> void:
	var hand := Vector3(0.3, 0.0, 0.0)
	assert_lt(ClimbRules.elbow(Vector3.ZERO, hand, UPPER, LOWER, Vector3.DOWN).y, 0.0)
	assert_gt(ClimbRules.elbow(Vector3.ZERO, hand, UPPER, LOWER, Vector3.UP).y, 0.0)


func test_too_far_the_arm_points_there() -> void:
	var elbow := ClimbRules.elbow(Vector3.ZERO, Vector3(0, 5, 0), UPPER, LOWER, Vector3.RIGHT)
	assert_true(elbow.is_finite())
	assert_almost_eq(elbow.length(), UPPER, 0.001)
	assert_gt(elbow.normalized().y, 0.9)


func test_a_hand_only_lets_go_for_the_next_bar() -> void:
	assert_eq(ClimbRules.grip(1.0, 0.24), ClimbRules.grip(1.05, 0.24))
	assert_almost_eq(ClimbRules.grip(1.3, 0.24) - ClimbRules.grip(1.0, 0.24), 0.3, 0.001)
