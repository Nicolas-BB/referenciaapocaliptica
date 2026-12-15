extends GutTest
## Tests for the rules of the knife in game/core/knife_rules.gd (K15-A, G19-B, G20-A, N49-A,
## N50-A, N51-A, G22-A, G23-A, X25-Ok).

const FEET := Vector3(5, 0, 5)
const NORTH := Vector3(0, 0, -1)


func test_one_strike_does_150_and_kills_up_to_wave_3() -> void:
	assert_eq(KnifeRules.DAMAGE, 150)
	assert_true(KnifeRules.DAMAGE >= WeaponRules.ZOMBIE_HEALTH)


func test_one_strike_every_0_6_s() -> void:
	assert_eq(KnifeRules.STRIKE_TIME, 0.6)


func test_the_knife_is_the_third_place_of_the_hand() -> void:
	assert_eq(KnifeRules.HAND, WeaponRules.MAX_WEAPONS)


func test_a_zombie_ahead_is_reached_up_to_1_5_m() -> void:
	assert_true(KnifeRules.in_reach(FEET, NORTH, FEET + Vector3(0, 0, -1.5)))
	assert_false(KnifeRules.in_reach(FEET, NORTH, FEET + Vector3(0, 0, -1.6)))


func test_the_cone_is_22_5_degrees_to_each_side() -> void:
	var inside := NORTH.rotated(Vector3.UP, deg_to_rad(22.0))
	var outside := NORTH.rotated(Vector3.UP, deg_to_rad(23.0))
	assert_true(KnifeRules.in_reach(FEET, NORTH, FEET + inside))
	assert_false(KnifeRules.in_reach(FEET, NORTH, FEET + outside))
	var other_side := NORTH.rotated(Vector3.UP, deg_to_rad(-22.0))
	assert_true(KnifeRules.in_reach(FEET, NORTH, FEET + other_side))


func test_a_zombie_behind_is_not_reached() -> void:
	assert_false(KnifeRules.in_reach(FEET, NORTH, FEET + Vector3(0, 0, 1)))


func test_looking_up_or_down_changes_nothing() -> void:
	var zombie := FEET + Vector3(0, 0, -1)
	assert_true(KnifeRules.in_reach(FEET, Vector3(0, -0.9, -0.1), zombie))
	assert_true(KnifeRules.in_reach(FEET, Vector3(0, 0.9, -0.1), zombie))


func test_the_height_of_the_zombie_changes_nothing() -> void:
	assert_true(KnifeRules.in_reach(FEET, NORTH, FEET + Vector3(0, 0.5, -1)))


func test_the_closest_zombie_within_reach_is_picked() -> void:
	var zombies: Array[Vector3] = [
		FEET + Vector3(0, 0, -1.4),
		FEET + Vector3(0, 0, -0.9),
		FEET + Vector3(0, 0, 0.5),  # closer, but behind
	]
	assert_eq(KnifeRules.pick(FEET, NORTH, zombies), 1)


func test_with_no_zombie_within_reach_none_is_picked() -> void:
	var zombies: Array[Vector3] = [FEET + Vector3(0, 0, -3), FEET + Vector3(2, 0, 0)]
	assert_eq(KnifeRules.pick(FEET, NORTH, zombies), -1)
	var none: Array[Vector3] = []
	assert_eq(KnifeRules.pick(FEET, NORTH, none), -1)


func test_the_wheel_goes_slot_1_slot_2_knife_and_back() -> void:
	assert_eq(KnifeRules.next_hand(0, 2), 1)
	assert_eq(KnifeRules.next_hand(1, 2), KnifeRules.HAND)
	assert_eq(KnifeRules.next_hand(KnifeRules.HAND, 2), 0)


func test_with_only_the_pistol_the_wheel_goes_to_the_knife_and_back() -> void:
	assert_eq(KnifeRules.next_hand(0, 1), KnifeRules.HAND)
	assert_eq(KnifeRules.next_hand(KnifeRules.HAND, 1), 0)


func test_down_the_wheel_leaves_the_knife_out() -> void:
	assert_eq(KnifeRules.next_hand(0, 2, false), 1)
	assert_eq(KnifeRules.next_hand(1, 2, false), 0)
	assert_eq(KnifeRules.next_hand(0, 1, false), 0)


func test_the_hand_can_hold_the_knife_or_a_gun_she_has() -> void:
	var guns: Array[int] = [WeaponRules.Weapon.PISTOL, WeaponRules.Weapon.DAILY]
	assert_true(KnifeRules.can_hold(KnifeRules.HELD, guns))
	assert_true(KnifeRules.can_hold(WeaponRules.Weapon.DAILY, guns))
	assert_false(KnifeRules.can_hold(WeaponRules.Weapon.SPRINT, guns))
	assert_false(KnifeRules.can_hold(-1, guns))
	assert_false(KnifeRules.can_hold(KnifeRules.HELD + 1, guns))


func test_the_knife_comes_after_every_gun_in_what_a_hand_holds() -> void:
	assert_eq(KnifeRules.HELD, WeaponRules.Weapon.size())


func test_the_knife_goes_out_and_back_in_one_strike() -> void:
	assert_almost_eq(KnifeRules.stab(KnifeRules.STRIKE_TIME), 0.0, 0.001)
	assert_almost_eq(KnifeRules.stab(KnifeRules.STRIKE_TIME / 2.0), 1.0, 0.001)
	assert_almost_eq(KnifeRules.stab(0.0), 0.0, 0.001)
