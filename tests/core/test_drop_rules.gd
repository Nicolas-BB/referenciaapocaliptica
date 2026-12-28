extends GutTest
## Tests for the rules of the guns on the floor in game/core/drop_rules.gd (N42-A, N43-A,
## N45-A, K13-Ok, W15-A, W16-Ok, H20-Ok).

const PISTOL := WeaponRules.Weapon.PISTOL
const DAILY := WeaponRules.Weapon.DAILY
const SPRINT := WeaponRules.Weapon.SPRINT


func test_the_gun_stays_30_s_and_blinks_in_the_last_3_s() -> void:
	assert_eq(DropRules.LIFETIME, 30.0)
	assert_eq(DropRules.BLINK_TIME, 3.0)


func test_the_throw_goes_1_m_in_0_4_s() -> void:
	assert_eq(DropRules.THROW_DISTANCE, 1.0)
	assert_eq(DropRules.THROW_TIME, 0.4)


func test_the_gun_is_picked_from_up_to_1_5_m_away() -> void:
	var drop := Vector3(5, 0, 5)
	assert_true(DropRules.can_pick(drop, Vector3(5, 0, 6.5)))
	assert_false(DropRules.can_pick(drop, Vector3(5, 0, 6.6)))


func test_the_slack_of_the_server_widens_the_distance() -> void:
	var drop := Vector3(5, 0, 5)
	var player := Vector3(5, 0, 6.8)
	assert_false(DropRules.can_pick(drop, player))
	assert_true(DropRules.can_pick(drop, player, 0.5))


func test_the_throw_goes_where_she_looks_on_the_floor_plane() -> void:
	var looking_down := Vector3(0, -0.8, -0.6)
	assert_almost_eq(
		DropRules.throw_direction(looking_down), Vector3(0, 0, -1), Vector3.ONE * 0.001
	)
	var looking_up := Vector3(0.6, 0.8, 0)
	assert_almost_eq(DropRules.throw_direction(looking_up), Vector3(1, 0, 0), Vector3.ONE * 0.001)


func test_looking_straight_down_still_gives_a_direction() -> void:
	assert_eq(DropRules.throw_direction(Vector3.DOWN), Vector3.FORWARD)


func test_with_no_wall_the_gun_falls_1_m_ahead() -> void:
	assert_eq(DropRules.throw_length(INF), 1.0)
	assert_eq(DropRules.throw_length(5.0), 1.0)


func test_a_wall_ahead_stops_the_gun_0_3_m_before_it() -> void:
	assert_almost_eq(DropRules.throw_length(1.0), 0.7, 0.001)
	assert_almost_eq(DropRules.throw_length(0.5), 0.2, 0.001)


func test_a_wall_right_ahead_drops_the_gun_at_the_feet() -> void:
	assert_eq(DropRules.throw_length(0.2), 0.0)


func test_the_arc_starts_at_the_chest_and_ends_on_the_floor() -> void:
	var from := Vector3(0, 1.2, 0)
	var to := Vector3(0, 0, -1)
	assert_eq(DropRules.arc_position(from, to, 0.0), from)
	assert_eq(DropRules.arc_position(from, to, DropRules.THROW_TIME), to)
	assert_eq(DropRules.arc_position(from, to, 5.0), to)


func test_the_arc_goes_up_over_the_straight_line_in_the_middle() -> void:
	var from := Vector3(0, 1.2, 0)
	var to := Vector3(0, 0, -1)
	var middle := DropRules.arc_position(from, to, DropRules.THROW_TIME / 2.0)
	assert_almost_eq(middle.y, 0.6 + DropRules.ARC_HEIGHT, 0.001)
	assert_almost_eq(middle.z, -0.5, 0.001)


func test_the_gun_shows_until_the_last_3_s() -> void:
	assert_true(DropRules.shows(30.0))
	assert_true(DropRules.shows(3.1))


func test_the_gun_blinks_in_the_last_3_s() -> void:
	assert_true(DropRules.shows(2.9))
	assert_false(DropRules.shows(2.6))
	assert_true(DropRules.shows(2.4))
	assert_false(DropRules.shows(0.1))


func test_the_text_shows_the_gun_and_its_ammo() -> void:
	var daily := DropRules.prompt("E", DAILY, false, 6, 30)
	assert_eq(daily, PackedStringArray(["E", "Pegar Escopeta · 6 / 30"]))
	var sprint := DropRules.prompt("E", SPRINT, false, 0, 0)
	assert_eq(sprint, PackedStringArray(["E", "Pegar Metralhadora · 0 / 0"]))


func test_the_pistol_shows_the_infinite_reserve() -> void:
	var prompt := DropRules.prompt("E", PISTOL, false, 12, WeaponRules.INFINITE)
	assert_eq(prompt, PackedStringArray(["E", "Pegar Grampeador · 12 / ∞"]))


func test_a_gun_she_has_cannot_be_picked_and_shows_no_key() -> void:
	var daily := DropRules.prompt("E", DAILY, true, 6, 30)
	assert_eq(daily, PackedStringArray(["", "Você já tem a Escopeta"]))
	var pistol := DropRules.prompt("E", PISTOL, true, 12, WeaponRules.INFINITE)
	assert_eq(pistol, PackedStringArray(["", "Você já tem o Grampeador"]))
	var deploy := DropRules.prompt("E", WeaponRules.Weapon.DEPLOY, true, 4, 20)
	assert_eq(deploy, PackedStringArray(["", "Você já tem o Megafone"]))
	var deadline := DropRules.prompt("E", WeaponRules.Weapon.DEADLINE, true, 10, 40)
	assert_eq(deadline, PackedStringArray(["", "Você já tem o Leitor a Laser"]))


func test_the_ammo_said_by_the_player_stays_inside_the_gun() -> void:
	assert_eq(DropRules.clean_ammo(DAILY, 4, 20), Vector2i(4, 20))
	assert_eq(DropRules.clean_ammo(DAILY, 99, 999), Vector2i(6, 30))
	assert_eq(DropRules.clean_ammo(SPRINT, -5, -3), Vector2i(0, 0))


func test_the_pistol_keeps_the_infinite_reserve() -> void:
	assert_eq(DropRules.clean_ammo(PISTOL, 7, 50), Vector2i(7, WeaponRules.INFINITE))
