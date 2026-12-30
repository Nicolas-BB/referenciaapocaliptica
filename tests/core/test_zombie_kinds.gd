extends GutTest
## Tests for the kinds of zombie in game/core/zombie_kinds.gd (N138-A to N147-A, N155-A).
## The one that bursts is in test_blast_rules.gd.

const COMMON := ZombieKinds.Kind.COMMON
const FAST := ZombieKinds.Kind.FAST
const TANK := ZombieKinds.Kind.TANK
const BLOATED := ZombieKinds.Kind.BLOATED


func test_the_common_one_has_the_values_of_the_wave() -> void:
	assert_eq(ZombieKinds.speed(COMMON), ZombieRules.SPEED)
	assert_eq(ZombieKinds.speed(COMMON, 4), ZombieRules.common_speed(4))
	assert_eq(ZombieKinds.damage(COMMON, 3), HealthRules.zombie_damage(3))
	assert_eq(ZombieKinds.health(COMMON, 4), WaveRules.zombie_health(4))


func test_the_fast_one_reaches_who_walks_but_not_who_runs() -> void:
	assert_gt(ZombieKinds.speed(FAST), Movement.WALK_SPEED)
	assert_lt(ZombieKinds.speed(FAST), Movement.RUN_SPEED)


func test_who_walks_gets_away_from_the_heavy_ones() -> void:
	assert_eq(ZombieKinds.speed(TANK), 1.5)
	assert_eq(ZombieKinds.speed(BLOATED), 2.5)
	assert_lt(ZombieKinds.speed(BLOATED), Movement.WALK_SPEED)


func test_the_fast_one_has_half_the_health_of_the_wave() -> void:
	assert_eq(ZombieKinds.health(FAST, 4), 50)
	assert_eq(ZombieKinds.health(FAST, 8), 70)


func test_a_player_falls_after_7_hits_of_the_fast_one() -> void:
	var hits := ceili(HealthRules.PLAYER_HEALTH / float(ZombieKinds.damage(FAST)))
	assert_eq(hits, 7)


func test_no_fast_ones_before_wave_4() -> void:
	for wave in [1, 2, 3]:
		assert_eq(ZombieKinds.fast_count(wave, WaveRules.total(wave, 4)), 0)


func test_the_share_of_fast_ones_grows_up_to_40_percent() -> void:
	assert_eq(ZombieKinds.fast_count(4, 100), 20)
	assert_eq(ZombieKinds.fast_count(5, 100), 25)
	assert_eq(ZombieKinds.fast_count(8, 100), 40)
	assert_eq(ZombieKinds.fast_count(20, 100), 40)


func test_the_fast_ones_with_one_player() -> void:
	assert_eq(ZombieKinds.fast_count(4, WaveRules.total(4, 1)), 3)  # 20% of 15
	assert_eq(ZombieKinds.fast_count(8, WaveRules.total(8, 1)), 10)  # 40% of 27


func test_the_lineup_keeps_the_total_of_the_wave() -> void:
	var kinds := ZombieKinds.lineup(8, 1)
	assert_eq(kinds.size(), WaveRules.total(8, 1))
	assert_eq(kinds.count(TANK), 1)
	assert_eq(kinds.count(FAST), 10)
	var others := kinds.count(TANK) + kinds.count(FAST) + kinds.count(BLOATED)
	others += kinds.count(ZombieKinds.Kind.HOUND)
	assert_eq(kinds.count(COMMON), kinds.size() - others)
	assert_gte(kinds.count(COMMON), kinds.count(FAST), "no kind is more than the common one")


func test_the_tank_has_4_times_the_health_of_the_wave() -> void:
	assert_eq(ZombieKinds.health(TANK, 7), WaveRules.zombie_health(7) * 4)


func test_a_player_falls_after_2_hits_of_the_tank() -> void:
	assert_eq(ceili(HealthRules.PLAYER_HEALTH / float(ZombieKinds.damage(TANK))), 2)


func test_the_tank_tears_boards_twice_as_fast() -> void:
	assert_eq(ZombieKinds.tear_time(TANK), BarricadeRules.TEAR_TIME / 2.0)
	assert_eq(ZombieKinds.tear_time(FAST), BarricadeRules.TEAR_TIME)


func test_a_hit_swings_the_tank_a_third() -> void:
	assert_almost_eq(rad_to_deg(FlinchRules.ANGLE * ZombieKinds.flinch(TANK)), 5.0, 0.01)
	assert_almost_eq(rad_to_deg(FlinchRules.MAX_ANGLE * ZombieKinds.flinch(TANK)), 10.0, 0.01)


func test_one_tank_from_wave_7_and_one_more_every_3_waves() -> void:
	assert_eq(ZombieKinds.tank_count(6, 4), 0)
	assert_eq(ZombieKinds.tank_count(7, 1), 1)
	assert_eq(ZombieKinds.tank_count(9, 1), 1)
	assert_eq(ZombieKinds.tank_count(10, 1), 2)
	assert_eq(ZombieKinds.tank_count(13, 1), 3)


func test_the_tanks_grow_with_the_group_as_the_total_does() -> void:
	assert_eq(ZombieKinds.tank_count(7, 2), 1)
	assert_eq(ZombieKinds.tank_count(7, 3), 2)
	assert_eq(ZombieKinds.tank_count(10, 2), 3)
	assert_eq(ZombieKinds.tank_count(10, 4), 5)


func test_the_tanks_come_only_in_the_second_half() -> void:
	for draw in 30:
		var kinds := ZombieKinds.lineup(13, 4)
		assert_eq(kinds.size(), WaveRules.total(13, 4))
		assert_eq(kinds.count(TANK), 7)
		assert_true(kinds.find(TANK) >= kinds.size() / 2.0)


func test_the_common_one_walks_in_the_first_waves_and_runs_later() -> void:
	var run_from := ZombieKinds.run_from(COMMON)
	assert_eq(_moving(ZombieKinds.speed(COMMON, 1), run_from), ZombieRules.Clip.WALK)
	assert_eq(_moving(ZombieKinds.speed(COMMON, 9), run_from), ZombieRules.Clip.WALK)
	assert_eq(_moving(ZombieKinds.speed(COMMON, 10), run_from), ZombieRules.Clip.RUN)


func test_the_fast_one_always_runs_and_the_heavy_ones_never_do() -> void:
	var fast := ZombieKinds.speed(FAST)
	assert_eq(_moving(fast, ZombieKinds.run_from(FAST)), ZombieRules.Clip.RUN)
	assert_eq(_moving(fast, ZombieKinds.run_from(TANK)), ZombieRules.Clip.WALK)
	assert_eq(_moving(fast, ZombieKinds.run_from(BLOATED)), ZombieRules.Clip.WALK)


func test_the_fast_one_walks_when_held_back_and_stands_when_stopped() -> void:
	var run_from := ZombieKinds.run_from(FAST)
	assert_eq(_moving(run_from * 0.9, run_from), ZombieRules.Clip.WALK)
	assert_eq(_moving(0.0, run_from), ZombieRules.Clip.IDLE)


func test_going_after_the_player_again_cuts_the_attack_of_a_runner() -> void:
	var fast := ZombieKinds.speed(FAST)
	var run_from := ZombieKinds.run_from(FAST)
	assert_eq(ZombieRules.clip(false, 0.5, 0.0, run_from), ZombieRules.Clip.ATTACK)
	assert_eq(ZombieRules.clip(false, 0.5, fast, run_from), ZombieRules.Clip.RUN)
	assert_eq(ZombieRules.clip(true, 0.5, fast, run_from), ZombieRules.Clip.DEATH)


func _moving(speed: float, run_from: float) -> ZombieRules.Clip:
	return ZombieRules.clip(false, 0.0, speed, run_from)
