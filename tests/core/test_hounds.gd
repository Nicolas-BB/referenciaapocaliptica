extends GutTest
## Tests for the pack of zombie dogs (RF-78): its values and how it comes (N343-A to N350-A).

const HOUND := ZombieKinds.Kind.HOUND
const COMMON := ZombieKinds.Kind.COMMON
const TANK := ZombieKinds.Kind.TANK


func test_a_pack_comes_every_3_waves_from_the_8th() -> void:
	for wave in range(1, 8):
		assert_eq(ZombieKinds.hound_count(wave, 4), 0, "wave %d" % wave)
	for wave in [8, 11, 14, 32]:
		assert_eq(ZombieKinds.hound_count(wave, 1), 4, "wave %d" % wave)
	for wave in [9, 10, 12, 13]:
		assert_eq(ZombieKinds.hound_count(wave, 1), 0, "wave %d" % wave)


func test_never_in_the_same_wave_as_the_werewolf() -> void:
	for wave in range(1, 60):
		var both := ZombieKinds.hound_count(wave, 1) > 0 and ZombieKinds.werewolf_count(wave) > 0
		assert_false(both, "wave %d" % wave)


func test_two_more_for_each_extra_player() -> void:
	assert_eq(ZombieKinds.hound_count(8, 2), 6)
	assert_eq(ZombieKinds.hound_count(8, 4), 10)


func test_the_pack_comes_in_a_row_in_the_place_of_common_ones() -> void:
	for draw in 30:
		for players in [1, 4]:
			var kinds := ZombieKinds.lineup(8, players)
			var total := WaveRules.total(8, players)
			var count := ZombieKinds.hound_count(8, players)
			assert_eq(kinds.size(), total)
			assert_eq(kinds.count(HOUND), count)
			assert_eq(kinds.count(ZombieKinds.Kind.FAST), ZombieKinds.fast_count(8, total))
			assert_eq(kinds.count(TANK), ZombieKinds.tank_count(8, players))
			var first := kinds.find(HOUND)
			assert_eq(kinds.rfind(HOUND), first + count - 1, "all in a row")
			assert_gt(first, 0)
			assert_true(kinds.find(TANK) >= total / 2.0, "the tanks still in the second half")


func test_only_the_dogs_at_the_start_come_together() -> void:
	var line: Array[ZombieKinds.Kind] = [HOUND, HOUND, HOUND, COMMON, HOUND]
	assert_eq(ZombieKinds.pack_size(line), 3)
	line = [COMMON, HOUND]
	assert_eq(ZombieKinds.pack_size(line), 1)


func test_a_whole_pack_fits_among_the_ones_alive() -> void:
	for players in [1, 2, 3, 4]:
		assert_lt(ZombieKinds.hound_count(8, players), WaveRules.alive_limit(players))


func test_a_third_of_the_health_of_the_wave() -> void:
	assert_eq(ZombieKinds.health(HOUND, 8), 47)


func test_it_catches_who_walks_but_not_who_runs() -> void:
	assert_eq(ZombieKinds.speed(HOUND, 8), 8.0)
	assert_gt(ZombieKinds.speed(HOUND), Movement.WALK_SPEED)
	assert_lt(ZombieKinds.speed(HOUND), Movement.RUN_SPEED)


func test_it_bites_faster_than_the_others_hit() -> void:
	assert_eq(ZombieKinds.damage(HOUND), 10)
	assert_eq(ZombieKinds.attack_interval(HOUND), 0.7)
	assert_eq(ZombieKinds.attack_interval(COMMON), HealthRules.ATTACK_INTERVAL)
	assert_eq(ZombieKinds.tear_time(HOUND), 1.5)


func test_it_pays_30_with_a_headshot_or_not() -> void:
	assert_eq(MoneyRules.reward(true, false, HOUND), 30)
	assert_eq(MoneyRules.reward(true, true, HOUND), 30)
	assert_eq(MoneyRules.reward(false, true, HOUND), MoneyRules.HIT)


func test_the_laser_fills_it_in_half_a_second() -> void:
	assert_almost_eq(DeadlineRules.filled(HOUND, 0.5), 1.0, 0.001)


func test_it_does_not_climb_into_the_bus() -> void:
	assert_false(BoardingRules.can_board(HOUND))


func test_whoever_aims_at_it_aims_low() -> void:
	assert_eq(ZombieKinds.tall(COMMON), 1.0)
	var top := DeployRules.BODY_HIGH * ZombieKinds.tall(HOUND)
	assert_lt(top, 1.0)
	var eye := Vector3(0, 1.6, 0)
	var feet := Vector3(0, 0, -4)
	var point := DeployRules.aimed_point(eye, Vector3.FORWARD, feet, ZombieKinds.tall(HOUND))
	assert_almost_eq(point.y, top, 0.001)


func test_the_pack_comes_out_side_by_side() -> void:
	var den := Vector3(3, -4, 7)
	for side in [0.0, 0.3, 0.8]:
		assert_almost_eq(RiseRules.beside(den, side, 0.0).distance_to(den), 1.1, 0.001)
		assert_almost_eq(RiseRules.beside(den, side, 1.0).distance_to(den), 3.5, 0.001)
	assert_gt(RiseRules.PACK_NEAR, WaveRules.OCCUPIED_DISTANCE)
