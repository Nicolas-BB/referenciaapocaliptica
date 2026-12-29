extends GutTest
## Tests for the guns with real bullets: their values in game/core/weapon_rules.gd (G47-A), and what
## their shots show, in game/core/bullet_rules.gd (G46-A).

const REVOLVER := WeaponRules.Weapon.REVOLVER
const SMG := WeaponRules.Weapon.SMG
const RIFLE := WeaponRules.Weapon.RIFLE
const DOUBLE := WeaponRules.Weapon.DOUBLE_BARREL
const ALL: Array[int] = [REVOLVER, SMG, RIFLE, DOUBLE]


func test_the_damage_of_each_bullet() -> void:
	assert_eq(
		ALL.map(func(gun: int) -> int: return WeaponRules.damage(false, gun)), [90, 18, 40, 30]
	)


func test_the_magazine_and_the_reserve() -> void:
	assert_eq(ALL.map(func(gun: int) -> int: return WeaponRules.magazine(gun)), [6, 32, 30, 2])
	var reserves := ALL.map(func(gun: int) -> int: return WeaponRules.max_reserve(gun))
	assert_eq(reserves, [36, 160, 120, 24])


func test_the_shots_in_a_second() -> void:
	assert_almost_eq(1.0 / WeaponRules.interval(REVOLVER), 2.0, 0.001)
	assert_almost_eq(1.0 / WeaponRules.interval(SMG), 15.0, 0.001)
	assert_almost_eq(1.0 / WeaponRules.interval(RIFLE), 8.0, 0.001)
	assert_almost_eq(1.0 / WeaponRules.interval(DOUBLE), 2.0, 0.001)


func test_only_the_smg_and_the_rifle_fire_while_the_button_is_held() -> void:
	assert_true(WeaponRules.is_automatic(SMG))
	assert_true(WeaponRules.is_automatic(RIFLE))
	assert_false(WeaponRules.is_automatic(REVOLVER))
	assert_false(WeaponRules.is_automatic(DOUBLE))


func test_no_wall_sells_them() -> void:
	for gun in ALL:
		assert_eq(WeaponRules.price(gun, []), 0)


func test_only_they_fire_bullets_and_none_of_them_throws_papers() -> void:
	for weapon: int in WeaponRules.STATS:
		assert_eq(BulletRules.fires(weapon), weapon in ALL, WeaponRules.weapon_name(weapon))
	for gun in ALL:
		assert_false(PaperRules.throws(gun))


func test_each_gun_has_a_sound_but_the_ones_with_a_voice_or_a_laser() -> void:
	for weapon: int in WeaponRules.STATS:
		var own := DeployRules.screams(weapon) or DeadlineRules.sticks(weapon)
		assert_eq(GunFeel.SHOTS.has(weapon), not own, WeaponRules.weapon_name(weapon))


func test_a_reload_sound_ends_before_the_reload() -> void:
	for gun in ALL:
		assert_lt(GunFeel.reload_sound(gun).get_length(), WeaponRules.reload_time(gun))
		assert_eq(GunFeel.reload_sound(WeaponRules.upgrade(gun)), GunFeel.reload_sound(gun))


func test_the_line_of_a_bullet_leaves_the_gun_and_stops_at_what_it_hit() -> void:
	assert_eq(BulletRules.line(0.0, 20.0), Vector2.ZERO)
	var middle := BulletRules.line(10.0 / BulletRules.SPEED, 20.0)
	assert_almost_eq(middle.y, 10.0, 0.001)
	assert_almost_eq(middle.x, 10.0 - BulletRules.LENGTH, 0.001)
	assert_eq(BulletRules.line(BulletRules.flight_time(20.0) + 0.01, 20.0), Vector2(20.0, 20.0))
