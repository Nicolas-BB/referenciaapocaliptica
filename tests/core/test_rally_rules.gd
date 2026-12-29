extends GutTest
## Tests for the war cry of the Sales, in game/core/rally_rules.gd (RF-80, E25-A, N331-A to N334-A).


func test_only_the_sales_cries() -> void:
	assert_true(RallyRules.can_cry(ClassRules.Class.SALES))
	for other: int in [ClassRules.Class.SUPPORT, ClassRules.Class.DEV, ClassRules.Class.INFRA]:
		assert_false(RallyRules.can_cry(other))


func test_it_reaches_10_m() -> void:
	assert_true(RallyRules.in_range(Vector3.ZERO, Vector3(6, 0, 8)))
	assert_false(RallyRules.in_range(Vector3.ZERO, Vector3(6, 1, 8)))


func test_25_percent_more_damage() -> void:
	assert_eq(RallyRules.damage(100, true), 125)
	assert_eq(RallyRules.damage(25, true), 31)
	assert_eq(RallyRules.damage(100, false), 100)


func test_the_icon_and_the_symbol() -> void:
	assert_eq(RallyRules.shade(45.0), 1.0)
	assert_eq(RallyRules.shade(0.0), 0.0)
	assert_eq(RallyRules.share_left(8.0), 1.0)
	assert_eq(RallyRules.share_left(2.0), 0.25)


func test_the_wave_ends_at_the_range() -> void:
	assert_eq(RallyRules.wave_radius(0.0), 0.0)
	assert_eq(RallyRules.wave_radius(RallyRules.WAVE_TIME), RallyRules.RANGE)
	assert_gt(RallyRules.wave_radius(RallyRules.WAVE_TIME / 2.0), RallyRules.RANGE / 2.0)
