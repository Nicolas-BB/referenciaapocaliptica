extends GutTest
## Tests for the guns of the wall in game/core/weapon_rules.gd: Daily and Sprint (G12-A,
## G13-A), the prices (G14-A), the slots (G9-A), the distance to buy (K6-A) and the texts
## (H13-A, H14-A).

const PISTOL := WeaponRules.Weapon.PISTOL
const DAILY := WeaponRules.Weapon.DAILY
const SPRINT := WeaponRules.Weapon.SPRINT


func test_the_guns_have_their_names() -> void:  # X257
	assert_eq(WeaponRules.weapon_name(PISTOL), "Grampeador")
	assert_eq(WeaponRules.weapon_name(DAILY), "Escopeta")
	assert_eq(WeaponRules.weapon_name(SPRINT), "Metralhadora")


func test_the_daily_spreads_8_pellets_of_15() -> void:
	assert_eq(WeaponRules.pellets(DAILY), 8)
	assert_eq(WeaponRules.damage(false, DAILY), 15)
	assert_eq(WeaponRules.damage(true, DAILY), 30)
	assert_eq(WeaponRules.damage(false, DAILY) * 8, 120)  # all of them, up close


func test_the_daily_fires_one_shot_every_0_8_s() -> void:
	assert_false(WeaponRules.is_automatic(DAILY))
	assert_false(WeaponRules.can_shoot(6, false, 0.79, DAILY))
	assert_true(WeaponRules.can_shoot(6, false, 0.8, DAILY))


func test_the_daily_spread() -> void:
	assert_eq(WeaponRules.spread_degrees(false, DAILY), 6.0)
	assert_eq(WeaponRules.spread_degrees(true, DAILY), 4.0)


func test_the_sprint_is_automatic_and_fast() -> void:
	assert_true(WeaponRules.is_automatic(SPRINT))
	assert_eq(WeaponRules.pellets(SPRINT), 1)
	assert_eq(WeaponRules.damage(false, SPRINT), 30)
	assert_eq(WeaponRules.damage(true, SPRINT), 60)
	assert_true(WeaponRules.can_shoot(30, false, 0.1, SPRINT))
	assert_false(WeaponRules.can_shoot(30, false, 0.09, SPRINT))


func test_the_sprint_is_exact_while_aiming() -> void:
	assert_eq(WeaponRules.spread_degrees(false, SPRINT), 2.5)
	assert_eq(WeaponRules.spread_degrees(true, SPRINT), 0.0)


func test_magazines_reserves_and_reloads() -> void:
	assert_eq(WeaponRules.magazine(DAILY), 6)
	assert_eq(WeaponRules.max_reserve(DAILY), 30)
	assert_eq(WeaponRules.reload_time(DAILY), 2.5)
	assert_eq(WeaponRules.magazine(SPRINT), 30)
	assert_eq(WeaponRules.max_reserve(SPRINT), 120)
	assert_eq(WeaponRules.reload_time(SPRINT), 2.0)


func test_a_reload_fills_the_magazine_from_the_reserve() -> void:
	assert_eq(WeaponRules.after_reload(2, 30, DAILY), Vector2i(6, 26))
	assert_eq(WeaponRules.after_reload(0, 120, SPRINT), Vector2i(30, 90))


func test_a_short_reserve_fills_what_it_can() -> void:
	assert_eq(WeaponRules.after_reload(1, 3, DAILY), Vector2i(4, 0))


func test_no_reload_with_an_empty_reserve() -> void:
	assert_false(WeaponRules.can_reload(2, false, 0, DAILY))
	assert_false(WeaponRules.reloads_on_click(0, false, 0))
	assert_true(WeaponRules.can_reload(2, false, 5, DAILY))
	assert_false(WeaponRules.can_reload(6, false, 5, DAILY))


func test_only_an_empty_gun_with_no_reserve_clicks() -> void:
	assert_true(WeaponRules.dry_fires(0, false, 0))  # X150-Ok
	assert_false(WeaponRules.dry_fires(0, false, 5))  # it reloads instead
	assert_false(WeaponRules.dry_fires(0, false, WeaponRules.INFINITE))  # the pistol
	assert_false(WeaponRules.dry_fires(2, false, 0))
	assert_false(WeaponRules.dry_fires(0, true, 0))


func test_ammo_is_full_with_a_full_magazine_and_reserve() -> void:
	assert_true(WeaponRules.ammo_full(6, 30, DAILY))
	assert_false(WeaponRules.ammo_full(5, 30, DAILY))
	assert_false(WeaponRules.ammo_full(6, 29, DAILY))
	assert_true(WeaponRules.ammo_full(12, WeaponRules.INFINITE, PISTOL))


func test_the_wall_sells_the_gun_then_its_ammo() -> void:
	var only_pistol: Array[int] = [PISTOL]
	var with_daily: Array[int] = [PISTOL, DAILY]
	var with_sprint: Array[int] = [PISTOL, SPRINT]
	assert_eq(WeaponRules.price(DAILY, only_pistol), 750)
	assert_eq(WeaponRules.price(DAILY, with_daily), 300)
	assert_eq(WeaponRules.price(SPRINT, with_daily), 1250)
	assert_eq(WeaponRules.price(SPRINT, with_sprint), 500)


func test_a_new_gun_takes_the_free_slot() -> void:
	var owned: Array[int] = [PISTOL]
	assert_eq(WeaponRules.after_buying(owned, 0, DAILY), [PISTOL, DAILY])


func test_with_both_slots_full_the_gun_in_the_hand_goes_away() -> void:
	var owned: Array[int] = [PISTOL, DAILY]
	assert_eq(WeaponRules.after_buying(owned, 1, SPRINT), [PISTOL, SPRINT])
	assert_eq(WeaponRules.after_buying(owned, 0, SPRINT), [SPRINT, DAILY])


func test_buying_a_gun_she_has_changes_nothing() -> void:
	var owned: Array[int] = [PISTOL, DAILY]
	assert_eq(WeaponRules.after_buying(owned, 0, DAILY), [PISTOL, DAILY])


func test_buys_up_to_1_5_m_from_the_wall() -> void:
	var wall := Vector3(-10, 0, -20)
	assert_true(WeaponRules.can_buy(wall, Vector3(-10, 0, -18.5)))
	assert_false(WeaponRules.can_buy(wall, Vector3(-10, 0, -18.4)))
	assert_true(WeaponRules.can_buy(wall, Vector3(-10, 0, -18.4), 0.5))


func test_the_texts_by_the_wall() -> void:
	var buy := WeaponRules.buy_prompt("E", DAILY, false, false, 750)
	assert_eq(buy, PackedStringArray(["E", "Comprar Escopeta · R$ 750"]))
	buy = WeaponRules.buy_prompt("E", SPRINT, false, false, 1250)
	assert_eq(buy, PackedStringArray(["E", "Comprar Metralhadora · R$ 1.250"]))
	var ammo := WeaponRules.buy_prompt("E", DAILY, true, false, 300)
	assert_eq(ammo, PackedStringArray(["E", "Munição da Escopeta · R$ 300"]))
	var full := WeaponRules.buy_prompt("E", SPRINT, true, true, 500)
	assert_eq(full, PackedStringArray(["", "Munição cheia"]))


func test_the_reserve_on_the_screen() -> void:
	assert_eq(WeaponRules.reserve_text(30), "30")
	assert_eq(WeaponRules.reserve_text(0), "0")
