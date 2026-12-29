class_name RiseRules
extends RefCounted
## Pure rules for the zombies that come out of the ground, in the places under the open sky
## (N208-A). The points are in the space of the map; the area is a rectangle on the floor.

const TIME := 1.5  # s from under the ground to standing on it
const DEPTH := 2.2  # m under the ground at the start: the tallest zombie does not show
const NEAR := 10.0  # m from every player, at least, when there is such a place (N210-A)
const FAR := 15.0  # m from the player it comes for, at most (N210-A)
const CLOSEST := 5.0  # m from every player, always, even with no place at NEAR
const PACK_NEAR := 1.1  # m between two of a pack, at least, and at most (N345-A)
const PACK_FAR := 3.5
const TRIES := 24  # places tried for each zombie; with none good, the horde tries again later


## A place around [param player], from two random numbers between 0 and 1: any side, from
## [constant NEAR] to [constant FAR].
static func candidate(player: Vector3, side: float, reach: float) -> Vector3:
	var direction := Vector3.FORWARD.rotated(Vector3.UP, side * TAU)
	return player + direction * lerpf(NEAR, FAR, reach)


## As [method candidate], but beside [param den], where the first one of the pack came out (N345-A).
static func beside(den: Vector3, side: float, reach: float) -> Vector3:
	var direction := Vector3.FORWARD.rotated(Vector3.UP, side * TAU)
	return den + direction * lerpf(PACK_NEAR, PACK_FAR, reach)


## True when [param local], in the space of an area of [param size], is inside it: over its
## floor, up to one floor high.
static func inside(local: Vector3, size: Vector2) -> bool:
	return (
		absf(local.x) <= size.x / 2.0
		and absf(local.z) <= size.y / 2.0
		and not ZombieRules.other_floor(local.y, 0.0)
	)


## The one of [param points] where a zombie comes out: the first one at least [constant NEAR] from
## every player (N210-A). With the group spread all over there may be none: then, the farthest one
## from its nearest player, as in the entries (Z7-A), so the wave never stops. A place under
## another zombie, or closer than [constant CLOSEST] to a player, does not count; -1 when no place
## is left.
static func pick(points: Array[Vector3], players: Array[Vector3], zombies: Array[Vector3]) -> int:
	var best := -1
	var best_distance := CLOSEST
	for index in WaveRules.free_points(points, zombies):
		var distance := INF
		for player in players:
			distance = minf(distance, points[index].distance_to(player))
		if distance >= NEAR - 0.01:  # a candidate at NEAR may round to a hair less
			return index
		if distance > best_distance:
			best = index
			best_distance = distance
	return best


## How far under the ground a zombie is, with [param left] s still to go.
static func depth(left: float) -> float:
	return DEPTH * clampf(left / TIME, 0.0, 1.0)
