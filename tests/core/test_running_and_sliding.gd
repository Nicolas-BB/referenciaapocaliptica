extends GutTest
## Tests for running, crouching, the slide and the air after a slide jump,
## in game/core/movement.gd (M1-Ok, Q1-B, Q4-Ok, Q5-B, Q6-Ok, Q10-A).

const FRAME := 1.0 / 60.0
const FORWARD := Vector2(0.0, -1.0)


func _slide_frames(start: float, slope_push: float, frames: int) -> float:
	var speed := start
	for i in frames:
		speed = Movement.slide_speed(speed, slope_push, FRAME)
	return speed


func _slide_duration(slope_push: float) -> float:
	var speed := Movement.SLIDE_START_SPEED
	var frames := 0
	while not Movement.slide_finished(speed) and frames < 600:
		speed = Movement.slide_speed(speed, slope_push, FRAME)
		frames += 1
	return frames * FRAME


# Running and crouching (Q1-B, M1-Ok)


func test_runs_forward_and_on_forward_diagonals() -> void:
	assert_true(Movement.can_sprint(Vector2(0.0, -1.0)), "forward")
	assert_true(Movement.can_sprint(Vector2(0.707, -0.707)), "forward diagonal")


func test_does_not_run_sideways_or_backwards() -> void:
	assert_false(Movement.can_sprint(Vector2(1.0, 0.0)), "sideways")
	assert_false(Movement.can_sprint(Vector2(0.0, 1.0)), "backwards")
	assert_false(Movement.can_sprint(Vector2(-0.707, 0.707)), "backward diagonal")
	assert_false(Movement.can_sprint(Vector2.ZERO), "standing still")


func test_top_speeds() -> void:
	assert_eq(Movement.top_speed(false, false), 5.0, "walking")
	assert_eq(Movement.top_speed(true, false), 8.0, "running")
	assert_eq(Movement.top_speed(false, true), 2.5, "crouched")
	assert_eq(Movement.top_speed(true, true), 2.5, "crouched wins over running")


# Slide (Q4-Ok, Q5-B, Q10-A)


func test_slide_starts_when_running_on_the_floor() -> void:
	assert_true(Movement.can_start_slide(true, true, 8.0, 10.0))


func test_no_slide_in_the_air_walking_slow_or_too_soon() -> void:
	assert_false(Movement.can_start_slide(false, true, 8.0, 10.0), "in the air")
	assert_false(Movement.can_start_slide(true, false, 8.0, 10.0), "not holding run")
	assert_false(Movement.can_start_slide(true, true, 5.0, 10.0), "not faster than walking")
	assert_false(Movement.can_start_slide(true, true, 8.0, 0.4), "before the 0.5 s cooldown")
	assert_true(Movement.can_start_slide(true, true, 8.0, 0.5), "right after the cooldown")


func test_flat_slide_slows_down_in_a_straight_line() -> void:
	assert_almost_eq(_slide_frames(11.0, 0.0, 24), 6.75, 0.001)  # halfway: 0.4 s


func test_flat_slide_lasts_0_8_seconds() -> void:
	assert_almost_eq(_slide_duration(0.0), 0.8, FRAME)


func test_slope_push_is_zero_on_flat_ground() -> void:
	assert_almost_eq(Movement.slope_acceleration(Vector3.UP, Vector3.FORWARD), 0.0, 0.001)


func test_slope_pushes_going_down_and_brakes_going_up() -> void:
	# An 8° slope going down to -z: its floor normal leans towards -z.
	var normal := Vector3.UP.rotated(Vector3.RIGHT, deg_to_rad(-8.0))
	var down := Movement.slope_acceleration(normal, Vector3.FORWARD)
	var up := Movement.slope_acceleration(normal, Vector3.BACK)
	assert_almost_eq(down, 20.0 * sin(deg_to_rad(8.0)), 0.001)
	assert_almost_eq(up, -down, 0.001)


func test_slide_lasts_longer_going_down_the_map_slopes() -> void:
	var slope_8 := 20.0 * sin(deg_to_rad(8.0))
	var slope_20 := 20.0 * sin(deg_to_rad(20.0))
	assert_almost_eq(_slide_duration(slope_8), 1.08, 0.03, "the 8° slope: ~1.1 s")
	assert_almost_eq(_slide_duration(slope_20), 2.25, 0.03, "the 20° ramp: ~2.2 s")
	assert_almost_eq(_slide_duration(-slope_8), 0.63, 0.03, "going up the 8° slope: ~0.6 s")


func test_steep_descent_speeds_up_to_16_m_s_at_most() -> void:
	var slope_40 := 20.0 * sin(deg_to_rad(40.0))
	assert_gt(_slide_frames(11.0, slope_40, 6), 11.0, "gains speed")
	assert_eq(_slide_frames(11.0, slope_40, 600), 16.0, "never past 16 m/s")


# The air after a slide jump (Q6-Ok)


func test_air_steering_keeps_a_speed_above_running() -> void:
	var velocity := FORWARD * 11.0
	var right := Vector2(1.0, 0.0)
	for i in 30:
		velocity = Movement.horizontal_velocity(velocity, right, Movement.RUN_SPEED, false, FRAME)
	assert_almost_eq(velocity.length(), 11.0, 0.001, "same speed")
	assert_gt(velocity.x, 0.0, "but turning to the right")


func test_air_keys_do_not_brake_a_slide_jump() -> void:
	var velocity := FORWARD * 11.0
	for i in 30:
		velocity = Movement.horizontal_velocity(
			velocity, -FORWARD, Movement.RUN_SPEED, false, FRAME
		)
	assert_almost_eq(velocity.length(), 11.0, 0.001)


func test_landing_from_a_slide_jump_goes_back_to_running_speed() -> void:
	var velocity := FORWARD * 11.0
	for i in 6:
		velocity = Movement.horizontal_velocity(velocity, FORWARD, Movement.RUN_SPEED, true, FRAME)
	assert_almost_eq(velocity.length(), Movement.RUN_SPEED, 0.001)
