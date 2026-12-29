class_name BarrierRules
extends RefCounted
## Pure rules for the skill of the Infra, the barrier (RF-80, E25-A): it holds the zombies back
## until it breaks or its time is over. The zombies go around it when there is a way, and only
## then hit it (N322-A). In its space, it goes along X, and its front is Z.

const WIDTH := 2.0  # m (E25-A)
const HEIGHT := 1.1  # m: the shots go over it (N321-A)
const BLOCK_HEIGHT := 2.6  # m: no player jumps over it (N321-A)
const DEPTH := 0.4  # m
const SIZE := Vector3(WIDTH, HEIGHT, DEPTH)
## m, in the middle: only this much has to be free of walls and furniture. The ends may go into
## them, or it would never close a passage narrower than itself.
const FREE_WIDTH := 1.2
const HEALTH := 300  # (E25-A)
const TIME := 30.0  # s (E25-A)
const WAIT := 40.0  # s, from when it goes up (E25-A, N324-A)
const WARN_TIME := 5.0  # s, the last ones, when it blinks (H71-A)
const BLINK := 0.5  # s of each blink
const DISTANCE := 2.0  # m in front of who puts it
const REQUEST_SLACK := 1.5  # m the server adds: the places it knows arrive a little late
const FLOOR_STEP := 0.15  # m: how uneven the floor under it may be
## m: with a way around longer than this, the zombies go through it instead.
const DETOUR := 40.0
const REACH := 1.0  # m from the middle of a zombie to the barrier, to hit it


static func can_build(character: int) -> bool:
	return character == ClassRules.Class.INFRA


## In front of a player with the feet at [param feet], who looks at [param turn], in radians.
static func spot(feet: Vector3, turn: float) -> Vector3:
	return feet + Vector3.FORWARD.rotated(Vector3.UP, turn) * DISTANCE


## True when the server accepts a barrier at [param place] from a player at [param feet].
static func in_range(feet: Vector3, place: Vector3) -> bool:
	return feet.distance_to(place) <= DISTANCE + REQUEST_SLACK


## True when the way from [param from] to [param to], both in the space of the barrier, crosses it.
static func crosses(from: Vector3, to: Vector3) -> bool:
	if absf(from.y) > HEIGHT + 0.5:
		return false  # on another floor
	var enter := 0.0
	var leave := 1.0
	for axis: Vector3 in [Vector3(from.x, to.x, WIDTH), Vector3(from.z, to.z, DEPTH)]:
		var half := axis.z / 2.0
		var step := axis.y - axis.x
		if is_zero_approx(step):
			if absf(axis.x) > half:
				return false
			continue
		var first := (-half - axis.x) / step
		var second := (half - axis.x) / step
		enter = maxf(enter, minf(first, second))
		leave = minf(leave, maxf(first, second))
	return enter <= leave


## The point of the barrier the nearest to [param point], both in its space, at the same height.
static func nearest(point: Vector3) -> Vector3:
	var half := Vector2(WIDTH, DEPTH) / 2.0
	return Vector3(clampf(point.x, -half.x, half.x), point.y, clampf(point.z, -half.y, half.y))


## How damaged it looks, from 0, new, to 1, about to break (X292-A).
static func damage_share(life: int) -> float:
	return clampf(1.0 - float(life) / HEALTH, 0.0, 1.0)


## In the last seconds, it is gone from the screen for a moment of each blink (H71-A).
static func blinks_off(time: float) -> bool:
	return fmod(time, BLINK) > BLINK * 0.7


## How much of the icon is dark, from 0, ready, to 1 (H64-A).
static func shade(wait_left: float) -> float:
	return clampf(wait_left / WAIT, 0.0, 1.0)
