extends GutTest
## Tests for the mystery box rules in game/core/box_rules.gd (N37-A, N38-B, K9-B, K10-A,
## H17-Ok, H18-Ok, H19-Ok).

const DAILY := WeaponRules.Weapon.DAILY
const SPRINT := WeaponRules.Weapon.SPRINT
const DEPLOY := WeaponRules.Weapon.DEPLOY
const DEADLINE := WeaponRules.Weapon.DEADLINE


func test_the_box_costs_950() -> void:
	assert_eq(BoxRules.PRICE, 950)


func test_the_draw_takes_3_s_and_the_gun_waits_8_s() -> void:
	assert_eq(BoxRules.ROLL_TIME, 3.0)
	assert_eq(BoxRules.TAKE_TIME, 8.0)


func test_the_box_is_used_from_up_to_1_5_m_away() -> void:
	var box := Vector3(29, 0, 20)
	assert_true(BoxRules.can_use(box, Vector3(29, 0, 19)))
	assert_true(BoxRules.can_use(box, Vector3(29, 0, 18.5)))  # exactly 1.5 m
	assert_false(BoxRules.can_use(box, Vector3(29, 0, 18.4)))


func test_the_slack_of_the_server_widens_the_distance() -> void:
	var box := Vector3(29, 0, 20)
	var player := Vector3(29, 0, 18.2)
	assert_false(BoxRules.can_use(box, player))
	assert_true(BoxRules.can_use(box, player, 0.5))


func test_the_draw_has_every_gun_but_the_pistol() -> void:
	for weapon: int in WeaponRules.STATS:
		var out := weapon == WeaponRules.Weapon.PISTOL
		assert_eq(weapon in BoxRules.PRIZES, not out, WeaponRules.weapon_name(weapon))


func test_each_gun_comes_in_its_share_of_100_draws() -> void:  # G51-A
	var draws := {}
	for step in 100:
		var gun := WeaponRules.weapon_name(BoxRules.pick((step + 0.5) / 100.0))
		draws[gun] = draws.get(gun, 0) + 1
	assert_eq(draws["Trovão"], 13)
	assert_eq(draws["Marimbondo"], 13)
	assert_eq(draws["Escopeta"], 11)
	assert_eq(draws["Metralhadora"], 11)
	assert_eq(draws["Sertão"], 10)
	assert_eq(draws["Coice"], 9)
	assert_eq(draws["Ferrão"], 8)
	assert_eq(draws["Gavião"], 7)
	assert_eq(draws["Britadeira"], 6)
	assert_eq(draws["Leitor a Laser"], 5)
	assert_eq(draws["Megafone"], 4)
	assert_eq(draws["Rojão"], 3)


func test_every_prize_has_a_chance_and_they_add_up_to_1() -> void:
	assert_eq(BoxRules.CHANCES.size(), BoxRules.PRIZES.size())
	var total := 0.0
	for chance in BoxRules.CHANCES:
		total += chance
	assert_almost_eq(total, 1.0, 0.0001)


func test_a_roll_out_of_range_still_gives_a_gun() -> void:
	assert_eq(BoxRules.pick(1.0), DEADLINE)
	assert_eq(BoxRules.pick(-0.1), WeaponRules.Weapon.REVOLVER)


func test_the_draw_stops_on_the_prize_a_little_before_the_end() -> void:
	assert_eq(BoxRules.shown_weapon(2.5, DAILY), DAILY)
	assert_eq(BoxRules.shown_weapon(2.5, SPRINT), SPRINT)
	assert_eq(BoxRules.shown_weapon(BoxRules.ROLL_TIME, DAILY), DAILY)
	assert_eq(BoxRules.shown_weapon(BoxRules.ROLL_TIME, SPRINT), SPRINT)
	assert_eq(BoxRules.shown_weapon(BoxRules.ROLL_TIME + 1.0, SPRINT), SPRINT)


func test_the_guns_take_turns_during_the_draw() -> void:
	var turns := 0
	var last := BoxRules.shown_weapon(0.0, SPRINT)
	for step in 300:
		var shown := BoxRules.shown_weapon(step * 0.01, SPRINT)
		if shown != last:
			turns += 1
			last = shown
	assert_eq(turns, BoxRules.FLIPS)


func test_the_turns_get_slower() -> void:
	var changes: Array[float] = []
	var last := BoxRules.shown_weapon(0.0, DAILY)
	for step in 300:
		var time := step * 0.01
		var shown := BoxRules.shown_weapon(time, DAILY)
		if shown != last:
			changes.append(time)
			last = shown
	var first_gap := changes[1] - changes[0]
	var last_gap := changes[-1] - changes[-2]
	assert_gt(last_gap, first_gap)


func test_the_waiting_gun_shows_until_the_last_2_s() -> void:
	assert_true(BoxRules.shows_waiting_gun(8.0))
	assert_true(BoxRules.shows_waiting_gun(2.1))


func test_the_waiting_gun_blinks_in_the_last_2_s() -> void:
	assert_true(BoxRules.shows_waiting_gun(1.9))
	assert_false(BoxRules.shows_waiting_gun(1.6))
	assert_true(BoxRules.shows_waiting_gun(1.4))
	assert_false(BoxRules.shows_waiting_gun(0.1))
	assert_false(BoxRules.shows_waiting_gun(-1.0))


func test_the_text_of_a_free_box_shows_the_price() -> void:
	var prompt := BoxRules.prompt("E", BoxRules.State.IDLE, DAILY, false, false, false)
	assert_eq(prompt, PackedStringArray(["E", "Caixa misteriosa · R$ 950"]))


func test_during_the_draw_the_buyer_and_the_others_see_different_texts_with_no_key() -> void:
	var rolling := BoxRules.State.ROLLING
	var mine := BoxRules.prompt("E", rolling, DAILY, true, false, false)
	assert_eq(mine, PackedStringArray(["", "Sorteando..."]))
	var others := BoxRules.prompt("E", rolling, DAILY, false, false, false)
	assert_eq(others, PackedStringArray(["", "Caixa ocupada"]))


func test_the_waiting_gun_is_taken_with_the_key_to_interact() -> void:
	var prompt := BoxRules.prompt("E", BoxRules.State.READY, SPRINT, false, false, false)
	assert_eq(prompt, PackedStringArray(["E", "Pegar Metralhadora"]))
	prompt = BoxRules.prompt("G", BoxRules.State.READY, SPRINT, false, false, false)
	assert_eq(prompt, PackedStringArray(["G", "Pegar Metralhadora"]))


func test_the_waiting_gun_she_has_fills_its_ammo() -> void:
	var prompt := BoxRules.prompt("E", BoxRules.State.READY, DAILY, true, true, false)
	assert_eq(prompt, PackedStringArray(["E", "Munição da Escopeta"]))
	prompt = BoxRules.prompt("E", BoxRules.State.READY, DEPLOY, true, true, false)
	assert_eq(prompt, PackedStringArray(["E", "Munição do Megafone"]))


func test_the_waiting_gun_she_has_with_full_ammo_does_nothing() -> void:
	var prompt := BoxRules.prompt("E", BoxRules.State.READY, DAILY, true, true, true)
	assert_eq(prompt, PackedStringArray(["", "Munição cheia"]))
