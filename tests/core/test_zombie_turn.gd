extends GutTest
## Tests for the turn of the zombies in game/core/zombie_rules.gd (N110-A).

const FRAME := 1.0 / 60.0


func test_a_zombie_faces_where_it_goes() -> void:
	assert_almost_eq(ZombieRules.facing(Vector3.FORWARD), 0.0, 0.0001)
	assert_almost_eq(ZombieRules.facing(Vector3.LEFT), PI / 2.0, 0.0001)
	assert_almost_eq(ZombieRules.facing(Vector3.RIGHT), -PI / 2.0, 0.0001)


func test_half_a_turn_takes_half_a_second() -> void:
	var turn := 0.0
	for frame in 29:
		turn = ZombieRules.turned(turn, PI, FRAME)
	assert_lt(absf(turn), PI - 0.05, "not there yet")
	turn = ZombieRules.turned(turn, PI, FRAME)
	assert_almost_eq(absf(turn), PI, 0.001)


func test_the_turn_stops_at_the_goal() -> void:
	assert_almost_eq(ZombieRules.turned(0.0, 0.05, FRAME), 0.05, 0.0001)


func test_the_turn_goes_by_the_shorter_side() -> void:
	# From 170 to -170 degrees: 20 degrees through the back, not 340 through the front.
	var turn := ZombieRules.turned(deg_to_rad(170.0), deg_to_rad(-170.0), FRAME)
	assert_almost_eq(rad_to_deg(turn), 176.0, 0.01)
