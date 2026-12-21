extends GutTest
## Tests for the barricade rules in game/core/barricade_rules.gd (W10-A, Z30-A, X15-A).


func test_a_window_is_wider_than_a_hole() -> void:
	assert_eq(BarricadeRules.width(BarricadeRules.Kind.WINDOW), 1.6)
	assert_eq(BarricadeRules.width(BarricadeRules.Kind.HOLE), 1.4)


func test_a_broken_glass_is_like_a_window_with_wider_boards() -> void:
	var glass := BarricadeRules.Kind.GLASS
	var window := BarricadeRules.Kind.WINDOW
	assert_eq(BarricadeRules.width(glass), BarricadeRules.width(window))
	assert_gt(BarricadeRules.board_width(glass), BarricadeRules.width(glass))
	assert_eq(BarricadeRules.board_width(window), BarricadeRules.width(window))


func test_both_let_a_zombie_through() -> void:
	# The zombie is a capsule of 0.35 m of radius and 1.8 m of height.
	assert_gt(BarricadeRules.width(BarricadeRules.Kind.HOLE), 0.7)
	assert_gt(BarricadeRules.HEIGHT, 1.8)


func test_a_zombie_appears_in_the_yard_3_m_out_of_the_wall() -> void:
	# The inner face of the wall is at z = 0, and the outer face at z = -1.
	assert_eq(BarricadeRules.SPAWN_POINT.z + 1.0, -3.0)


func test_the_way_in_goes_from_outside_to_inside() -> void:
	assert_lt(BarricadeRules.SPAWN_POINT.z, BarricadeRules.OUTSIDE_POINT.z)
	assert_lt(BarricadeRules.OUTSIDE_POINT.z, -1.0)  # in front of the outer face
	assert_gt(BarricadeRules.INSIDE_POINT.z, 0.0)  # past the inner face


func test_a_zombie_arrives_within_30_cm() -> void:
	var point := Vector3(6, 0, -21.5)
	assert_true(BarricadeRules.arrived(Vector3(6, 0, -21.3), point))
	assert_true(BarricadeRules.arrived(Vector3(6.2, 0, -21.5), point))
	assert_false(BarricadeRules.arrived(Vector3(6, 0, -21.1), point))


func test_the_height_does_not_count_to_arrive() -> void:
	assert_true(BarricadeRules.arrived(Vector3(6, 0.9, -21.5), Vector3(6, 0, -21.5)))


func test_a_barricade_has_5_boards() -> void:
	assert_eq(BarricadeRules.BOARDS, 5)


func test_a_zombie_tears_within_1_5_m_of_the_front_of_the_opening() -> void:
	var front := Vector3(6, 0, -21.5)
	assert_true(BarricadeRules.can_tear(Vector3(6, 0, -21.8), front))  # the first, 0.3 m short
	assert_true(BarricadeRules.can_tear(Vector3(6, 0, -22.5), front))  # the second, behind it
	assert_false(BarricadeRules.can_tear(Vector3(6, 0, -23.2), front))


func test_rebuilding_is_from_the_inside_within_1_5_m() -> void:
	assert_true(BarricadeRules.can_rebuild(Vector3(0, 0, 1)))
	assert_true(BarricadeRules.can_rebuild(Vector3(0.5, 0, 1.3)))
	assert_false(BarricadeRules.can_rebuild(Vector3(0, 0, 1.6)))  # too far
	assert_false(BarricadeRules.can_rebuild(Vector3(0, 0, -1)))  # outside


func test_rebuilding_pays_10_a_board_up_to_100_a_wave() -> void:
	assert_eq(BarricadeRules.pay(0), 10)
	assert_eq(BarricadeRules.pay(90), 10)
	assert_eq(BarricadeRules.pay(95), 5)
	assert_eq(BarricadeRules.pay(100), 0)


func test_the_text_shows_the_boards() -> void:
	assert_eq(
		BarricadeRules.prompt("E", 2), PackedStringArray(["E", "Segure para reconstruir · 2/5"])
	)
