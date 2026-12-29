extends GutTest
## Tests for the grenades of the Launcher, in game/core/grenade_rules.gd (G50-A).

const LAUNCHER := WeaponRules.Weapon.LAUNCHER


func test_only_the_launcher_throws_grenades() -> void:
	for weapon: int in WeaponRules.STATS:
		assert_eq(GrenadeRules.throws(weapon), weapon == LAUNCHER)
	assert_true(GrenadeRules.throws(WeaponRules.upgrade(LAUNCHER)))


func test_the_damage_falls_from_250_in_the_middle_to_60_at_the_edge() -> void:
	assert_eq(GrenadeRules.damage(0.0, LAUNCHER), 250)
	assert_eq(GrenadeRules.damage(GrenadeRules.RADIUS / 2.0, LAUNCHER), 155)
	assert_eq(GrenadeRules.damage(3.5, LAUNCHER), 60)
	assert_eq(GrenadeRules.damage(3.51, LAUNCHER), 0)


func test_the_upgraded_one_does_twice_as_much() -> void:
	var better := WeaponRules.upgrade(LAUNCHER)
	assert_eq(GrenadeRules.damage(0.0, better), 500)
	assert_eq(GrenadeRules.damage(3.5, better), 120)


func test_a_grenade_leaves_the_eye_and_falls_on_the_way() -> void:
	var eye := Vector3(2, 1.6, 3)
	assert_eq(GrenadeRules.place(eye, Vector3.FORWARD, 0.0), eye)
	var later := GrenadeRules.place(eye, Vector3.FORWARD, 0.4)
	assert_almost_eq(later.z, 3.0 - GrenadeRules.SPEED * 0.4, 0.001)
	assert_lt(later.y, eye.y)


func test_a_blast_on_the_body_is_at_no_distance() -> void:
	var feet := Vector3(5, 0, 0)
	assert_eq(GrenadeRules.distance(Vector3(4.7, 1.2, 0), feet), 0.0)
	assert_almost_eq(GrenadeRules.distance(Vector3(3, 0.1, 0), feet), 1.65, 0.001)
	assert_almost_eq(GrenadeRules.distance(Vector3(5, 2.8, 0), feet), 0.65, 0.001)
