class_name CharacterRules
extends RefCounted
## Pure rules for the 3D bodies of the players (PES-35). Every PC works them out from what
## already reaches it (L16-Ok, N65-A): the position, "crouched" and the state (down).

## What the body of a player shows (N59-B, N61-Ok, N62-A).
enum Clip { IDLE, WALK, WALK_BACK, RUN, CROUCH_IDLE, CROUCH_WALK, JUMP, DOWN }

const MOVING_SPEED := 0.5  # m/s: above it, the body walks; below, it stands
## m/s: above it, going forward, the body runs. Between walking (6) and running (9).
const RUN_SPEED := (Movement.WALK_SPEED + Movement.RUN_SPEED) / 2.0
## m/s up or down: above it, the body is in the air (N65-A). A jump leaves the floor at
## ~6.6 m/s; walking up the steepest slope (45°) at 6 m/s climbs at ~4.2 m/s, so a run up a
## steep ramp may show the jump.
const AIR_SPEED := 4.3
## s in the air of a jump from the floor: the jump clip fits in it.
const JUMP_TIME := 2.0 * sqrt(2.0 * Movement.GRAVITY * Movement.JUMP_HEIGHT) / Movement.GRAVITY
const MAX_PLAY_SPEED := 2.5  # the clips speed up to the pace of the game, at most this (N63-C)
const MIN_PLAY_SPEED := 0.5  # and slow down to at least this, while speeding up or stopping
const SPEED_WINDOW := 0.2  # s: each PC averages the motion it sees over about this
## s: the motion up and down is averaged over less, or a jump would never reach
## [constant AIR_SPEED] (over 0.2 s it peaks at ~2.7 m/s; over 0.05 s, at ~4.5).
const AIR_WINDOW := 0.05


## The clip of a player: down, it lies; then in the air (or until [param jump_left] s of a
## jump are over), it jumps; crouched, it crouches, still or walking; else it stands, walks
## or runs. [param forward] and [param side] are the m/s seen along the facing of the player
## and to its right. Walking straight to a side uses the forward walk; the diagonals use the
## forward or the backward walk (X70-Ok, X70b-A). Only going forward runs.
static func clip(
	down: bool, airborne: bool, jump_left: float, crouched: bool, forward: float, side: float
) -> Clip:
	if down:
		return Clip.DOWN
	if airborne or jump_left > 0.0:
		return Clip.JUMP
	var moving := Vector2(forward, side).length() > MOVING_SPEED
	if crouched:
		return Clip.CROUCH_WALK if moving else Clip.CROUCH_IDLE
	if not moving:
		return Clip.IDLE
	if forward < -MOVING_SPEED:
		return Clip.WALK_BACK
	return Clip.RUN if forward > RUN_SPEED else Clip.WALK


## How fast a moving clip plays (N63-C): at the [param speed] of the player over the
## [param pace] its feet ask for, between [constant MIN_PLAY_SPEED] and
## [constant MAX_PLAY_SPEED]. Past the top, the feet slide a little.
static func play_speed(speed: float, pace: float) -> float:
	return clampf(speed / pace, MIN_PLAY_SPEED, MAX_PLAY_SPEED)


## The motion seen by this PC, averaged over about [constant SPEED_WINDOW] along the floor
## and [constant AIR_WINDOW] up and down: each frame moves [param average] towards
## [param measured]. One late update of the position does not flip the clip.
static func average(average: Vector3, measured: Vector3, delta: float) -> Vector3:
	var along_floor := minf(1.0, delta / SPEED_WINDOW)
	return Vector3(
		lerpf(average.x, measured.x, along_floor),
		lerpf(average.y, measured.y, minf(1.0, delta / AIR_WINDOW)),
		lerpf(average.z, measured.z, along_floor)
	)


## How much of the [param drift] of a clip that carries the body (the hips going away from
## [param start] to [param end]) comes off the hips at [param time]: none at the start, all at
## the end, growing evenly, only along the floor ([param up]). The body walks in place, as
## the zombie (X59-A), and the player moves it.
static func clip_drift(
	drift: Vector3, up: Vector3, time: float, start: float, end: float
) -> Vector3:
	var along_floor := drift - up * drift.dot(up)
	return along_floor * (time - start) / (end - start)


## How much [param hips] went up ([param up]) from where they were at the [param start] of a
## clip. The jump clip lifts the hips (~0.4 m) while the player already goes up by herself:
## this comes off, and only the legs fold.
static func clip_rise(hips: Vector3, start: Vector3, up: Vector3) -> Vector3:
	return up * (hips - start).dot(up)
