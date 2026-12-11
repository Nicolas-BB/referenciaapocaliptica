class_name Movement
extends RefCounted
## Pure movement rules for the player, with no scene or engine state, so GUT can test them.
## Values from the M1 rounds (M1-Ok, P1-Ok): "proposto", tuned by playing.

const WALK_SPEED := 5.0  # m/s
const GRAVITY := 20.0  # m/s², twice the real one for a snappier jump
const JUMP_HEIGHT := 1.1  # m
const TIME_TO_TOP_SPEED := 0.1  # s to reach full speed, and to stop, on the floor
const AIR_CONTROL := 0.3  # share of the floor acceleration available in the air
const MOUSE_SENSITIVITY_DEG := 0.1  # degrees turned per pixel of mouse motion
const MAX_PITCH_DEG := 89.0  # how far the camera looks up or down


## Upward speed that makes a jump peak at [param height] under [param gravity].
static func jump_velocity(height: float, gravity: float) -> float:
	return sqrt(2.0 * gravity * height)


## New horizontal velocity (x, z) after [param delta] seconds.
## [param wish_direction] is where the keys point, already turned to where the player looks.
static func horizontal_velocity(
	current: Vector2, wish_direction: Vector2, top_speed: float, on_floor: bool, delta: float
) -> Vector2:
	if not on_floor and wish_direction.is_zero_approx():
		return current  # no friction in the air: the player keeps the momentum
	var target := wish_direction.limit_length(1.0) * top_speed
	var acceleration := top_speed / TIME_TO_TOP_SPEED
	if not on_floor:
		acceleration *= AIR_CONTROL
	return current.move_toward(target, acceleration * delta)


## New (yaw, pitch) in radians after the mouse moved [param mouse_motion] pixels.
## Mouse right turns right; mouse up looks up, never past [constant MAX_PITCH_DEG].
static func look_angles(current: Vector2, mouse_motion: Vector2) -> Vector2:
	var turn := deg_to_rad(MOUSE_SENSITIVITY_DEG)
	var max_pitch := deg_to_rad(MAX_PITCH_DEG)
	var yaw := wrapf(current.x - mouse_motion.x * turn, -PI, PI)
	var pitch := clampf(current.y - mouse_motion.y * turn, -max_pitch, max_pitch)
	return Vector2(yaw, pitch)
