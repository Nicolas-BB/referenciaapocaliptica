extends GutTest
## Tests for the machine that upgrades the guns, in game/core/upgrade_rules.gd, and for the
## upgraded guns in game/core/weapon_rules.gd (PES-62, N194-A to N198-A, G42-A, X230-A).

const PISTOL := WeaponRules.Weapon.PISTOL
const DAILY := WeaponRules.Weapon.DAILY
const SPRINT := WeaponRules.Weapon.SPRINT
const DEADLINE := WeaponRules.Weapon.DEADLINE
const IDLE := UpgradeRules.State.IDLE
const WORKING := UpgradeRules.State.WORKING
const READY := UpgradeRules.State.READY


func test_the_price_and_the_times() -> void:
	assert_eq(UpgradeRules.PRICE, 2500)
	assert_eq(UpgradeRules.WORK_TIME, 3.0)


func test_the_machine_is_used_from_up_to_1_5_m_away() -> void:
	assert_true(UpgradeRules.can_use(Vector3.ZERO, Vector3(1.5, 0, 0)))
	assert_false(UpgradeRules.can_use(Vector3.ZERO, Vector3(1.6, 0, 0)))
	assert_true(UpgradeRules.can_use(Vector3.ZERO, Vector3(1.6, 0, 0), 0.5))


func test_every_gun_is_upgraded_once() -> void:
	for weapon: int in WeaponRules.STATS:
		assert_true(UpgradeRules.can_upgrade(weapon))
		assert_false(UpgradeRules.can_upgrade(WeaponRules.upgrade(weapon)))
	assert_false(UpgradeRules.can_upgrade(-1), "no gun")


func test_the_internet_upgrades_the_gun_of_the_hand() -> void:  # N284-A
	var better := WeaponRules.upgrade(SPRINT)
	assert_eq(UpgradeRules.pick(PISTOL, [PISTOL, DAILY]), PISTOL)
	assert_eq(UpgradeRules.pick(better, [PISTOL, better]), -1, "money instead")
	assert_eq(UpgradeRules.pick(DAILY, [PISTOL]), -1, "she no longer has it")
	assert_eq(UpgradeRules.pick(KnifeRules.HELD, [PISTOL, DAILY]), DAILY)
	assert_eq(UpgradeRules.pick(KnifeRules.HELD, [PISTOL, better]), PISTOL)
	assert_eq(UpgradeRules.pick(KnifeRules.HELD, [better]), -1)


func test_an_upgraded_gun_keeps_its_base() -> void:
	for weapon: int in WeaponRules.STATS:
		var better := WeaponRules.upgrade(weapon)
		assert_ne(better, weapon)
		assert_eq(WeaponRules.base(better), weapon)
		assert_eq(WeaponRules.base(weapon), weapon)
		assert_eq(WeaponRules.upgrade(better), better)


func test_no_gun_nor_the_knife_is_taken_for_an_upgraded_gun() -> void:
	assert_false(WeaponRules.is_upgraded(KnifeRules.HELD))
	assert_eq(WeaponRules.base(KnifeRules.HELD), KnifeRules.HELD)
	assert_false(WeaponRules.is_upgraded(-1))


func test_the_damage_doubles() -> void:
	assert_eq(WeaponRules.damage(false, WeaponRules.upgrade(PISTOL)), 50)
	assert_eq(WeaponRules.damage(true, WeaponRules.upgrade(SPRINT)), 120)


func test_the_magazine_and_the_reserve_grow_by_half() -> void:
	assert_eq(WeaponRules.magazine(WeaponRules.upgrade(PISTOL)), 18)
	assert_eq(WeaponRules.magazine(WeaponRules.upgrade(DAILY)), 9)
	assert_eq(WeaponRules.magazine(WeaponRules.upgrade(SPRINT)), 45)
	assert_eq(WeaponRules.max_reserve(WeaponRules.upgrade(SPRINT)), 180)
	assert_eq(WeaponRules.max_reserve(WeaponRules.upgrade(DEADLINE)), 60)


func test_the_reserve_of_the_pistol_still_never_ends() -> void:
	assert_eq(WeaponRules.max_reserve(WeaponRules.upgrade(PISTOL)), WeaponRules.INFINITE)


func test_the_rest_does_not_change() -> void:
	var better := WeaponRules.upgrade(SPRINT)
	assert_eq(WeaponRules.interval(better), WeaponRules.interval(SPRINT))
	assert_eq(WeaponRules.reload_time(better), WeaponRules.reload_time(SPRINT))
	assert_true(WeaponRules.is_automatic(better))
	assert_true(WeaponRules.is_automatic(WeaponRules.upgrade(PISTOL), true), "with the coffee")
	assert_true(DeadlineRules.sticks(WeaponRules.upgrade(DEADLINE)))


func test_the_name_says_turbo() -> void:  # X257
	assert_eq(WeaponRules.weapon_name(WeaponRules.upgrade(SPRINT)), "Metralhadora Turbo")
	assert_eq(WeaponRules.ammo_text(WeaponRules.upgrade(DAILY)), "Munição da Escopeta Turbo")


func test_who_has_it_upgraded_buys_its_ammo() -> void:
	var guns: Array[int] = [PISTOL, WeaponRules.upgrade(DAILY)]
	assert_eq(WeaponRules.find(guns, DAILY), 1)
	assert_eq(WeaponRules.find(guns, SPRINT), -1)
	assert_eq(WeaponRules.price(DAILY, guns), 300)
	assert_eq(WeaponRules.after_buying(guns, 0, DAILY), guns)


func test_the_upgraded_gun_takes_the_place_of_the_same_one() -> void:
	var guns: Array[int] = [PISTOL, DAILY]
	var after: Array[int] = [PISTOL, WeaponRules.upgrade(DAILY)]
	assert_eq(WeaponRules.after_buying(guns, 0, WeaponRules.upgrade(DAILY)), after)


func test_the_text_of_a_free_machine() -> void:
	var better := WeaponRules.upgrade(SPRINT)
	var pay := UpgradeRules.prompt("E", IDLE, PISTOL, false, SPRINT)
	assert_eq(pay, PackedStringArray(["E", "Melhorar Metralhadora · R$ 2.500"]))
	var done := UpgradeRules.prompt("E", IDLE, PISTOL, false, better)
	assert_eq(done, PackedStringArray(["", "Esta arma já foi melhorada"]))
	var none := UpgradeRules.prompt("E", IDLE, PISTOL, false, -1)
	assert_eq(none, PackedStringArray(["", "Nenhuma arma para melhorar"]))


func test_the_text_of_a_busy_machine() -> void:
	var better := WeaponRules.upgrade(SPRINT)
	var work := UpgradeRules.prompt("E", WORKING, better, true, PISTOL)
	assert_eq(work, PackedStringArray(["", "Melhorando..."]))
	var take := UpgradeRules.prompt("E", READY, better, true, PISTOL)
	assert_eq(take, PackedStringArray(["E", "Pegar Metralhadora Turbo"]))
	for state: UpgradeRules.State in [WORKING, READY]:
		var other := UpgradeRules.prompt("E", state, better, false, PISTOL)
		assert_eq(other, PackedStringArray(["", "Oficina ocupada"]))
