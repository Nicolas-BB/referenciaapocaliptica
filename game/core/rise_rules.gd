class_name RiseRules
extends RefCounted
## Pure rules for the zombies that come out of the ground, in the places under the open sky
## (N208-A). The points are in the space of the map; the area is a rectangle on the floor.

const TIME := 1.5  # s from under the ground to standing on it
const DEPTH := 2.2  # m under the ground at the start: the tallest zombie does not show
const NEAR := 5.0  # m from the player it comes for, at least
const FAR := 8.0  # m from the player it comes for, at most
const TRIES := 12  # places tried for each zombie; with none good, the horde tries again later


## A place around [param player], from two random numbers between 0 and 1: any side, from
## [constant NEAR] to [constant FAR].
static func candidate(player: Vector3, side: float, reach: float) -> Vector3:
	var direction := Vector3.FORWARD.rotated(Vector3.UP, side * TAU)
	return player + direction * lerpf(NEAR, FAR, reach)


## True when [param local], in the space of an area of [param size], is inside it: over its
## floor, up to one floor high.
static func inside(local: Vector3, size: Vector2) -> bool:
	return (
		absf(local.x) <= size.x / 2.0
		and absf(local.z) <= size.y / 2.0
		and not ZombieRules.other_floor(local.y, 0.0)
	)


## True when a zombie may come out at [param point]: not in the face of any player, nor under
## another zombie.
static func can_rise(point: Vector3, players: Array[Vector3], zombies: Array[Vector3]) -> bool:
	for player in players:
		if point.distance_to(player) < NEAR:
			return false
	return not WaveRules.free_points([point] as Array[Vector3], zombies).is_empty()


## How far under the ground a zombie is, with [param left] s still to go.
static func depth(left: float) -> float:
	return DEPTH * clampf(left / TIME, 0.0, 1.0)
