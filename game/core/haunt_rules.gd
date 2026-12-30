class_name HauntRules
extends RefCounted
## Pure rules for the ghost of Fabiano (RF-33, E22-A, N296-A, N304-A): when it shows up, how far
## from the group, and when it goes away. It only scares: it hurts nobody, and nothing hurts it.

const GAP := 240.0  # s from one time to the next, with no puzzle solved
const FASTER := 60.0  # s less for each puzzle solved
const SHORTEST_GAP := 60.0  # s: with every puzzle solved, it is still not all the time
const TRY_AGAIN := 3.0  # s: there was no good place for it
const STAYS := 6.0  # s
const SHY := 10.0  # m: it vanishes when somebody gets this close

const NEAREST := 11.5  # m from who sees it: farther than SHY, and still inside the office
const FARTHEST := 22.0  # m
const SIDE := 0.7  # radians to each side of where the player looks: it is never behind
const TRIES := 40  # places drawn each time
const FROM_BUS := 6.0  # m from the middle of the bus: it never stands inside it
const MOVED := 1.0  # m from the place drawn to the closest floor where one can stand
const LEVEL := 1.5  # m up or down: from the upper floor, the street may not even be drawn
const EYES := 1.6  # m from the ground
const CHEST := 1.3  # m


## s from the last time it left to the next one.
static func gap(solved: int) -> float:
	return maxf(SHORTEST_GAP, GAP - FASTER * solved)


## A place to try, from a player at [param from] who looks at [param heading], in radians around
## Y. [param side] and [param away] are drawn, from 0 to 1.
static func spot(from: Vector3, heading: float, side: float, away: float) -> Vector3:
	var ahead := Vector3.FORWARD.rotated(Vector3.UP, heading + lerpf(-SIDE, SIDE, side))
	return from + ahead * lerpf(NEAREST, FARTHEST, away)


## True when the floor at [param floor_at] is close to the place drawn, [param wanted], which has
## the height of the player: the ghost is on the same floor of the building.
static func is_there(wanted: Vector3, floor_at: Vector3) -> bool:
	if absf(wanted.y - floor_at.y) > LEVEL:
		return false
	return Vector2(wanted.x - floor_at.x, wanted.z - floor_at.z).length() <= MOVED


## True when nobody of [param people] is so close to [param place] that it would vanish at once.
static func is_far(place: Vector3, people: Array[Vector3]) -> bool:
	return GuideRules.closest(place, people) >= NEAREST - MOVED


## True when it is time to go: it stayed for [param seconds], or somebody came close.
static func must_go(place: Vector3, people: Array[Vector3], seconds: float) -> bool:
	return seconds >= STAYS or GuideRules.closest(place, people) <= SHY
