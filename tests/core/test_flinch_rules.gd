extends GutTest
## Tests for the reaction of a zombie to a hit in game/core/flinch_rules.gd (RF-58, N112-A,
## N128-A, N129-A).


func test_the_swing_goes_to_15_degrees_in_0_05_s() -> void:
	assert_almost_eq(FlinchRules.angle_at(0.0), 0.0, 0.001)
	assert_almost_eq(rad_to_deg(FlinchRules.angle_at(0.025)), 7.5, 0.01)
	assert_almost_eq(rad_to_deg(FlinchRules.angle_at(0.05)), 15.0, 0.01)


func test_the_swing_is_back_after_0_25_s() -> void:
	assert_almost_eq(rad_to_deg(FlinchRules.angle_at(0.15)), 7.5, 0.01, "halfway back")
	assert_almost_eq(FlinchRules.angle_at(0.25), 0.0, 0.001)
	assert_almost_eq(FlinchRules.angle_at(1.0), 0.0, 0.001)


func test_the_end_of_the_part_goes_the_way_of_the_shot() -> void:
	# The body goes up from the hips, a leg goes down from them: both ends go with the shot.
	for along: Vector3 in [Vector3.UP, Vector3.DOWN, Vector3.RIGHT]:
		var turn := FlinchRules.axis(along, Vector3.FORWARD)
		var moved := along.rotated(turn, FlinchRules.ANGLE)
		assert_gt(moved.dot(Vector3.FORWARD), 0.2)


func test_an_arm_that_points_at_the_shooter_goes_up() -> void:
	var turn := FlinchRules.axis(Vector3.BACK, Vector3.FORWARD)
	assert_gt(Vector3.BACK.rotated(turn, FlinchRules.ANGLE).y, 0.2)


func test_the_axis_is_always_valid() -> void:
	assert_almost_eq(FlinchRules.axis(Vector3.UP, Vector3.DOWN).length(), 1.0, 0.001)
	assert_almost_eq(FlinchRules.axis(Vector3.ZERO, Vector3.FORWARD).length(), 1.0, 0.001)


func test_many_hits_add_up_to_30_degrees() -> void:
	var one := Vector3.RIGHT * FlinchRules.ANGLE
	assert_almost_eq(rad_to_deg(FlinchRules.added([one]).length()), 15.0, 0.01)
	assert_almost_eq(rad_to_deg(FlinchRules.added([one, one, one]).length()), 30.0, 0.01)


func test_hits_from_opposite_sides_cancel_out() -> void:
	var one := Vector3.RIGHT * FlinchRules.ANGLE
	assert_almost_eq(FlinchRules.added([one, -one]).length(), 0.0, 0.001)


func test_the_limb_is_the_one_the_line_passes_the_closest_to() -> void:
	# A body in the middle and an arm to the right, reaching forward to the shooter.
	var starts := PackedVector3Array([Vector3(0, 1, 0), Vector3(0.2, 1.3, 0)])
	var ends := PackedVector3Array([Vector3(0, 1.4, 0), Vector3(0.2, 1.3, 0.5)])
	var thickness := PackedFloat32Array([0.15, 0.06])
	var middle := FlinchRules.closest_limb(
		Vector3(0, 1.3, 5), Vector3(0, 1.3, -5), starts, ends, thickness
	)
	var side := FlinchRules.closest_limb(
		Vector3(0.22, 1.3, 5), Vector3(0.22, 1.3, -5), starts, ends, thickness
	)
	assert_eq(middle, 0)
	assert_eq(side, 1)
