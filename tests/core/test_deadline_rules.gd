extends GutTest
## Tests for the barcode scanner: its rules in game/core/deadline_rules.gd (N165-A to N168-A,
## X218-A, G41-A) and its values in game/core/weapon_rules.gd (N169-A, N180-A).

const DEADLINE := WeaponRules.Weapon.DEADLINE
const COMMON := ZombieKinds.Kind.COMMON
const FAST := ZombieKinds.Kind.FAST
const TANK := ZombieKinds.Kind.TANK
const BLOATED := ZombieKinds.Kind.BLOATED
const EYE := Vector3(0, 1.6, 0)
const AHEAD := Vector3.FORWARD


func test_only_the_deadline_sticks() -> void:
	for weapon: int in WeaponRules.STATS:
		assert_eq(DeadlineRules.sticks(weapon), weapon == DEADLINE)


func test_it_holds_10_s_and_40_more_and_reloads_in_3_s() -> void:
	assert_eq(WeaponRules.magazine(DEADLINE), 10)
	assert_eq(WeaponRules.max_reserve(DEADLINE), 40)
	assert_eq(WeaponRules.reload_time(DEADLINE), 3.0)


func test_each_kind_has_its_time_to_fill() -> void:
	assert_almost_eq(DeadlineRules.filled(COMMON, 1.5), 1.0, 0.001)
	assert_almost_eq(DeadlineRules.filled(FAST, 0.75), 1.0, 0.001)
	assert_almost_eq(DeadlineRules.filled(TANK, 6.0), 1.0, 0.001)
	assert_almost_eq(DeadlineRules.filled(BLOATED, 1.5), 1.0, 0.001)
	assert_almost_eq(DeadlineRules.filled(ZombieKinds.Kind.WEREWOLF, 9.0), 1.0, 0.001)
	assert_eq(DeadlineRules.FILL_TIMES.size(), ZombieKinds.STATS.size())


func test_the_bar_waits_2_s_and_then_empties() -> void:
	assert_eq(DeadlineRules.emptied(0.5, 0.0, 0.1), 0.5)
	assert_eq(DeadlineRules.emptied(0.5, 1.9, 0.1), 0.5)
	assert_lt(DeadlineRules.emptied(0.5, 2.0, 0.1), 0.5)
	assert_eq(DeadlineRules.emptied(0.01, 5.0, 1.0), 0.0)


func test_the_laser_goes_up_to_20_m() -> void:
	assert_true(DeadlineRules.reaches(EYE, AHEAD, Vector3(0, 1.6, -19.9), 3.0))
	assert_false(DeadlineRules.reaches(EYE, AHEAD, Vector3(0, 1.6, -20.1), 3.0))


func test_once_stuck_it_follows_farther_from_the_crosshair() -> void:
	var beside := Vector3(1.6, 1.6, -10)  # 9 degrees, 7 of them out of the body
	assert_false(DeadlineRules.reaches(EYE, AHEAD, beside, DeadlineRules.STICK_DEG))
	assert_true(DeadlineRules.reaches(EYE, AHEAD, beside, DeadlineRules.HOLD_DEG))


func test_a_zombie_behind_is_never_reached() -> void:
	assert_false(DeadlineRules.reaches(EYE, AHEAD, Vector3(0, 1.6, 3), DeadlineRules.HOLD_DEG))


func test_the_laser_picks_the_closest_to_the_crosshair() -> void:
	var points: Array[Vector3] = [Vector3(0.8, 1.6, -5), Vector3(0.5, 1.6, -10)]
	assert_eq(DeadlineRules.pick(EYE, AHEAD, points), 1)
	assert_eq(DeadlineRules.pick(EYE, AHEAD, [] as Array[Vector3]), -1)


func test_with_two_in_a_line_the_laser_picks_the_one_in_front() -> void:
	var points: Array[Vector3] = [Vector3(0, 1.6, -8), Vector3(0.1, 1.6, -5)]
	assert_eq(DeadlineRules.pick(EYE, AHEAD, points), 1)


func test_the_blast_goes_from_200_to_50_at_3_m() -> void:
	assert_eq(DeadlineRules.blast_damage(0.0), 200)
	assert_eq(DeadlineRules.blast_damage(1.5), 125)
	assert_eq(DeadlineRules.blast_damage(3.0), 50)
	assert_eq(DeadlineRules.blast_damage(3.01), 0)


func test_the_beeps_get_faster_as_the_bar_fills() -> void:
	assert_eq(DeadlineRules.beep_wait(0.0), DeadlineRules.SLOW_BEEP)
	assert_lt(DeadlineRules.beep_wait(0.5), DeadlineRules.beep_wait(0.4))
	assert_eq(DeadlineRules.beep_wait(1.0), DeadlineRules.FAST_BEEP)
	assert_eq(DeadlineRules.beep_wait(1.5), DeadlineRules.FAST_BEEP)


func test_who_filled_the_most_gets_the_money() -> void:
	assert_eq(DeadlineRules.biggest({"ana": 0.3, "bia": 0.7}), "bia")
	assert_eq(DeadlineRules.biggest({"ana": 0.5, "bia": 0.5}), "ana")
	assert_null(DeadlineRules.biggest({}))
