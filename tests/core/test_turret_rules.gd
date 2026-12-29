extends GutTest
## Tests for the turret of the Dev, in game/core/turret_rules.gd (RF-80, E25-A, N326-A, N327-A,
## N330-A).


func test_only_the_dev_builds_it() -> void:
	assert_true(TurretRules.can_build(ClassRules.Class.DEV))
	for other: int in [ClassRules.Class.SUPPORT, ClassRules.Class.INFRA, ClassRules.Class.SALES]:
		assert_false(TurretRules.can_build(other))


func test_the_icon_is_dark_during_the_wait() -> void:
	assert_eq(TurretRules.shade(60.0), 1.0)
	assert_eq(TurretRules.shade(30.0), 0.5)
	assert_eq(TurretRules.shade(0.0), 0.0)


func test_the_nearest_comes_first_and_the_far_ones_are_out() -> void:
	var points: Array[Vector3] = [Vector3(9, 0, 0), Vector3(0, 0, 15.1), Vector3(0, 0, -3)]
	assert_eq(TurretRules.nearest_first(Vector3.ZERO, points), [2, 0] as Array[int])
	assert_eq(TurretRules.nearest_first(Vector3(100, 0, 0), points), [] as Array[int])


func test_it_looks_along_the_way() -> void:
	for way: Vector3 in [Vector3(3, 0, -4), Vector3(-2, 1, 5), Vector3(0, -1, -6)]:
		var aim := TurretRules.aim_along(way)
		var front := Basis.from_euler(Vector3(aim.x, aim.y, 0)) * Vector3.FORWARD
		assert_almost_eq(front, way.normalized(), Vector3.ONE * 0.001)


func test_it_turns_by_the_shorter_side() -> void:
	var aim := TurretRules.turned(Vector2(0, 3.0), Vector2(0, -3.0), 0.01)
	assert_almost_eq(aim.y, 3.07, 0.001)
	aim = TurretRules.turned(Vector2.ZERO, Vector2(0.2, 1.0), 1.0)
	assert_almost_eq(aim, Vector2(0.2, 1.0), Vector2.ONE * 0.001)


func test_it_shoots_only_when_aimed() -> void:
	assert_true(TurretRules.is_aimed(Vector2(0, PI - 0.05), Vector2(0, -PI + 0.05)))
	assert_false(TurretRules.is_aimed(Vector2.ZERO, Vector2(0, 0.3)))
	assert_false(TurretRules.is_aimed(Vector2.ZERO, Vector2(0.3, 0)))
