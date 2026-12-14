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


func test_the_5_are_as_likely() -> void:
	assert_eq(PowerUpRules.pick(0.0), KIND.FORMAT)
	assert_eq(PowerUpRules.pick(0.19), KIND.FORMAT)
	assert_eq(PowerUpRules.pick(0.2), KIND.HOTFIX)
	assert_eq(PowerUpRules.pick(0.5), KIND.BACKUP)
	assert_eq(PowerUpRules.pick(0.7), KIND.DOUBLE_MONEY)
	assert_eq(PowerUpRules.pick(0.99), KIND.OVERCLOCK)
	assert_eq(PowerUpRules.pick(1.0), KIND.OVERCLOCK)


func test_the_names() -> void:
	assert_eq(PowerUpRules.kind_name(KIND.FORMAT), "Formatar")
	assert_eq(PowerUpRules.kind_name(KIND.HOTFIX), "Hotfix")
	assert_eq(PowerUpRules.kind_name(KIND.BACKUP), "Backup")
	assert_eq(PowerUpRules.kind_name(KIND.DOUBLE_MONEY), "PLR em Dobro")
	assert_eq(PowerUpRules.kind_name(KIND.OVERCLOCK), "Overclock")


func test_only_the_double_money_and_the_overclock_last() -> void:
	assert_true(PowerUpRules.is_timed(KIND.DOUBLE_MONEY))
	assert_true(PowerUpRules.is_timed(KIND.OVERCLOCK))
	assert_false(PowerUpRules.is_timed(KIND.FORMAT))
	assert_false(PowerUpRules.is_timed(KIND.HOTFIX))
	assert_false(PowerUpRules.is_timed(KIND.BACKUP))
	assert_eq(PowerUpRules.EFFECT_TIME, 30.0)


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


func test_the_texts() -> void:
	assert_eq(PowerUpRules.announce_text("Ana", KIND.DOUBLE_MONEY), "Ana pegou: PLR em Dobro!")
	assert_eq(PowerUpRules.counter_text(KIND.OVERCLOCK, 23), "Overclock · 23 s")
