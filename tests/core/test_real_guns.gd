extends GutTest
## Tests for the guns with plain bullets, arrows and grenades: their values in
## game/core/weapon_rules.gd (G47-A, G50-A, G52-Ok), and what the shots of the ones with
## bullets show, in game/core/bullet_rules.gd (G46-A).

const REVOLVER := WeaponRules.Weapon.REVOLVER
const SMG := WeaponRules.Weapon.SMG
const RIFLE := WeaponRules.Weapon.RIFLE
const DOUBLE := WeaponRules.Weapon.DOUBLE_BARREL
const SNIPER := WeaponRules.Weapon.SNIPER
const HEAVY := WeaponRules.Weapon.HEAVY
const CROSSBOW := WeaponRules.Weapon.CROSSBOW
const LAUNCHER := WeaponRules.Weapon.LAUNCHER
const ALL: Array[int] = [REVOLVER, SMG, RIFLE, DOUBLE, SNIPER, HEAVY, CROSSBOW, LAUNCHER]
const BULLETS: Array[int] = [REVOLVER, SMG, RIFLE, DOUBLE, SNIPER, HEAVY]


func test_the_damage_of_each_shot() -> void:
	var damages := ALL.map(func(gun: int) -> int: return WeaponRules.damage(false, gun))
	assert_eq(damages, [90, 18, 40, 30, 250, 35, 200, 250])


func test_the_magazine_and_the_reserve() -> void:
	var magazines := ALL.map(func(gun: int) -> int: return WeaponRules.magazine(gun))
	assert_eq(magazines, [6, 32, 30, 2, 5, 100, 1, 4])
	var reserves := ALL.map(func(gun: int) -> int: return WeaponRules.max_reserve(gun))
	assert_eq(reserves, [36, 160, 120, 24, 25, 200, 20, 12])


func test_the_ammo_of_the_special_ones_upgraded() -> void:
	var ammo := {}
	for gun: int in [SNIPER, HEAVY, CROSSBOW, LAUNCHER]:
		var better := WeaponRules.upgrade(gun)
		ammo[gun] = [WeaponRules.magazine(better), WeaponRules.max_reserve(better)]
	assert_eq(ammo[SNIPER], [8, 38])
	assert_eq(ammo[HEAVY], [150, 300])
	assert_eq(ammo[CROSSBOW], [2, 30])
	assert_eq(ammo[LAUNCHER], [6, 18])


func test_the_shots_in_a_second() -> void:
	assert_almost_eq(1.0 / WeaponRules.interval(REVOLVER), 2.0, 0.001)
	assert_almost_eq(1.0 / WeaponRules.interval(SMG), 15.0, 0.001)
	assert_almost_eq(1.0 / WeaponRules.interval(RIFLE), 8.0, 0.001)
	assert_almost_eq(1.0 / WeaponRules.interval(DOUBLE), 2.0, 0.001)
	assert_almost_eq(1.0 / WeaponRules.interval(SNIPER), 0.8, 0.001)
	assert_almost_eq(1.0 / WeaponRules.interval(HEAVY), 10.0, 0.001)
	assert_almost_eq(1.0 / WeaponRules.interval(LAUNCHER), 1.0, 0.001)


func test_the_reloads_of_the_heavy_and_of_the_crossbow() -> void:
	assert_eq(WeaponRules.reload_time(HEAVY), 5.0)
	assert_eq(WeaponRules.reload_time(CROSSBOW), 1.5)


func test_which_ones_fire_while_the_button_is_held() -> void:
	for gun in ALL:
		var held := gun in [SMG, RIFLE, HEAVY]
		assert_eq(WeaponRules.is_automatic(gun), held, WeaponRules.weapon_name(gun))


func test_the_prices_of_the_ones_on_a_wall() -> void:  # G52-Ok
	var prices := {REVOLVER: 1000, SMG: 1000, DOUBLE: 1500, CROSSBOW: 1750, RIFLE: 2000}
	for gun: int in prices:
		assert_eq(WeaponRules.price(gun, []), prices[gun])
		assert_eq(WeaponRules.price(gun, [gun]), prices[gun] * 2 / 5, "the ammo")


func test_no_wall_sells_the_ones_only_of_the_box() -> void:  # G52-Ok
	var deploy := WeaponRules.Weapon.DEPLOY
	var deadline := WeaponRules.Weapon.DEADLINE
	for gun: int in [SNIPER, HEAVY, LAUNCHER, deploy, deadline]:
		assert_eq(WeaponRules.price(gun, []), 0)


func test_only_the_crossbow_goes_through_3_zombies_and_reloads_alone() -> void:
	for weapon: int in WeaponRules.STATS:
		var crossbow := weapon == CROSSBOW
		assert_eq(WeaponRules.targets(weapon), 3 if crossbow else 1)
		assert_eq(WeaponRules.reloads_alone(weapon), crossbow)
	assert_eq(WeaponRules.targets(WeaponRules.upgrade(CROSSBOW)), 3)


func test_only_the_heavy_slows_the_player_down() -> void:
	for weapon: int in WeaponRules.STATS:
		assert_eq(WeaponRules.pace(weapon), 0.8 if weapon == HEAVY else 1.0)
	assert_eq(WeaponRules.pace(WeaponRules.upgrade(HEAVY)), 0.8)
	assert_eq(WeaponRules.pace(KnifeRules.HELD), 1.0)


func test_only_the_sniper_has_a_scope_that_brings_the_view_closer() -> void:
	for weapon: int in WeaponRules.STATS:
		assert_eq(WeaponRules.has_scope(weapon), weapon == SNIPER)
	assert_lt(WeaponRules.aim_fov(75.0, SNIPER), WeaponRules.aim_fov(75.0) / 2.0)
	assert_eq(WeaponRules.aim_fov(75.0, WeaponRules.upgrade(SNIPER)), 75.0 * 0.25)


func test_only_the_guns_with_bullets_fire_them_and_none_of_these_throws_papers() -> void:
	for weapon: int in WeaponRules.STATS:
		assert_eq(BulletRules.fires(weapon), weapon in BULLETS, WeaponRules.weapon_name(weapon))
	for gun in ALL:
		assert_false(PaperRules.throws(gun))


func test_the_crossbow_shows_no_fire() -> void:
	for gun in ALL:
		assert_eq(GunFeel.flashes(gun), gun != CROSSBOW, WeaponRules.weapon_name(gun))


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
