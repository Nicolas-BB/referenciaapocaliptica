extends GutTest
## Tests for the rules of the storm in game/core/storm_rules.gd (X114-A, X121-A).

const STEP := 0.01  # s


func test_it_is_dark_before_and_after_the_lightning() -> void:
	assert_eq(StormRules.light(-1.0), 0.0)
	assert_eq(StormRules.light(0.0), 0.0)
	assert_eq(StormRules.light(StormRules.flash_seconds()), 0.0)
	assert_eq(StormRules.light(StormRules.flash_seconds() + 5.0), 0.0)


func test_the_lightning_reaches_the_full_light() -> void:
	assert_almost_eq(StormRules.light(0.06), 1.0, 0.001)


func test_the_lightning_lasts_less_than_a_second() -> void:
	assert_lt(StormRules.flash_seconds(), 1.0)


func test_the_wait_is_the_decided_one() -> void:
	assert_eq(StormRules.wait(true, 0.0), 20.0)
	assert_eq(StormRules.wait(true, 1.0), 45.0)


func test_a_dry_night_has_fewer_thunders() -> void:
	assert_gte(StormRules.wait(false, 0.0), StormRules.wait(true, 1.0))


func test_the_first_wave_is_always_dry() -> void:
	assert_false(StormRules.rains(1, 0.0))
	assert_true(StormRules.rains(2, 0.0))


func test_three_waves_in_ten_have_rain() -> void:
	var rainy := range(100).filter(func(i: int) -> bool: return StormRules.rains(5, i / 100.0))
	assert_eq(rainy.size(), 30)


func test_the_thunder_comes_1_to_3_s_after_the_lightning() -> void:
	assert_almost_eq(StormRules.thunder_delay(0.0), 1.0, 0.001)
	assert_almost_eq(StormRules.thunder_delay(0.5), 2.0, 0.001)
	assert_almost_eq(StormRules.thunder_delay(1.0), 3.0, 0.001)


func test_a_thunder_comes_before_the_next_lightning() -> void:
	assert_lt(StormRules.MAX_THUNDER_DELAY, StormRules.MIN_WAIT)


func test_each_rain_starts_in_another_moment_of_the_sound() -> void:
	assert_almost_eq(StormRules.rain_start(0, 3, 9.0), 0.0, 0.001)
	assert_almost_eq(StormRules.rain_start(1, 3, 9.0), 3.0, 0.001)
	assert_almost_eq(StormRules.rain_start(2, 3, 9.0), 6.0, 0.001)


## The lightning can come in the middle of a failure of the lamp: both count together.
func test_with_the_lamp_it_never_flashes_fast_enough_to_do_harm() -> void:
	var lightning := _rises(StormRules.light, StormRules.flash_seconds())
	var lamp := _rises(LampRules.light, LampRules.failure_seconds())
	assert_eq(lightning.size(), 1)
	var most := 0
	for first in lamp:
		var in_one_second := lamp.filter(
			func(at: float) -> bool: return at >= first and at < first + 1.0
		)
		most = maxi(most, in_one_second.size())
	assert_lte(most + lightning.size(), LampRules.MAX_FLASHES_PER_SECOND)


## The seconds when the light starts to rise.
func _rises(light: Callable, length: float) -> Array[float]:
	var found: Array[float] = []
	var rising := false
	var seconds := 0.0
	while seconds <= length + STEP:
		var rises: bool = light.call(seconds) > light.call(seconds - STEP)
		if rises and not rising:
			found.append(seconds)
		rising = rises
		seconds += STEP
	return found
