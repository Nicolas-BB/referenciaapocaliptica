extends GutTest
## Tests for the megaphone: its rules in game/core/deploy_rules.gd (N162-A, N173-A, N174-A,
## N175-A, H43-A) and its values in game/core/weapon_rules.gd (N164-A, N172-A).

const DEPLOY := WeaponRules.Weapon.DEPLOY
const EYE := Vector3(0, 1.6, 0)
const AHEAD := Vector3.FORWARD


## True when the cone from the eye, looking ahead, gets a body standing on [param feet].
func gets(feet: Vector3) -> bool:
	return DeployRules.reaches(EYE, AHEAD, DeployRules.aimed_point(EYE, AHEAD, feet))


func test_only_the_deploy_screams() -> void:
	for weapon: int in WeaponRules.STATS:
		assert_eq(DeployRules.screams(weapon), weapon == DEPLOY)


func test_a_whole_scream_does_400_in_2_s() -> void:
	assert_eq(DeployRules.SCREAM_TIME, 2.0)
	assert_eq(DeployRules.ticks(), 8)
	assert_eq(WeaponRules.damage(false, DEPLOY) * DeployRules.ticks(), 400)


func test_the_hits_of_a_scream_come_4_per_second_and_the_first_one_at_once() -> void:
	assert_eq(DeployRules.ticks_by(0.0), 1)
	assert_eq(DeployRules.ticks_by(0.24), 1)
	assert_eq(DeployRules.ticks_by(0.25), 2)
	assert_eq(DeployRules.ticks_by(1.0), 5)
	assert_eq(DeployRules.ticks_by(2.0), 8)
	assert_eq(DeployRules.ticks_by(9.0), 8)


func test_it_holds_4_screams_and_20_more_and_reloads_in_3_s() -> void:
	assert_eq(WeaponRules.magazine(DEPLOY), 4)
	assert_eq(WeaponRules.max_reserve(DEPLOY), 20)
	assert_eq(WeaponRules.reload_time(DEPLOY), 3.0)


func test_the_charge_takes_1_s() -> void:
	assert_eq(DeployRules.progress(0.0), 0.0)
	assert_almost_eq(DeployRules.progress(0.5), 0.5, 0.001)
	assert_eq(DeployRules.progress(1.0), 1.0)
	assert_eq(DeployRules.progress(2.0), 1.0)


func test_letting_go_or_not_being_able_to_act_cancels_the_charge() -> void:
	assert_true(DeployRules.keeps_charging(true, true))
	assert_false(DeployRules.keeps_charging(false, true))
	assert_false(DeployRules.keeps_charging(true, false))


func test_the_cone_goes_up_to_8_m_ahead() -> void:
	assert_true(gets(Vector3(0, 0, -7.9)))
	assert_false(gets(Vector3(0, 0, -8.2)))


func test_the_cone_opens_20_degrees_to_each_side_plus_the_body() -> void:
	var edge := 5.0 * tan(deg_to_rad(20.0))
	for side: float in [-1.0, 1.0]:
		assert_true(gets(Vector3(side * edge, 0, -5)))
		assert_true(gets(Vector3(side * (edge + 0.3), 0, -5)))  # part of the body is inside
		assert_false(gets(Vector3(side * (edge + 0.6), 0, -5)))


func test_a_zombie_right_ahead_is_got_from_very_close() -> void:
	assert_true(gets(Vector3(0, 0, -0.7)))


func test_a_zombie_behind_or_beside_is_not_got() -> void:
	assert_false(gets(Vector3(0, 0, 1)))
	assert_false(gets(Vector3(1.5, 0, 0)))


func test_looking_at_the_sky_gets_nobody() -> void:
	var up := Vector3(0, 1, -0.2).normalized()
	var point := DeployRules.aimed_point(EYE, up, Vector3(0, 0, -3))
	assert_false(DeployRules.reaches(EYE, up, point))


func test_the_waves_are_as_wide_as_the_cone() -> void:
	assert_eq(DeployRules.cone_radius(0.0), 0.0)
	assert_almost_eq(DeployRules.cone_radius(8.0), 2.91, 0.01)
