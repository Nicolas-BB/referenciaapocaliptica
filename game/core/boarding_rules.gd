class_name BoardingRules
extends RefCounted
## Pure rules for the zombies that climb into the bus on its way (PES-67, N203-A): how many, when,
## which kinds and by where. They grab a window, hang from it for a while, go along the side to
## the door next to it and step in. The points are in the space of the bus (see [BusRules]). Only
## the server applies them.

const FIRST_TOTAL := 3  # zombies in a trip with one player in the bus (N215-A)
const PER_EXTRA_PLAYER := 1  # more of them for each extra player in the bus (N215-A)
const FIRST_AT := 4.0  # s after the departure, when the first one comes
const LAST_BEFORE := 8.0  # s before the end of the trip, when the last one comes
const GAP := 1.5  # s between two of them, at least

const UP_TIME := 1.0  # s from under the window to hanging from it
const HANG_TIME := 3.0  # s hanging from the window, before it goes for the door
const ASIDE_TIME := 1.0  # s along the side, from the window to the door
const IN_TIME := 0.7  # s from the door to standing inside
const TIME := UP_TIME + HANG_TIME + ASIDE_TIME + IN_TIME

const DOORS: Array[float] = [-2.2, 3.5]  # m along the bus: the middle of the two doors (W44-A)
const WINDOWS: Array[float] = [-0.5, 1.9]  # m along the bus: where it hangs, for each door
const OUTSIDE := 1.95  # m to the side: hanging, clear of the body of the bus
const INSIDE := 0.9  # m to the side: standing in the doorway
const FLOOR := 0.08  # m: the floor of the bus over the ground
const HANG_HEIGHT := 0.3  # m: the feet over the ground, with the head at the window
const DEPTH := 2.0  # m under that at the start: it does not show yet
const DOORWAY := 0.7  # m around the place where it steps in: with somebody there, it waits

const BARS := 1.56  # m to the side: the bars of the windows, for its hands
const GRIP_HEIGHT := 1.85  # m over the ground
const GRIP_WIDTH := 0.24  # m from the middle of its body to each hand


## How many climb in during a whole trip, with [param riders] players in the bus (N215-A).
static func total(riders: int) -> int:
	return FIRST_TOTAL + PER_EXTRA_PLAYER * (maxi(riders, 1) - 1)


## How many of them should have come already, [param clock] s after the departure of a trip of
## [param duration] s: they are spread evenly over it.
static func due(clock: float, duration: float, riders: int) -> int:
	if clock < FIRST_AT:
		return 0
	var count := total(riders)
	var gap := (duration - LAST_BEFORE - FIRST_AT) / (count - 1)
	return mini(count, 1 + floori((clock - FIRST_AT) / gap))


## Only the common one and the fast one climb in: the tank would close the aisle, and the one that
## bursts would do it with no way out (N217-A).
static func can_board(kind: ZombieKinds.Kind) -> bool:
	return kind == ZombieKinds.Kind.COMMON or kind == ZombieKinds.Kind.FAST


## Where the feet are, climbing in by the door [param door], with [param left] s still to go: up
## to the window, a while hanging there, along the side to the door, then in.
static func place(door: int, left: float) -> Vector3:
	var time := TIME - clampf(left, 0.0, TIME)
	var up := smoothstep(0.0, UP_TIME, time)
	var aside_from := UP_TIME + HANG_TIME
	var aside := smoothstep(aside_from, aside_from + ASIDE_TIME, time)
	var into := smoothstep(TIME - IN_TIME, TIME, time)
	var height := lerpf(HANG_HEIGHT - DEPTH, HANG_HEIGHT, up)
	return Vector3(
		lerpf(OUTSIDE, INSIDE, into),
		lerpf(height, FLOOR, into),
		lerpf(WINDOWS[door], DOORS[door], aside)
	)


## True when it is already at the door, with [param left] s still to go.
static func is_at_door(left: float) -> bool:
	return left <= IN_TIME


## How much one with its feet at [param at] hangs by its hands, from 0 (standing inside) to 1.
static func hold(at: Vector3) -> float:
	return clampf(inverse_lerp(INSIDE, OUTSIDE, at.x), 0.0, 1.0)


## True when one of [param bodies] stands where the zombie of the door [param door] steps in.
static func is_taken(door: int, bodies: Array[Vector3]) -> bool:
	var doorway := place(door, 0.0)
	for body in bodies:
		if Vector2(body.x - doorway.x, body.z - doorway.z).length() < DOORWAY:
			return true
	return false


## The doors a zombie may go for now, but the [param busy] ones, with another one still climbing
## in: the ones with nobody in the way or, with somebody in every one, all of them, so nobody holds
## the zombies back by standing there.
static func open_doors(bodies: Array[Vector3], busy: Array[int] = []) -> Array[int]:
	var open: Array[int] = []
	var all: Array[int] = []
	for door in DOORS.size():
		if door in busy:
			continue
		all.append(door)
		if not is_taken(door, bodies):
			open.append(door)
	return all if open.is_empty() else open
