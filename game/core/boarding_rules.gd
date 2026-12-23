class_name BoardingRules
extends RefCounted
## Pure rules for the zombies that climb into the bus on its way (PES-67, N203-A): how many, when,
## which kinds and by where. They hold on to the outside of a door and climb in (N214-A). The
## points are in the space of the bus (see [BusRules]). Only the server applies them.

const FIRST_TOTAL := 3  # zombies in a trip with one player in the bus (N215-A)
const PER_EXTRA_PLAYER := 1  # more of them for each extra player in the bus (N215-A)
const TIME := 2.0  # s from under the door to standing inside (N214-A)
const FIRST_AT := 4.0  # s after the departure, when the first one comes
const LAST_BEFORE := 6.0  # s before the end of the trip, when the last one comes

const DOORS: Array[float] = [-3.2, 2.4]  # m along the bus: the middle of the two doors (W44-A)
const OUTSIDE := 2.0  # m to the side: hanging on, clear of the body of the bus
const INSIDE := 0.9  # m to the side: standing in the doorway
const FLOOR := 0.08  # m: the floor of the bus over the ground
const DEPTH := 2.0  # m under the floor at the start: it does not show yet
const CLIMB_SHARE := 0.65  # of the time goes to climbing up; the rest, to stepping in
const DOORWAY := 0.7  # m around the place where it steps in: with somebody there, it waits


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
## by the side of the bus, then in.
static func place(door: int, left: float) -> Vector3:
	var progress := 1.0 - clampf(left / TIME, 0.0, 1.0)
	var up := smoothstep(0.0, CLIMB_SHARE, progress)
	var into := smoothstep(CLIMB_SHARE, 1.0, progress)
	return Vector3(lerpf(OUTSIDE, INSIDE, into), lerpf(FLOOR - DEPTH, FLOOR, up), DOORS[door])


## True when it is already up, at the door, with [param left] s still to go.
static func is_up(left: float) -> bool:
	return 1.0 - left / TIME >= CLIMB_SHARE


## True when one of [param bodies] stands where the zombie of the door [param door] steps in.
static func is_taken(door: int, bodies: Array[Vector3]) -> bool:
	var doorway := place(door, 0.0)
	for body in bodies:
		if Vector2(body.x - doorway.x, body.z - doorway.z).length() < DOORWAY:
			return true
	return false


## The doors where a zombie may climb in now: the ones with nobody in the way or, with somebody in
## every one, all of them, so nobody holds the zombies back by standing there.
static func open_doors(bodies: Array[Vector3]) -> Array[int]:
	var open: Array[int] = []
	var all: Array[int] = []
	for door in DOORS.size():
		all.append(door)
		if not is_taken(door, bodies):
			open.append(door)
	return all if open.is_empty() else open
