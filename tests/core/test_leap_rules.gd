extends GutTest
## Tests for the werewolf: its leap in game/core/leap_rules.gd, and its values (N336-A to N342-A).

const WEREWOLF := ZombieKinds.Kind.WEREWOLF
const COMMON := ZombieKinds.Kind.COMMON
const AIR := LeapRules.State.AIR
const FEET := Vector3(1, 0, 2)


func test_one_comes_every_3_waves_from_the_10th() -> void:
	for wave in range(1, 10):
		assert_eq(ZombieKinds.werewolf_count(wave), 0, "wave %d" % wave)
	for wave in [10, 13, 16, 31]:
		assert_eq(ZombieKinds.werewolf_count(wave), 1, "wave %d" % wave)
	for wave in [11, 12, 14, 15]:
		assert_eq(ZombieKinds.werewolf_count(wave), 0, "wave %d" % wave)


func test_it_takes_the_place_of_a_common_one() -> void:
	for players in [1, 4]:
		var kinds := ZombieKinds.lineup(10, players)
		var total := WaveRules.total(10, players)
		assert_eq(kinds.size(), total)
		assert_eq(kinds.count(WEREWOLF), 1)
		assert_eq(kinds.count(ZombieKinds.Kind.TANK), ZombieKinds.tank_count(10, players))
		assert_eq(kinds.count(ZombieKinds.Kind.FAST), ZombieKinds.fast_count(10, total))
		assert_eq(kinds.count(ZombieKinds.Kind.BLOATED), ZombieKinds.bloated_count(10, total))
	assert_eq(ZombieKinds.lineup(11, 1).count(WEREWOLF), 0)


func test_it_has_960_of_health_in_wave_10() -> void:
	assert_eq(ZombieKinds.health(WEREWOLF, 10), 960)


func test_it_catches_who_walks_but_not_who_runs() -> void:
	assert_eq(ZombieKinds.speed(WEREWOLF, 10), 7.5)
	assert_gt(ZombieKinds.speed(WEREWOLF), Movement.WALK_SPEED)
	assert_lt(ZombieKinds.speed(WEREWOLF), Movement.RUN_SPEED)


func test_its_hits() -> void:
	assert_eq(ZombieKinds.damage(WEREWOLF), 30)
	assert_eq(LeapRules.DAMAGE, 40)
	assert_eq(ZombieKinds.tear_time(WEREWOLF), 0.75)


func test_it_pays_200_with_a_headshot_or_not() -> void:
	assert_eq(MoneyRules.reward(true, false, WEREWOLF), 200)
	assert_eq(MoneyRules.reward(true, true, WEREWOLF), 200)
	assert_eq(MoneyRules.reward(false, true, WEREWOLF), MoneyRules.HIT)
	assert_eq(MoneyRules.reward(true, true, COMMON), MoneyRules.HEAD_KILL)


func test_it_does_not_climb_into_the_bus() -> void:
	assert_false(BoardingRules.can_board(WEREWOLF))


func test_it_leaps_from_4_to_9_m() -> void:
	assert_false(LeapRules.in_range(FEET, FEET + Vector3(3.9, 0, 0)))
	assert_true(LeapRules.in_range(FEET, FEET + Vector3(4.1, 0, 0)))
	assert_true(LeapRules.in_range(FEET, FEET + Vector3(0, 0, -8.9)))
	assert_false(LeapRules.in_range(FEET, FEET + Vector3(0, 0, -9.1)))


func test_it_does_not_leap_to_another_floor() -> void:
	assert_true(LeapRules.in_range(FEET, FEET + Vector3(6, 1, 0)))
	assert_false(LeapRules.in_range(FEET, FEET + Vector3(6, 3, 0)))


func test_who_ran_away_in_the_crouch_is_out_of_its_leap() -> void:
	assert_eq(LeapRules.limited(FEET, FEET + Vector3(8, 0, 0)), FEET + Vector3(8, 0, 0))
	var goal := LeapRules.limited(FEET, FEET + Vector3(14, 0.5, 0))
	assert_almost_eq(goal, FEET + Vector3(9, 0.5, 0), Vector3.ONE * 0.001)


func test_it_lands_a_little_before_its_target() -> void:
	var goal := LeapRules.before(FEET, FEET + Vector3(6, 0, 0), 0.8)
	assert_almost_eq(goal, FEET + Vector3(5.2, 0, 0), Vector3.ONE * 0.001)
	assert_true(HealthRules.can_reach(goal, FEET + Vector3(6, 0, 0)))


func test_the_way_in_the_air() -> void:
	var to := FEET + Vector3(6, 0, 0)
	var time: float = LeapRules.TIMES[AIR]
	assert_almost_eq(LeapRules.place(FEET, to, 0.0), FEET, Vector3.ONE * 0.001)
	assert_almost_eq(LeapRules.place(FEET, to, time), to, Vector3.ONE * 0.001)
	var middle := LeapRules.place(FEET, to, time / 2.0)
	assert_almost_eq(middle, FEET + Vector3(3, LeapRules.PEAK, 0), Vector3.ONE * 0.001)
	assert_gt(LeapRules.PEAK, BarrierRules.HEIGHT)  # N341-A


func test_walking_aside_is_enough_to_dodge() -> void:
	var walked: float = Movement.WALK_SPEED * LeapRules.TIMES[AIR]
	var goal := LeapRules.before(FEET, FEET + Vector3(6, 0, 0), 0.8)
	assert_false(HealthRules.can_reach(goal, FEET + Vector3(6, 0, walked)))
