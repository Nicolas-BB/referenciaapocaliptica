extends GutTest
## Tests for the rules of the siege by the tower (RF-34, N298-A).

const RADIUS := 15.0


func test_it_only_starts_with_everybody_standing_inside() -> void:
	var inside: Array[Vector3] = [Vector3(2, 0, 1), Vector3(-9, 0, 9)]
	assert_true(SiegeRules.may_start(inside, RADIUS))
	inside.append(Vector3(0, 0, 40))
	assert_false(SiegeRules.may_start(inside, RADIUS))
	var nobody: Array[Vector3] = []
	assert_false(SiegeRules.may_start(nobody, RADIUS))


func test_the_fence_does_not_close_on_somebody() -> void:
	var on_the_fence: Array[Vector3] = [Vector3(RADIUS - 0.1, 0, 0)]
	assert_false(SiegeRules.may_start(on_the_fence, RADIUS))
	assert_true(SiegeRules.is_held(on_the_fence, RADIUS))


func test_it_holds_while_one_is_inside() -> void:
	var standing: Array[Vector3] = [Vector3(0, 0, 90), Vector3(3, 0, 0)]
	assert_true(SiegeRules.is_held(standing, RADIUS))
	standing.pop_back()
	assert_false(SiegeRules.is_held(standing, RADIUS), "only who joined later is left")


func test_the_lightnings_are_far_from_the_limit_of_flashes() -> void:
	assert_eq(SiegeRules.strikes(0.0), 1)
	assert_eq(SiegeRules.strikes(SiegeRules.ENDING_TIME), SiegeRules.STRIKES.size())
	for index in SiegeRules.STRIKES.size() - 1:
		var gap := SiegeRules.STRIKES[index + 1] - SiegeRules.STRIKES[index]
		assert_gt(gap, StormRules.flash_seconds())


func test_the_ghost_stays_until_fabiano_takes_its_place() -> void:
	assert_eq(SiegeRules.GHOST_AT, SiegeRules.STRIKES[-1])
	var leaves := SiegeRules.GHOST_AT + SiegeRules.GHOST_STAYS
	assert_almost_eq(leaves, SiegeRules.ENDING_TIME, 0.01)


func test_each_one_comes_back_in_another_place_looking_at_the_tower() -> void:
	var seen: Array[Vector3] = []
	for slot in 4:
		var place := SiegeRules.comeback(slot)
		assert_true(SiegeRules.is_inside(place.origin, RADIUS))
		assert_gt((-place.basis.z).dot(-place.origin.normalized()), 0.99)
		for other in seen:
			assert_gt(other.distance_to(place.origin), 3.0)
		seen.append(place.origin)
