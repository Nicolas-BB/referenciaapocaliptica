extends GutTest
## Tests for the movement rules in game/core/movement.gd (M1-Ok, P1-Ok).

const FRAME := 1.0 / 60.0
const FORWARD := Vector2(0.0, -1.0)


func _run_frames(start: Vector2, wish: Vector2, on_floor: bool, frames: int) -> Vector2:
	var velocity := start
	for i in frames:
		velocity = Movement.horizontal_velocity(
			velocity, wish, Movement.WALK_SPEED, on_floor, FRAME
		)
	return velocity


func test_jump_peaks_at_the_chosen_height() -> void:
	var speed := Movement.jump_velocity(Movement.JUMP_HEIGHT, Movement.GRAVITY)
	# Highest point of a jump thrown up at `speed`: speed² / (2 × gravity).
	var peak := speed * speed / (2.0 * Movement.GRAVITY)
	assert_almost_eq(peak, Movement.JUMP_HEIGHT, 0.001)


func test_jump_speed_with_the_m1_values() -> void:
	assert_almost_eq(Movement.jump_velocity(1.1, 20.0), 6.633, 0.001)


func test_reaches_walk_speed_in_a_tenth_of_a_second_on_the_floor() -> void:
	var halfway := _run_frames(Vector2.ZERO, FORWARD, true, 3)
	var after := _run_frames(Vector2.ZERO, FORWARD, true, 6)
	assert_almost_eq(halfway.length(), Movement.WALK_SPEED / 2.0, 0.001)
	assert_almost_eq(after.length(), Movement.WALK_SPEED, 0.001)


func test_never_goes_past_walk_speed() -> void:
	var velocity := _run_frames(Vector2.ZERO, FORWARD, true, 60)
	assert_almost_eq(velocity.length(), Movement.WALK_SPEED, 0.001)


func test_diagonal_is_not_faster() -> void:
	var velocity := _run_frames(Vector2.ZERO, Vector2(1.0, -1.0), true, 60)
	assert_almost_eq(velocity.length(), Movement.WALK_SPEED, 0.001)


func test_stops_in_a_tenth_of_a_second_on_the_floor() -> void:
	var velocity := _run_frames(FORWARD * Movement.WALK_SPEED, Vector2.ZERO, true, 6)
	assert_almost_eq(velocity.length(), 0.0, 0.001)


func test_keeps_the_momentum_in_the_air_without_keys() -> void:
	var start := FORWARD * Movement.WALK_SPEED
	var velocity := _run_frames(start, Vector2.ZERO, false, 30)
	assert_eq(velocity, start)


func test_air_control_is_thirty_percent_of_the_floor() -> void:
	var on_floor := _run_frames(Vector2.ZERO, FORWARD, true, 3)
	var in_air := _run_frames(Vector2.ZERO, FORWARD, false, 3)
	assert_almost_eq(in_air.length(), on_floor.length() * Movement.AIR_CONTROL, 0.001)


func test_900_pixels_to_the_right_turn_90_degrees_right() -> void:
	var look := Movement.look_angles(Vector2.ZERO, Vector2(900.0, 0.0))
	assert_almost_eq(rad_to_deg(look.x), -90.0, 0.001)
	assert_almost_eq(look.y, 0.0, 0.001)


func test_mouse_up_looks_up() -> void:
	var look := Movement.look_angles(Vector2.ZERO, Vector2(0.0, -100.0))
	assert_almost_eq(rad_to_deg(look.y), 10.0, 0.001)


func test_never_looks_past_89_degrees() -> void:
	var up := Movement.look_angles(Vector2.ZERO, Vector2(0.0, -5000.0))
	var down := Movement.look_angles(Vector2.ZERO, Vector2(0.0, 5000.0))
	assert_almost_eq(rad_to_deg(up.y), 89.0, 0.001)
	assert_almost_eq(rad_to_deg(down.y), -89.0, 0.001)
