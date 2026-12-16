extends GutTest
## Tests for the rules of the lamp that fails in game/core/lamp_rules.gd (X115-A).

const STEP := 0.01  # s


func test_the_light_is_steady_before_and_after_a_failure() -> void:
	assert_eq(LampRules.light(-1.0), 1.0)
	assert_eq(LampRules.light(LampRules.failure_seconds()), 1.0)
	assert_eq(LampRules.light(LampRules.failure_seconds() + 5.0), 1.0)


func test_a_failure_dims_the_light() -> void:
	assert_lt(LampRules.light(0.0), 1.0)


func test_the_light_stays_between_off_and_full() -> void:
	for step in LampRules.FAILURE:
		assert_between(step.y, 0.0, 1.0)


func test_there_is_steady_light_between_two_failures() -> void:
	assert_gt(LampRules.MIN_WAIT, 1.0)
	assert_gt(LampRules.MAX_WAIT, LampRules.MIN_WAIT)


## Counts how many times the light comes back in any window of one second.
func test_never_flashes_fast_enough_to_do_harm() -> void:
	var flashes: Array[float] = []
	var seconds := 0.0
	while seconds <= LampRules.failure_seconds() + STEP:
		if LampRules.light(seconds) > LampRules.light(seconds - STEP):
			flashes.append(seconds)
		seconds += STEP
	assert_gt(flashes.size(), 0)
	for first in flashes:
		var in_one_second := flashes.filter(
			func(at: float) -> bool: return at >= first and at < first + 1.0
		)
		assert_lte(in_one_second.size(), LampRules.MAX_FLASHES_PER_SECOND)
