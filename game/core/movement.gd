class_name Movement
extends RefCounted
## Pure movement rules for the player, with no scene or engine state, so GUT can test them.
## Values from the M1 rounds (M1-Ok, P1-Ok, Q-codes): "proposto", tuned by playing.

const WALK_SPEED := 6.0  # m/s (N229-A)
const RUN_SPEED := 9.0  # m/s, only forward (Q1-B, N229-A)
const CROUCH_SPEED := 2.5  # m/s
const GRAVITY := 20.0  # m/s², twice the real one for a snappier jump
const JUMP_HEIGHT := 1.1  # m
const TIME_TO_TOP_SPEED := 0.1  # s to reach full speed, and to stop, on the floor
const AIR_CONTROL := 0.3  # share of the floor acceleration available in the air

const SLIDE_START_SPEED := 11.0  # m/s
const SLIDE_END_SPEED := 2.5  # m/s: the slide ends here, crouched
const SLIDE_FLAT_TIME := 0.8  # s from start to end on flat ground
## Constant brake of the slide (Q10-A): 11 → 2.5 m/s in 0.8 s on flat ground.
const SLIDE_BRAKE := (SLIDE_START_SPEED - SLIDE_END_SPEED) / SLIDE_FLAT_TIME
const SLIDE_MAX_SPEED := 16.0  # m/s, even on long steep descents (Q10-A)
const SLIDE_COOLDOWN := 0.5  # s after a slide ends before the next one

const STAND_HEIGHT := 1.8  # m, the capsule
const CROUCH_HEIGHT := 1.2  # m, the capsule while crouched or sliding (Q2-Ok)
const STAND_CAMERA_HEIGHT := 1.6  # m
const CROUCH_CAMERA_HEIGHT := 1.0  # m
const CROUCH_CAMERA_TIME := 0.1  # s for the camera to go down or up (Q2-Ok)

const FOV := 75.0  # degrees, vertical: the default, each PC picks its own (K20-A)
const FAST_FOV_GAIN := 5.0  # degrees more, running forward on the floor or sliding (Q8-B, Q11-Ok)
const FOV_CHANGE_TIME := 0.2  # s

const MOUSE_SENSITIVITY_DEG := 0.1  # degrees turned per pixel of mouse motion
const MAX_PITCH_DEG := 89.0  # how far the camera looks up or down


## Upward speed that makes a jump peak at [param height] under [param gravity].
static func jump_velocity(height: float, gravity: float) -> float:
	return sqrt(2.0 * gravity * height)


## Running only works when the keys point forward, diagonals included (Q1-B).
## [param keys] is the movement input: x to the right, y backwards.
static func can_sprint(keys: Vector2) -> bool:
	return keys.y < 0.0


## The speed the player moves towards on the floor.
static func top_speed(sprinting: bool, crouched: bool) -> float:
	if crouched:
		return CROUCH_SPEED
	if sprinting:
		return RUN_SPEED
	return WALK_SPEED


## New horizontal velocity (x, z) after [param delta] seconds.
## [param wish_direction] is where the keys point, already turned to where the player looks.
## In the air the keys only steer: they never brake a speed above [param top_speed] (Q6-Ok).
static func horizontal_velocity(
	current: Vector2, wish_direction: Vector2, top_speed: float, on_floor: bool, delta: float
) -> Vector2:
	if not on_floor and wish_direction.is_zero_approx():
		return current  # no friction in the air: the player keeps the momentum
	var acceleration := top_speed / TIME_TO_TOP_SPEED
	if on_floor:
		var target := wish_direction.limit_length(1.0) * top_speed
		return current.move_toward(target, acceleration * delta)
	var kept_speed := current.length()
	var air_target := wish_direction.limit_length(1.0) * maxf(top_speed, kept_speed)
	var steered := current.move_toward(air_target, acceleration * AIR_CONTROL * delta)
	if kept_speed > top_speed:
		return steered.normalized() * kept_speed
	return steered


## A slide starts on the floor, holding run, faster than walking, after the cooldown (Q4-Ok).
static func can_start_slide(
	on_floor: bool, sprint_held: bool, speed: float, time_since_last_slide: float
) -> bool:
	return (
		on_floor and sprint_held and speed > WALK_SPEED and time_since_last_slide >= SLIDE_COOLDOWN
	)


## How much the slope pushes a slide going in [param direction] (horizontal, length 1):
## positive going down, negative going up, zero on flat ground (Q5-B, Q10-A).
static func slope_acceleration(floor_normal: Vector3, direction: Vector3) -> float:
	return GRAVITY * floor_normal.dot(direction)


## New slide speed after [param delta] seconds: the brake, plus the slope push.
static func slide_speed(current: float, slope_push: float, delta: float) -> float:
	return minf(current + (slope_push - SLIDE_BRAKE) * delta, SLIDE_MAX_SPEED)


## The slide ends when it slows down to the crouched speed.
static func slide_finished(speed: float) -> bool:
	return speed <= SLIDE_END_SPEED


## New (yaw, pitch) in radians after the mouse moved [param mouse_motion] pixels.
## Mouse right turns right; mouse up looks up, never past [constant MAX_PITCH_DEG].
static func look_angles(current: Vector2, mouse_motion: Vector2) -> Vector2:
	var turn := deg_to_rad(MOUSE_SENSITIVITY_DEG)
	var max_pitch := deg_to_rad(MAX_PITCH_DEG)
	var yaw := wrapf(current.x - mouse_motion.x * turn, -PI, PI)
	var pitch := clampf(current.y - mouse_motion.y * turn, -max_pitch, max_pitch)
	return Vector2(yaw, pitch)
