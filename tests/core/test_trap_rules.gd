extends GutTest
## Tests for the traps of the regions, in game/core/trap_rules.gd (RF-50, N257-A to N260-A).

const READY := TrapRules.State.READY
const WORKING := TrapRules.State.WORKING
const COOLING := TrapRules.State.COOLING

const SIZE := Vector3(12, 3, 9)


func test_works_then_recharges_then_is_free_again() -> void:
	assert_eq(TrapRules.next(WORKING), COOLING)
	assert_eq(TrapRules.next(COOLING), READY)


func test_the_times_of_each_state() -> void:
	assert_eq(TrapRules.duration(WORKING), 15.0)
	assert_eq(TrapRules.duration(COOLING), 60.0)
	assert_eq(TrapRules.duration(READY), INF, "it waits for somebody to pay")


func test_only_close_to_the_panel() -> void:
	assert_true(TrapRules.can_use(Vector3.ZERO, Vector3(0, 0, 1.4)))
	assert_false(TrapRules.can_use(Vector3.ZERO, Vector3(0, 0, 1.8)))
	assert_true(TrapRules.can_use(Vector3.ZERO, Vector3(0, 0, 1.8), 0.5), "the slack of the server")


func test_inside_the_area() -> void:
	assert_true(TrapRules.is_inside(Vector3.ZERO, SIZE))
	assert_true(TrapRules.is_inside(Vector3(5.9, 0, -4.4), SIZE))
	assert_true(TrapRules.is_inside(Vector3(0, -0.1, 0), SIZE), "feet a little under the floor")


func test_outside_the_area() -> void:
	assert_false(TrapRules.is_inside(Vector3(6.1, 0, 0), SIZE))
	assert_false(TrapRules.is_inside(Vector3(0, 0, 4.6), SIZE))
	assert_false(TrapRules.is_inside(Vector3(0, 4.9, 0), SIZE), "on the roof")


func test_the_fire_burns_any_zombie_down_in_five_seconds() -> void:
	for wave in [1, 5, 20]:
		for kind: ZombieKinds.Kind in ZombieKinds.STATS:
			var health := ZombieKinds.health(kind, wave)
			var hits := ceili(health / float(TrapRules.fire_damage(health)))
			assert_lte(hits * TrapRules.FIRE_INTERVAL, 5.0)
			assert_gte(hits * TrapRules.FIRE_INTERVAL, 4.0)  # exactly, with as little as the dog has


func test_the_gas_slows_down_and_does_not_stop() -> void:
	var fastest := ZombieKinds.speed(ZombieKinds.Kind.COMMON, 20) * TrapRules.GAS_PACE
	assert_gt(fastest, 0.0)
	assert_lt(fastest, Movement.WALK_SPEED, "anybody walks away from it")


func test_the_crowd_spreads_around_the_sound() -> void:
	var stops := {}
	for number in 20:
		stops[TrapRules.lure_stop(number)] = true
		assert_between(TrapRules.lure_stop(number), 2.99, 4.81)
	assert_eq(stops.size(), TrapRules.LURE_PLACES)
	assert_eq(TrapRules.lure_stop(-3), TrapRules.lure_stop(-3 + TrapRules.LURE_PLACES))


func test_only_a_player_very_close_takes_a_zombie_from_the_sound() -> void:
	assert_true(TrapRules.breaks_lure(Vector3.ZERO, Vector3(1.9, 0.4, 0)))
	assert_false(TrapRules.breaks_lure(Vector3.ZERO, Vector3(2.1, 0, 0)))
	assert_false(TrapRules.breaks_lure(Vector3.ZERO, Vector3(0, 3, 0)), "on another floor")
	assert_gt(TrapRules.LURE_REACH, HealthRules.ATTACK_REACH, "it gets close enough to hit")


func test_the_text_by_the_panel() -> void:
	assert_eq(
		TrapRules.prompt("E", READY, "Incendiar as bombas", 1000),
		PackedStringArray(["E", "Incendiar as bombas · R$ 1.000"])
	)
	assert_eq(TrapRules.prompt("E", WORKING, "", 1000), PackedStringArray(["", "Armadilha ligada"]))
	assert_eq(
		TrapRules.prompt("E", COOLING, "", 1000), PackedStringArray(["", "Armadilha recarregando"])
	)
