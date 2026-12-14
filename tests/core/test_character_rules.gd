extends GutTest
## Tests for the body rules in game/core/character_rules.gd (N59-B, N61-Ok, N62-A, N63-C,
## N65-A, X70-Ok, X70b-A).

const CLIP := CharacterRules.Clip


func _clip(forward: float, side := 0.0, crouched := false) -> CharacterRules.Clip:
	return CharacterRules.clip(false, false, 0.0, crouched, forward, side)


func test_stands_when_still() -> void:
	assert_eq(_clip(0.0), CLIP.IDLE)
	assert_eq(_clip(0.3, 0.2), CLIP.IDLE)


func test_walks_forward() -> void:
	assert_eq(_clip(Movement.WALK_SPEED), CLIP.WALK)


func test_runs_only_fast_and_forward() -> void:
	assert_eq(_clip(Movement.RUN_SPEED), CLIP.RUN)
	assert_eq(_clip(Movement.RUN_SPEED * 0.3, Movement.RUN_SPEED), CLIP.WALK)


func test_walks_back() -> void:
	assert_eq(_clip(-Movement.WALK_SPEED), CLIP.WALK_BACK)


func test_straight_to_a_side_uses_the_forward_walk() -> void:
	assert_eq(_clip(0.0, Movement.WALK_SPEED), CLIP.WALK)
	assert_eq(_clip(0.0, -Movement.WALK_SPEED), CLIP.WALK)


func test_the_diagonals_follow_forward_or_back() -> void:
	var diagonal := Movement.WALK_SPEED * 0.7
	assert_eq(_clip(diagonal, diagonal), CLIP.WALK)
	assert_eq(_clip(-diagonal, diagonal), CLIP.WALK_BACK)


func test_crouches_still_and_walking() -> void:
	assert_eq(_clip(0.0, 0.0, true), CLIP.CROUCH_IDLE)
	assert_eq(_clip(Movement.CROUCH_SPEED, 0.0, true), CLIP.CROUCH_WALK)
	assert_eq(_clip(-Movement.CROUCH_SPEED, 0.0, true), CLIP.CROUCH_WALK)


func test_jumps_in_the_air_and_to_the_end_of_the_jump() -> void:
	assert_eq(CharacterRules.clip(false, true, 0.0, false, 5.0, 0.0), CLIP.JUMP)
	assert_eq(CharacterRules.clip(false, false, 0.2, false, 0.0, 0.0), CLIP.JUMP)


func test_down_comes_before_everything() -> void:
	assert_eq(CharacterRules.clip(true, true, 0.5, true, 5.0, 0.0), CLIP.DOWN)


func test_a_jump_from_the_floor_is_in_the_air() -> void:
	var take_off := Movement.jump_velocity(Movement.JUMP_HEIGHT, Movement.GRAVITY)
	assert_gt(take_off, CharacterRules.AIR_SPEED)
	assert_almost_eq(CharacterRules.JUMP_TIME, 2.0 * take_off / Movement.GRAVITY, 0.001)


func test_walking_up_a_steep_slope_is_not_in_the_air() -> void:
	var climb := Movement.WALK_SPEED * sin(deg_to_rad(45.0))
	assert_lt(climb, CharacterRules.AIR_SPEED)


func test_clips_speed_up_to_the_pace_of_the_game() -> void:
	assert_almost_eq(CharacterRules.play_speed(2.5, 1.1), 2.5 / 1.1, 0.001)


func test_clips_speed_up_at_most_2_5_times() -> void:
	assert_eq(CharacterRules.play_speed(Movement.WALK_SPEED, 1.31), CharacterRules.MAX_PLAY_SPEED)


func test_clips_slow_down_at_most_to_half() -> void:
	assert_eq(CharacterRules.play_speed(0.1, 1.31), CharacterRules.MIN_PLAY_SPEED)


func test_the_average_reaches_a_steady_walk() -> void:
	var average := Vector3.ZERO
	for frame in 60:  # 1 s at 60 frames per second
		average = CharacterRules.average(average, Vector3(0, 0, -5), 1.0 / 60.0)
	assert_almost_eq(average, Vector3(0, 0, -5), Vector3.ONE * 0.05)


func test_a_real_jump_averaged_reaches_the_air() -> void:
	var take_off := Movement.jump_velocity(Movement.JUMP_HEIGHT, Movement.GRAVITY)
	var average := Vector3.ZERO
	var highest := 0.0
	for frame in 20:  # the first third of a second of the jump, at 60 frames per second
		var going_up := take_off - Movement.GRAVITY * frame / 60.0
		average = CharacterRules.average(average, Vector3(0, going_up, 0), 1.0 / 60.0)
		highest = maxf(highest, average.y)
	assert_gt(highest, CharacterRules.AIR_SPEED)


func test_only_the_rise_of_the_hips_comes_off_the_jump() -> void:
	var rise := CharacterRules.clip_rise(Vector3(0, 1.3, 1.0), Vector3(0, 0.9, 0), Vector3.UP)
	assert_almost_eq(rise, Vector3(0, 0.4, 0), Vector3.ONE * 0.0001)


func test_no_drift_comes_off_at_the_start_of_a_clip() -> void:
	var drift := CharacterRules.clip_drift(Vector3(0, 0, 1.75), Vector3.UP, 0.0, 0.0, 1.13)
	assert_almost_eq(drift, Vector3.ZERO, Vector3.ONE * 0.0001)


func test_all_the_drift_comes_off_at_the_end_of_a_clip() -> void:
	var drift := CharacterRules.clip_drift(Vector3(0, -0.02, 1.75), Vector3.UP, 1.13, 0.0, 1.13)
	assert_almost_eq(drift, Vector3(0, 0, 1.75), Vector3.ONE * 0.0001)
