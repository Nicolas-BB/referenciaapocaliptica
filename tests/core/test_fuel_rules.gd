extends GutTest
## Tests for the puzzle of the gas station, in game/core/fuel_rules.gd (N277-A).

const FLOOR := FuelRules.ON_FLOOR
const POURED := FuelRules.POURED


func test_draws_different_places() -> void:
	var rng := RandomNumberGenerator.new()
	for number in 50:
		rng.seed = number
		var drawn := FuelRules.draw_spots(8, rng)
		assert_eq(drawn.size(), FuelRules.CANS)
		var seen := {}
		for spot in drawn:
			assert_between(spot, 0, 7)
			seen[spot] = true
		assert_eq(seen.size(), FuelRules.CANS, "no place twice")


func test_the_places_change_between_matches() -> void:
	var rng := RandomNumberGenerator.new()
	var seen := {}
	for number in 50:
		rng.seed = number
		seen[FuelRules.draw_spots(8, rng)] = true
	assert_gt(seen.size(), 10)


func test_with_few_places_it_draws_what_there_is() -> void:
	assert_eq(FuelRules.draw_spots(2, RandomNumberGenerator.new()).size(), 2)


func test_full_only_with_every_can() -> void:
	assert_false(FuelRules.is_full([FLOOR, FLOOR, FLOOR]))
	assert_false(FuelRules.is_full([POURED, 7, POURED]), "one is still in a hand")
	assert_true(FuelRules.is_full([POURED, POURED, POURED]))
	assert_false(FuelRules.is_full([]), "before the draw")


func test_picks_the_closest_can_on_the_floor() -> void:
	var places: PackedVector3Array = [Vector3(1.2, 0, 0), Vector3(0, 0, 0.5), Vector3(9, 0, 0)]
	assert_eq(FuelRules.closest([FLOOR, FLOOR, FLOOR], places, Vector3.ZERO), 1)
	assert_eq(FuelRules.closest([FLOOR, 7, FLOOR], places, Vector3.ZERO), 0, "1 is in a hand")
	assert_eq(FuelRules.closest([POURED, POURED, FLOOR], places, Vector3.ZERO), -1, "too far")


func test_the_server_reaches_a_little_farther() -> void:
	var places: PackedVector3Array = [Vector3(1.8, 0, 0)]
	assert_eq(FuelRules.closest([FLOOR], places, Vector3.ZERO), -1)
	assert_eq(FuelRules.closest([FLOOR], places, Vector3.ZERO, 0.5), 0)


func test_pouring_starts_over_when_she_stops() -> void:
	var progress := FuelRules.pour_progress(0.0, true, 1.0)
	assert_eq(progress, 1.0)
	assert_eq(FuelRules.pour_progress(progress, true, 9.0), FuelRules.POUR_TIME)
	assert_eq(FuelRules.pour_progress(progress, false, 0.1), 0.0)


func test_the_text_by_the_generator() -> void:
	assert_eq(
		FuelRules.generator_text([POURED, FLOOR, 7]), "Gerador sem combustível · 1 de 3 galões"
	)
	assert_eq(FuelRules.generator_text([POURED, POURED, POURED]), "Gerador ligado")
