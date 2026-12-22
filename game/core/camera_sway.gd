class_name CameraSway
extends RefCounted
## How the camera follows the body (RF-59), with no scene, so GUT can test it: a light sway at
## the pace of the steps (N113-A) and a tilt to the left in the slide (N115-A). It only moves
## the camera of the own player and never turns it away from the aim: the sway shifts it and
## the tilt goes around the crosshair.

## m from the lowest to the highest point, and from one side to the other (N113-A, N133-A,
## N134-A): x is the side, y is the height.
const WALK := Vector2(0.01, 0.02)
const RUN := Vector2(0.015, 0.03)
const CROUCH := Vector2(0.005, 0.01)
const FADE_TIME := 0.2  # s for the sway to grow, to fade or to change size (N136-A)

const SLIDE_TILT_DEG := 6.0  # to the left (N115-A)
const TILT_TIME := 0.15  # s to tilt, and to come back (N115-A, N137-A)

## m: where the camera is, from its place with no sway. x to the right, y up.
var offset := Vector2.ZERO
## Radians, to the left.
var tilt := 0.0

var _size := Vector2.ZERO  # the size of the sway right now
var _target := Vector2.ZERO  # the size it is going to
var _fade_speed := 0.0  # m/s, so each change takes FADE_TIME


## The size of the sway of a player on the floor: none when almost still.
static func size_for(speed: float, sprinting: bool, crouched: bool) -> Vector2:
	if speed < CharacterRules.MOVING_SPEED:
		return Vector2.ZERO
	if crouched:
		return CROUCH
	return RUN if sprinting and speed > Movement.WALK_SPEED else WALK


## Where a sway of [param size] is, [param stride] steps into a pair of steps (0 to 2): lowest
## on each step, highest between two, and to one side on each foot.
static func at(stride: float, size: Vector2) -> Vector2:
	return Vector2(sin(PI * stride), -cos(TAU * stride)) * size / 2.0


## One more moment: the sway goes to [param size] little by little, and the tilt follows
## [param sliding].
func update(stride: float, size: Vector2, sliding: bool, delta: float) -> void:
	if size != _target:
		_target = size
		_fade_speed = _size.distance_to(size) / FADE_TIME
	_size = _size.move_toward(_target, _fade_speed * delta)
	offset = at(stride, _size)
	var full_tilt := deg_to_rad(SLIDE_TILT_DEG)
	tilt = move_toward(tilt, full_tilt if sliding else 0.0, full_tilt / TILT_TIME * delta)


## Straight and still at once: when the camera goes back to the head.
func reset() -> void:
	offset = Vector2.ZERO
	tilt = 0.0
	_size = Vector2.ZERO
	_target = Vector2.ZERO
