extends GutTest
## Tests for the classes of the players, in game/core/class_rules.gd (RF-69, N233-A, N244-A,
## N253-A to N256-A, H58-A).

const BIA := 0
const JOBIS := 1
const JOAO := 2
const CORONEL := 3

const PISTOL := WeaponRules.Weapon.PISTOL
const DAILY := WeaponRules.Weapon.DAILY
const SPRINT := WeaponRules.Weapon.SPRINT
const DEADLINE := WeaponRules.Weapon.DEADLINE


func _levels(latte: int, cappuccino: int) -> PackedInt32Array:
	return PackedInt32Array([latte, 0, cappuccino])


func test_each_character_has_a_class_with_two_advantages() -> void:
	assert_eq(PlayerRules.CHARACTERS, ["Bia", "Jobis", "João", "Coronel"])
	assert_eq(ClassRules.NAMES, ["Suporte", "Dev", "Infra", "Comercial"])
	assert_eq(ClassRules.PERKS.size(), ClassRules.NAMES.size())
	for perks in ClassRules.PERKS:
		assert_eq(perks.split("\n").size(), 2)


func test_the_support_revives_faster_and_with_more_health() -> void:
	assert_eq(DownRules.REVIVE_TIME / ClassRules.revive_pace(BIA), 1.5)
	assert_eq(ClassRules.revive_health(BIA), 100)
	for other: int in [JOBIS, JOAO, CORONEL]:
		assert_eq(ClassRules.revive_pace(other), 1.0)
		assert_eq(ClassRules.revive_health(other), 50)


func test_the_infra_rebuilds_faster_and_has_more_health() -> void:
	assert_eq(ClassRules.rebuild_pace(JOAO), 2.0)
	assert_eq(ClassRules.max_health(JOAO, _levels(0, 0)), 150)
	for other: int in [BIA, JOBIS, CORONEL]:
		assert_eq(ClassRules.rebuild_pace(other), 1.0)
		assert_eq(ClassRules.max_health(other, _levels(0, 0)), 100)


func test_the_dev_reloads_faster() -> void:
	assert_almost_eq(ClassRules.reload_pace(JOBIS, _levels(0, 0)), 1.3, 0.001)
	for other: int in [BIA, JOAO, CORONEL]:
		assert_eq(ClassRules.reload_pace(other, _levels(0, 0)), 1.0)


func test_the_class_adds_up_with_the_coffee() -> void:
	assert_eq(ClassRules.max_health(JOAO, _levels(3, 0)), 300)
	assert_eq(ClassRules.max_health(BIA, _levels(3, 0)), 250)
	assert_almost_eq(ClassRules.reload_pace(JOBIS, _levels(0, 3)), 1.75, 0.001)
	assert_almost_eq(ClassRules.reload_pace(BIA, _levels(0, 3)), 1.45, 0.001)


func test_the_dev_carries_more_ammo() -> void:
	var share := ClassRules.reserve(JOBIS)
	assert_eq(WeaponRules.max_reserve(DAILY, share), 45)
	assert_eq(WeaponRules.max_reserve(SPRINT, share), 180)
	assert_eq(WeaponRules.max_reserve(DEADLINE, share), 60)
	assert_eq(WeaponRules.max_reserve(WeaponRules.upgrade(SPRINT), share), 270)
	assert_eq(WeaponRules.max_reserve(PISTOL, share), WeaponRules.INFINITE)
	for other: int in [BIA, JOAO, CORONEL]:
		assert_eq(ClassRules.reserve(other), 1.0)


func test_the_ammo_of_the_dev_is_full_only_with_all_of_it() -> void:
	var share := ClassRules.reserve(JOBIS)
	assert_false(WeaponRules.ammo_full(6, 30, DAILY, share))
	assert_true(WeaponRules.ammo_full(6, 45, DAILY, share))


func test_a_gun_on_the_floor_gives_what_she_can_carry() -> void:
	var share := ClassRules.reserve(JOBIS)
	assert_eq(DropRules.clean_ammo(DAILY, 6, 45, share), Vector2i(6, 45))
	assert_eq(DropRules.clean_ammo(DAILY, 6, 45), Vector2i(6, 30))


func test_the_sales_earn_more_and_pay_less() -> void:
	assert_eq(ClassRules.earned(CORONEL, MoneyRules.HIT), 12)
	assert_eq(ClassRules.earned(CORONEL, MoneyRules.KILL), 60)
	assert_eq(ClassRules.earned(CORONEL, MoneyRules.HEAD_KILL), 96)
	assert_eq(ClassRules.cost(CORONEL, 750), 675)
	assert_eq(ClassRules.cost(CORONEL, BoxRules.PRICE), 855)
	assert_eq(ClassRules.cost(CORONEL, UpgradeRules.PRICE), 2250)
	for other: int in [BIA, JOBIS, JOAO]:
		assert_eq(ClassRules.earned(other, 50), 50)
		assert_eq(ClassRules.cost(other, 750), 750)


func test_what_is_not_for_sale_stays_so_with_the_discount() -> void:
	assert_eq(ClassRules.cost(CORONEL, -1), -1)
