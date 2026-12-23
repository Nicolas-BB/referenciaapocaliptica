extends GutTest
## Tests for the 404, in game/core/stalker_rules.gd and game/core/zombie_kinds.gd (N220-A, N221-A,
## N240-A).

const NOT_FOUND := ZombieKinds.Kind.NOT_FOUND


func test_it_is_faster_than_who_runs_and_falls_easily() -> void:
	assert_gt(ZombieKinds.speed(NOT_FOUND, 1), Movement.RUN_SPEED)
	assert_eq(ZombieKinds.damage(NOT_FOUND), 40)
	assert_eq(ZombieKinds.health(NOT_FOUND, 4), 50)


func test_three_hits_put_a_player_down() -> void:
	var hits := ceili(HealthRules.PLAYER_HEALTH / float(ZombieKinds.damage(NOT_FOUND)))
	assert_eq(hits, 3)


func test_only_it_is_extra_and_it_never_comes_in_a_wave() -> void:
	for kind: ZombieKinds.Kind in ZombieKinds.Kind.values():
		assert_eq(ZombieKinds.is_extra(kind), kind == NOT_FOUND)
	for wave in [1, 8, 20]:
		assert_false(NOT_FOUND in ZombieKinds.lineup(wave, 4))
	assert_false(BoardingRules.can_board(NOT_FOUND))


func test_it_appears_out_of_sight() -> void:
	assert_gt(StalkerRules.NEAR, FogRules.reach(FogRules.SIGHT, false).y)
	for roll: float in [0.0, 0.3, 0.7, 1.0]:
		var place := StalkerRules.candidate(Vector3(5, 0, 5), roll, roll)
		assert_true(StalkerRules.is_hidden(place, [Vector3(5, 0, 5)]))
	assert_false(StalkerRules.is_hidden(Vector3.ZERO, [Vector3(50, 0, 0), Vector3(5, 0, 0)]))


func test_it_goes_around_out_of_sight_and_comes_back_from_another_side() -> void:
	assert_gt(StalkerRules.OUT_OF_SIGHT, FogRules.reach(FogRules.SIGHT, false).y)
	for roll: float in [0.0, 0.2, 0.49, 0.5, 0.8, 0.99]:
		assert_between(absf(StalkerRules.turn(roll)), TAU / 4.0 - 0.01, TAU / 2.0)
	assert_lt(StalkerRules.turn(0.2), 0.0)
	assert_gt(StalkerRules.turn(0.8), 0.0)


func test_the_way_is_along_the_floor() -> void:
	assert_eq(StalkerRules.way(Vector3.ZERO, Vector3(0, 3, 4)), Vector3(0, 0, 1))
	assert_eq(StalkerRules.way(Vector3.ONE, Vector3.ONE), Vector3.FORWARD)
