extends GutTest
## Tests for the "Estufado", the zombie that bursts: its blast in game/core/blast_rules.gd
## (N148-A, N149-A) and its values in game/core/zombie_kinds.gd (N151-A to N153-A).

const COMMON := ZombieKinds.Kind.COMMON
const BLOATED := ZombieKinds.Kind.BLOATED


func test_the_blast_is_strongest_at_the_center() -> void:
	assert_eq(BlastRules.damage(0.0), 80)


func test_the_blast_gets_weaker_up_to_its_edge() -> void:
	assert_eq(BlastRules.damage(1.5), 50)
	assert_eq(BlastRules.damage(3.0), 20)


func test_nothing_beyond_the_edge() -> void:
	assert_eq(BlastRules.damage(3.01), 0)
	assert_eq(BlastRules.damage(50.0), 0)


func test_one_blast_never_downs_a_player_with_full_health() -> void:
	assert_lt(BlastRules.damage(0.0), HealthRules.PLAYER_HEALTH)


func test_the_belly_swells_during_the_whole_fuse() -> void:
	assert_eq(BlastRules.swelling(0.0), 0.0)
	assert_almost_eq(BlastRules.swelling(BlastRules.FUSE_TIME / 2.0), 0.5, 0.001)
	assert_eq(BlastRules.swelling(BlastRules.FUSE_TIME), 1.0)
	assert_eq(BlastRules.swelling(BlastRules.FUSE_TIME * 2.0), 1.0)


func test_who_runs_away_from_the_swelling_leaves_the_blast() -> void:
	var away := HealthRules.ATTACK_REACH + Movement.WALK_SPEED * BlastRules.FUSE_TIME
	assert_eq(BlastRules.damage(away), 0)


func test_a_tenth_of_the_wave_bursts_from_wave_5_on() -> void:
	assert_eq(ZombieKinds.bloated_count(4, 100), 0)
	assert_eq(ZombieKinds.bloated_count(5, 100), 10)
	assert_eq(ZombieKinds.bloated_count(20, 100), 10)
	assert_eq(ZombieKinds.bloated_count(5, WaveRules.total(5, 1)), 1)


func test_only_the_bloated_one_bursts() -> void:
	for kind: ZombieKinds.Kind in ZombieKinds.Kind.values():
		assert_eq(ZombieKinds.bursts(kind), kind == BLOATED, "kind %d" % kind)


func test_it_is_twice_as_fast_and_as_tough_as_the_common_one() -> void:
	assert_eq(ZombieKinds.speed(BLOATED), ZombieKinds.speed(COMMON) * 2.0)
	assert_lt(ZombieKinds.speed(BLOATED), Movement.CROUCH_SPEED)
	assert_eq(ZombieKinds.health(BLOATED, 5), ZombieKinds.health(COMMON, 5))
