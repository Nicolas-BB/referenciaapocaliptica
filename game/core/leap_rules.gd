class_name LeapRules
extends RefCounted
## Pure rules for the leap of the werewolf (RF-78): it crouches and growls, and then jumps to where
## its target was, over whatever is low (N339-A, N341-A). Only the server applies them.

enum State { NONE, CROUCH, AIR, LAND }

const NEAR := 4.0  # m from its target: closer, it uses the claws (N339-A)
const FAR := 9.0  # m (N339-A)
const DAMAGE := 40  # to every player near where it lands (N340-A)
const WAIT := 6.0  # s from a landing to the next crouch (N339-A)
const RETRY := 0.25  # s until it looks again, with no way to jump
const PEAK := 1.2  # m over the straight line, half way: over a barrier, and under a ceiling
const MAX_RISE := 1.2  # m of height between the two places
## m before the place of its target, in order of choice: a little short, not to land inside her.
const SHORT: Array[float] = [0.8, 0.4, 0.0]
## s of each state; in the crouch, she has this long to see it coming (N339-A).
const TIMES := {
	State.NONE: 0.0,
	State.CROUCH: 0.7,
	State.AIR: 0.6,
	State.LAND: 0.35,
}


## True when a leap from [param from] to [param to] is neither too short nor too long.
static func in_range(from: Vector3, to: Vector3) -> bool:
	var away := Vector2(to.x - from.x, to.z - from.z).length()
	return away >= NEAR and away <= FAR and absf(to.y - from.y) <= MAX_RISE


## Where the leap goes when its target is at [param to] at the last moment: there, or as far as it
## gets, for one who ran away during the crouch.
static func limited(from: Vector3, to: Vector3) -> Vector3:
	var way := Vector3(to.x - from.x, 0.0, to.z - from.z)
	if way.length() <= FAR:
		return to
	return Vector3(from.x, to.y, from.z) + way.normalized() * FAR


## The place [param short] m before [param to], for one that comes from [param from].
static func before(from: Vector3, to: Vector3, short: float) -> Vector3:
	return to.move_toward(Vector3(from.x, to.y, from.z), short)


## Where the feet are, [param time] s into the leap.
static func place(from: Vector3, to: Vector3, time: float) -> Vector3:
	var share := clampf(time / TIMES[State.AIR], 0.0, 1.0)
	return from.lerp(to, share) + Vector3.UP * PEAK * 4.0 * share * (1.0 - share)
