extends GutTest
## Tests for the kinds of zombie in game/core/zombie_kinds.gd (N138-A to N141-A, N147-A).

const COMMON := ZombieKinds.Kind.COMMON
const FAST := ZombieKinds.Kind.FAST


func test_the_common_one_did_not_change() -> void:
	assert_eq(ZombieKinds.speed(COMMON), ZombieRules.SPEED)
	assert_eq(ZombieKinds.damage(COMMON), HealthRules.ZOMBIE_DAMAGE)
	assert_eq(ZombieKinds.health(COMMON, 4), WaveRules.zombie_health(4))


func test_the_fast_one_reaches_who_crouches_but_not_who_walks() -> void:
	assert_gt(ZombieKinds.speed(FAST), Movement.CROUCH_SPEED)
	assert_lt(ZombieKinds.speed(FAST), Movement.WALK_SPEED)


func test_the_fast_one_has_half_the_health_of_the_wave() -> void:
	assert_eq(ZombieKinds.health(FAST, 4), 80)
	assert_eq(ZombieKinds.health(FAST, 8), 120)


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
	assert_eq(ZombieKinds.fast_count(4, WaveRules.total(4, 1)), 3)
	assert_eq(ZombieKinds.fast_count(8, WaveRules.total(8, 1)), 10)


func test_the_lineup_keeps_the_total_of_the_wave() -> void:
	var kinds := ZombieKinds.lineup(8, 27)
	assert_eq(kinds.size(), 27)
	assert_eq(kinds.count(FAST), 10)
	assert_eq(kinds.count(COMMON), 17)


func test_the_fast_one_runs_and_the_common_one_never_does() -> void:
	var fast := ZombieKinds.speed(FAST)
	assert_eq(ZombieRules.clip(false, 0.0, fast, true), ZombieRules.Clip.RUN)
	assert_eq(ZombieRules.clip(false, 0.0, fast, false), ZombieRules.Clip.WALK)


func test_the_fast_one_walks_when_held_back_and_stands_when_stopped() -> void:
	assert_eq(ZombieRules.clip(false, 0.0, ZombieRules.SPEED, true), ZombieRules.Clip.WALK)
	assert_eq(ZombieRules.clip(false, 0.0, 0.0, true), ZombieRules.Clip.IDLE)


func test_going_after_the_player_again_cuts_the_attack_of_the_fast_one() -> void:
	var fast := ZombieKinds.speed(FAST)
	assert_eq(ZombieRules.clip(false, 0.5, 0.0, true), ZombieRules.Clip.ATTACK)
	assert_eq(ZombieRules.clip(false, 0.5, fast, true), ZombieRules.Clip.RUN)
	assert_eq(ZombieRules.clip(true, 0.5, fast, true), ZombieRules.Clip.DEATH)
