extends GutTest
## Tests for the paper balls of the Daily, in game/core/paper_ball_rules.gd (N81-A).


func test_a_ball_leaves_what_it_hit() -> void:
	for step in 50:
		var direction := Vector3(step * 0.2 - 5.0, 0.3, -1.0).normalized()
		var velocity := PaperBallRules.first_bounce(direction, Vector3.BACK)
		assert_gte(velocity.dot(Vector3.BACK), PaperBallRules.LEAVE_SPEED - 0.001)


func test_the_same_shot_bounces_the_same() -> void:
	var direction := Vector3(0.1, 0.2, -0.9).normalized()
	var first := PaperBallRules.first_bounce(direction, Vector3.BACK)
	assert_eq(first, PaperBallRules.first_bounce(direction, Vector3.BACK))


func test_a_ball_stops_after_some_bounces_on_the_floor() -> void:
	var velocity := Vector3(1.0, -5.0, 0.0)
	var bounces := 0
	while velocity != Vector3.ZERO and bounces < 10:
		velocity = PaperBallRules.next_bounce(velocity, Vector3.UP)
		velocity.y = -velocity.y  # it comes down as fast as it went up
		bounces += 1
	assert_between(bounces, 2, 4)


func test_a_slow_ball_does_not_stop_on_a_wall() -> void:
	var velocity := PaperBallRules.next_bounce(Vector3(0.0, 0.0, -0.1), Vector3.BACK)
	assert_gt(velocity.z, 0.0)
