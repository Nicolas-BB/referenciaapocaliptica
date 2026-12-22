extends GutTest
## The sway and the tilt of the camera (RF-59, N113-A, N115-A, N133-A to N137-A).

const STILL := Vector2.ZERO

var _sway: CameraSway


func before_each() -> void:
	_sway = CameraSway.new()


func test_the_sway_is_bigger_running_and_smaller_crouched() -> void:
	assert_eq(CameraSway.size_for(Movement.WALK_SPEED, false, false), Vector2(0.01, 0.02))
	assert_eq(CameraSway.size_for(Movement.RUN_SPEED, true, false), Vector2(0.015, 0.03))
	assert_eq(CameraSway.size_for(Movement.CROUCH_SPEED, false, true), Vector2(0.005, 0.01))


func test_there_is_no_sway_when_still() -> void:
	assert_eq(CameraSway.size_for(0.0, false, false), STILL)
	assert_eq(CameraSway.size_for(0.0, true, false), STILL, "run held against a wall")
	assert_eq(CameraSway.size_for(0.1, false, true), STILL)


func test_the_camera_is_lowest_on_each_step_and_highest_between_two() -> void:
	assert_almost_eq(CameraSway.at(0.0, CameraSway.WALK).y, -0.01, 0.0001)
	assert_almost_eq(CameraSway.at(0.5, CameraSway.WALK).y, 0.01, 0.0001)
	assert_almost_eq(CameraSway.at(1.0, CameraSway.WALK).y, -0.01, 0.0001)


func test_each_foot_has_its_side() -> void:
	assert_almost_eq(CameraSway.at(0.5, CameraSway.WALK).x, 0.005, 0.0001)
	assert_almost_eq(CameraSway.at(1.5, CameraSway.WALK).x, -0.005, 0.0001)


func test_the_pair_of_steps_starts_over_with_no_jump() -> void:
	var end := CameraSway.at(2.0, CameraSway.RUN)
	assert_almost_eq(end, CameraSway.at(0.0, CameraSway.RUN), Vector2.ONE * 0.0001)


func test_the_sway_grows_and_fades_in_its_time() -> void:
	_sway.update(0.5, CameraSway.WALK, false, CameraSway.FADE_TIME / 2.0)
	assert_almost_eq(_sway.offset.y, 0.005, 0.0001, "half way")
	_sway.update(0.5, CameraSway.WALK, false, CameraSway.FADE_TIME / 2.0)
	assert_almost_eq(_sway.offset.y, 0.01, 0.0001)
	_sway.update(0.5, STILL, false, CameraSway.FADE_TIME / 2.0)
	assert_almost_eq(_sway.offset.y, 0.005, 0.0001, "half way back")
	_sway.update(0.5, STILL, false, CameraSway.FADE_TIME)
	assert_almost_eq(_sway.offset, STILL, Vector2.ONE * 0.0001)


func test_the_slide_tilts_to_the_left_and_comes_back() -> void:
	_sway.update(0.0, STILL, true, CameraSway.TILT_TIME / 2.0)
	assert_almost_eq(rad_to_deg(_sway.tilt), 3.0, 0.01, "half way")
	_sway.update(0.0, STILL, true, 1.0)
	assert_almost_eq(rad_to_deg(_sway.tilt), 6.0, 0.01)
	_sway.update(0.0, STILL, false, CameraSway.TILT_TIME)
	assert_almost_eq(_sway.tilt, 0.0, 0.0001)


func test_a_reset_is_at_once() -> void:
	_sway.update(0.5, CameraSway.RUN, true, 1.0)
	_sway.reset()
	assert_eq(_sway.offset, STILL)
	assert_eq(_sway.tilt, 0.0)
	_sway.update(0.5, STILL, false, 0.01)
	assert_eq(_sway.offset, STILL, "nothing left to fade")
