extends GutTest
## Tests for the pistol rules in game/core/weapon_rules.gd (G3-B to G8-A, N28-A).
## The guns of the wall are in test_wall_gun_rules.gd.


func test_body_shot_damage() -> void:
	assert_eq(WeaponRules.damage(false), 25)


func test_headshot_does_double_damage() -> void:
	assert_eq(WeaponRules.damage(true), 50)


func test_four_body_shots_kill_a_zombie() -> void:
	assert_lt(WeaponRules.damage(false) * 3, WeaponRules.ZOMBIE_HEALTH)
	assert_gte(WeaponRules.damage(false) * 4, WeaponRules.ZOMBIE_HEALTH)


func test_two_headshots_kill_a_zombie() -> void:
	assert_lt(WeaponRules.damage(true), WeaponRules.ZOMBIE_HEALTH)
	assert_gte(WeaponRules.damage(true) * 2, WeaponRules.ZOMBIE_HEALTH)


func test_head_is_from_1_5_m_up() -> void:
	assert_true(WeaponRules.is_headshot(1.5))
	assert_true(WeaponRules.is_headshot(1.75))
	assert_false(WeaponRules.is_headshot(1.49))
	assert_false(WeaponRules.is_headshot(0.9))


func test_shoots_when_loaded_and_ready() -> void:
	assert_true(WeaponRules.can_shoot(12, false, 0.15))


func test_does_not_shoot_too_soon() -> void:
	assert_false(WeaponRules.can_shoot(12, false, 0.1))


func test_does_not_shoot_empty() -> void:
	assert_false(WeaponRules.can_shoot(0, false, 1.0))


func test_does_not_shoot_while_reloading() -> void:
	assert_false(WeaponRules.can_shoot(5, true, 1.0))


func test_reloads_a_partial_magazine() -> void:
	assert_true(WeaponRules.can_reload(5, false))
	assert_true(WeaponRules.can_reload(0, false))


func test_does_not_reload_a_full_magazine() -> void:
	assert_false(WeaponRules.can_reload(12, false))


func test_does_not_reload_twice() -> void:
	assert_false(WeaponRules.can_reload(5, true))


func test_click_on_empty_magazine_reloads() -> void:
	assert_true(WeaponRules.reloads_on_click(0, false))
	assert_false(WeaponRules.reloads_on_click(3, false))
	assert_false(WeaponRules.reloads_on_click(0, true))


func test_the_pistol_reserve_never_ends() -> void:
	var pistol := WeaponRules.Weapon.PISTOL
	assert_eq(WeaponRules.max_reserve(pistol), WeaponRules.INFINITE)
	assert_eq(WeaponRules.after_reload(0, WeaponRules.INFINITE, pistol), Vector2i(12, -1))
	assert_eq(WeaponRules.reserve_text(WeaponRules.INFINITE), "∞")


func test_spread_is_zero_while_aiming() -> void:
	assert_eq(WeaponRules.spread_degrees(true), 0.0)
	assert_eq(WeaponRules.spread_degrees(false), 1.5)


func test_no_spread_goes_straight() -> void:
	var forward := Vector3(0, 0, -1)
	var shot := WeaponRules.spread_direction(forward, 0.0, 0.9, 0.3)
	assert_almost_eq(shot.angle_to(forward), 0.0, 0.0001)


func test_center_roll_goes_straight() -> void:
	var forward := Vector3(1, 0.2, -1)
	var shot := WeaponRules.spread_direction(forward, 1.5, 0.0, 0.7)
	assert_almost_eq(shot.angle_to(forward), 0.0, 0.0001)


func test_edge_roll_reaches_the_edge_of_the_cone() -> void:
	var forward := Vector3(0, 0, -1)
	for side in [0.0, 0.25, 0.5, 0.9]:
		var shot := WeaponRules.spread_direction(forward, 1.5, 1.0, side)
		assert_almost_eq(rad_to_deg(shot.angle_to(forward)), 1.5, 0.001)


func test_spread_stays_inside_the_cone() -> void:
	var forward := Vector3(0.3, -0.4, -1)
	for roll in [0.1, 0.5, 0.8]:
		var shot := WeaponRules.spread_direction(forward, 1.5, roll, roll)
		assert_lte(rad_to_deg(shot.angle_to(forward)), 1.5 + 0.001)
		assert_almost_eq(shot.length(), 1.0, 0.0001)
	var shot_up := WeaponRules.spread_direction(Vector3.UP, 1.5, 1.0, 0.0)
	assert_almost_eq(rad_to_deg(shot_up.angle_to(Vector3.UP)), 1.5, 0.001)  # straight up
