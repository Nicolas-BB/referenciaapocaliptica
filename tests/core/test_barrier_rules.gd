extends GutTest
## Tests for the barrier of the Infra, in game/core/barrier_rules.gd (RF-80, E25-A, N321-A to
## N325-A, H71-A).


func test_only_the_infra_builds_it() -> void:
	assert_true(BarrierRules.can_build(ClassRules.Class.INFRA))
	for other: int in [ClassRules.Class.SUPPORT, ClassRules.Class.DEV, ClassRules.Class.SALES]:
		assert_false(BarrierRules.can_build(other))


func test_it_goes_2_m_in_front() -> void:
	assert_almost_eq(BarrierRules.spot(Vector3.ZERO, 0.0), Vector3(0, 0, -2), Vector3.ONE * 0.001)
	var left := BarrierRules.spot(Vector3(1, 0, 1), PI / 2.0)
	assert_almost_eq(left, Vector3(-1, 0, 1), Vector3.ONE * 0.001)


func test_the_server_refuses_one_far_away() -> void:
	assert_true(BarrierRules.in_range(Vector3.ZERO, Vector3(0, 0, -3.4)))
	assert_false(BarrierRules.in_range(Vector3.ZERO, Vector3(0, 0, -3.6)))


func test_a_way_through_it_crosses() -> void:
	assert_true(BarrierRules.crosses(Vector3(0, 0, -1), Vector3(0, 0, 1)))
	assert_true(BarrierRules.crosses(Vector3(-0.9, 0, 1), Vector3(-0.9, 0, 0.1)))
	assert_true(BarrierRules.crosses(Vector3(-3, 0, 0), Vector3(3, 0, 0)))


func test_a_way_around_it_does_not_cross() -> void:
	assert_false(BarrierRules.crosses(Vector3(1.5, 0, -1), Vector3(1.5, 0, 1)))
	assert_false(BarrierRules.crosses(Vector3(0, 0, 2), Vector3(0, 0, 1)))
	assert_false(BarrierRules.crosses(Vector3(-2, 0, 1), Vector3(2, 0, 1)))


func test_nobody_crosses_it_from_another_floor() -> void:
	assert_false(BarrierRules.crosses(Vector3(0, 4, -1), Vector3(0, 4, 1)))


func test_the_nearest_point_is_on_the_edge() -> void:
	assert_eq(BarrierRules.nearest(Vector3(5, 0, 3)), Vector3(1.0, 0, 0.2))
	assert_eq(BarrierRules.nearest(Vector3(0.5, 0, -3)), Vector3(0.5, 0, -0.2))


func test_it_looks_worse_with_less_life() -> void:
	assert_eq(BarrierRules.damage_share(BarrierRules.HEALTH), 0.0)
	assert_almost_eq(BarrierRules.damage_share(150), 0.5, 0.001)
	assert_eq(BarrierRules.damage_share(0), 1.0)


func test_the_icon_fills_during_the_wait() -> void:
	assert_eq(BarrierRules.shade(BarrierRules.WAIT), 1.0)
	assert_eq(BarrierRules.shade(10.0), 0.25)
	assert_eq(BarrierRules.shade(0.0), 0.0)
