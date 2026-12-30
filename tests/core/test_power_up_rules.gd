extends GutTest
## Tests for the rules of the power-ups in game/core/power_up_rules.gd (N52-A, N53-A, W17-A,
## K16-A, N55-B, G27-A, G28-B, G30-A, G31-A, G32-Ok, G33-A, X26-A, H22-A, H23-Ok).

const KIND := PowerUpRules.Kind


func test_one_kill_in_25_leaves_one() -> void:
	assert_eq(PowerUpRules.CHANCE, 0.04)
	assert_true(PowerUpRules.drops(0.039, 0, true))
	assert_false(PowerUpRules.drops(0.04, 0, true))


func test_at_most_2_fall_in_a_wave() -> void:
	assert_true(PowerUpRules.drops(0.0, 1, true))
	assert_false(PowerUpRules.drops(0.0, 2, true))


func test_a_zombie_still_in_the_yard_leaves_none() -> void:
	assert_false(PowerUpRules.drops(0.0, 0, false))
	assert_false(PowerUpRules.drops_ammo(0.0, 0, false))


func test_the_full_ammo_has_a_draw_and_a_limit_of_its_own() -> void:  # N372-Ok
	assert_eq(PowerUpRules.AMMO_CHANCE, 0.08)
	assert_true(PowerUpRules.drops_ammo(0.079, 0, true))
	assert_false(PowerUpRules.drops_ammo(0.08, 0, true))
	assert_true(PowerUpRules.drops_ammo(0.0, 1, true))
	assert_false(PowerUpRules.drops_ammo(0.0, 2, true))


func test_the_7_are_as_likely() -> void:  # N53-A, N193-A
	assert_eq(PowerUpRules.pick(0.0), KIND.FORMAT)
	assert_eq(PowerUpRules.pick(0.14), KIND.FORMAT)
	assert_eq(PowerUpRules.pick(0.15), KIND.HOTFIX)
	assert_eq(PowerUpRules.pick(0.4), KIND.BACKUP)
	assert_eq(PowerUpRules.pick(0.5), KIND.DOUBLE_MONEY)
	assert_eq(PowerUpRules.pick(0.7), KIND.OVERCLOCK)
	assert_eq(PowerUpRules.pick(0.8), KIND.PHOTO)
	assert_eq(PowerUpRules.pick(0.99), KIND.COFFEE)
	assert_eq(PowerUpRules.pick(1.0), KIND.COFFEE)


func test_the_names() -> void:  # X257
	assert_eq(PowerUpRules.kind_name(KIND.FORMAT), "Limpa Tudo")
	assert_eq(PowerUpRules.kind_name(KIND.HOTFIX), "Reparo Geral")
	assert_eq(PowerUpRules.kind_name(KIND.BACKUP), "Munição Cheia")
	assert_eq(PowerUpRules.kind_name(KIND.DOUBLE_MONEY), "PLR em Dobro")
	assert_eq(PowerUpRules.kind_name(KIND.OVERCLOCK), "Fúria")
	assert_eq(PowerUpRules.kind_name(KIND.PHOTO), "Fotografia")  # X224-A
	assert_eq(PowerUpRules.kind_name(KIND.COFFEE), "Café")


func test_each_one_has_a_name_and_a_color() -> void:
	assert_eq(PowerUpRules.NAMES.size(), KIND.size())
	assert_eq(PowerUpRules.COLORS.size(), KIND.size())


func test_how_long_each_one_lasts() -> void:
	assert_eq(PowerUpRules.effect_time(KIND.DOUBLE_MONEY), 30.0)
	assert_eq(PowerUpRules.effect_time(KIND.OVERCLOCK), 30.0)
	assert_eq(PowerUpRules.effect_time(KIND.PHOTO), 10.0)  # N183-A
	assert_eq(PowerUpRules.effect_time(KIND.COFFEE), 30.0)  # N188-A
	assert_eq(PowerUpRules.effect_time(KIND.FORMAT), 0.0)
	assert_eq(PowerUpRules.effect_time(KIND.HOTFIX), 0.0)
	assert_eq(PowerUpRules.effect_time(KIND.BACKUP), 0.0)


func test_the_photo_has_6_s_with_no_color_and_4_s_of_it_coming_back() -> void:  # N183-A
	assert_eq(PowerUpRules.photo_color(10.0), 0.0)
	assert_eq(PowerUpRules.photo_color(4.0), 0.0)
	assert_eq(PowerUpRules.photo_color(2.0), 0.5)
	assert_eq(PowerUpRules.photo_color(0.0), 1.0)


func test_the_coffee_doubles_the_pace() -> void:  # N189-A
	assert_eq(PowerUpRules.pace(true), 2.0)
	assert_eq(PowerUpRules.pace(false), 1.0)


func test_the_coffee_halves_the_time_between_two_shots() -> void:  # N189-A
	var daily := WeaponRules.Weapon.DAILY
	assert_false(WeaponRules.can_shoot(6, false, 0.39, daily, true))
	assert_true(WeaponRules.can_shoot(6, false, 0.4, daily, true))
	assert_true(WeaponRules.can_shoot(30, false, 0.05, WeaponRules.Weapon.SPRINT, true))
	assert_false(WeaponRules.is_automatic(daily, true))


func test_the_coffee_makes_the_pistol_automatic_at_the_same_rate() -> void:  # N190-A
	var pistol := WeaponRules.Weapon.PISTOL
	assert_false(WeaponRules.is_automatic(pistol))
	assert_true(WeaponRules.is_automatic(pistol, true))
	assert_eq(WeaponRules.interval(pistol, true), 0.15)


func test_it_is_picked_from_up_to_1_m_away() -> void:
	var power_up := Vector3(5, 0, 5)
	assert_true(PowerUpRules.can_pick(power_up, Vector3(5, 0, 6)))
	assert_false(PowerUpRules.can_pick(power_up, Vector3(5, 0, 6.1)))


func test_it_stays_30_s_and_blinks_in_the_last_3_s() -> void:
	assert_eq(PowerUpRules.LIFETIME, 30.0)
	assert_true(PowerUpRules.shows(3.5))
	assert_true(PowerUpRules.shows(2.9))
	assert_false(PowerUpRules.shows(2.7))
	assert_false(PowerUpRules.shows(0.0))


func test_the_double_money_doubles() -> void:
	assert_eq(PowerUpRules.money(50, false), 50)
	assert_eq(PowerUpRules.money(50, true), 100)


func test_the_double_money_doubles_the_boards_under_the_same_limit() -> void:
	assert_eq(BarricadeRules.pay(0, true), 20)
	assert_eq(BarricadeRules.pay(80, true), 20)
	assert_eq(BarricadeRules.pay(90, true), 10)
	assert_eq(BarricadeRules.pay(100, true), 0)


func test_the_overclock_kills_with_any_hit() -> void:
	assert_eq(PowerUpRules.damage(15, 160, false), 15)
	assert_eq(PowerUpRules.damage(15, 160, true), 160)
	assert_eq(PowerUpRules.damage(150, 100, true), 150)


func test_the_format_and_the_hotfix_pay_each_player() -> void:
	assert_eq(PowerUpRules.FORMAT_PAY, 400)
	assert_eq(PowerUpRules.HOTFIX_PAY, 200)
