class_name GuideRules
extends RefCounted
## Pure rules for the soul of a cat that guides the group to the next clue of a puzzle (RF-30,
## N285-A): when it comes, where it goes and when it waits for who follows it.

## What it is doing, on every PC.
enum Mood { HIDDEN, WALKING, WAITING, SITTING }

const PATIENCE := 60.0  # s in the region with nothing new in the puzzle, until it comes (N292-A)
const SPEED := 6.0  # m/s, as a player who walks (N293-A)
const LEAD := 10.0  # m from the closest player: farther than that, it waits (N293-A)
const LEAD_BACK := 7.0  # m: it goes on when somebody is this close again
const LOST := 30.0  # m from the closest player: it vanishes, and comes back near the group
const LOST_TIME := 5.0  # s until it comes back
const REGION := 75.0  # m from a puzzle that still count as its region
const COMES_AT := 4.0  # m ahead of the player, on the way to the clue
const SHORT := 0.8  # m from the clue where it sits, not to cover it
const NEAR := 5.0  # m: a player this close has seen what it shows
const MEOW_GAP := 7.0  # s between two meows while it sits


## The region of a player at [param point]: the closest of [param puzzles], or -1.
static func region_of(point: Vector3, puzzles: Array[Vector3]) -> int:
	var best := -1
	var best_distance := REGION
	for index in puzzles.size():
		var distance := puzzles[index].distance_to(point)
		if distance <= best_distance:
			best = index
			best_distance = distance
	return best


## There is only one cat (N294-A): the region with more players, given the region of each one. It
## only leaves [param current] for one with more people. -1 with nobody in any.
static func busiest(regions: Array[int], current: int) -> int:
	var best := current if regions.has(current) else -1
	for region in regions:
		if region >= 0 and (best < 0 or regions.count(region) > regions.count(best)):
			best = region
	return best


## m from [param point] to the closest of [param players], or INF.
static func closest(point: Vector3, players: Array[Vector3]) -> float:
	var best := INF
	for player in players:
		best = minf(best, player.distance_to(point))
	return best


## True to stand still until the group, [param distance] m away, gets close again (N293-A).
static func must_wait(waiting: bool, distance: float) -> bool:
	return distance > (LEAD_BACK if waiting else LEAD)


## The clue closest to [param from], leaving out the ones already [param shown], or -1.
static func next_clue(clues: Array[Vector3], shown: Array[Vector3], from: Vector3) -> int:
	var best := -1
	for index in clues.size():
		if has_clue(shown, clues[index]):
			continue
		var closer := best < 0 or from.distance_to(clues[index]) < from.distance_to(clues[best])
		if closer:
			best = index
	return best


static func has_clue(clues: Array[Vector3], clue: Vector3) -> bool:
	return clues.any(func(other: Vector3) -> bool: return other.is_equal_approx(clue))


## What is left of [param path] after [param distance] m: its first point is the new place.
static func advance(path: PackedVector3Array, distance: float) -> PackedVector3Array:
	var left := path.duplicate()
	while left.size() > 1:
		var step := left[0].distance_to(left[1])
		if step > distance:
			left[0] = left[0].move_toward(left[1], distance)
			return left
		distance -= step
		left.remove_at(0)
	return left


## [param path] without its last [param distance] m.
static func shorten(path: PackedVector3Array, distance: float) -> PackedVector3Array:
	var back := path.duplicate()
	back.reverse()
	back = advance(back, distance)
	back.reverse()
	return back


static func length(path: PackedVector3Array) -> float:
	var total := 0.0
	for index in range(1, path.size()):
		total += path[index - 1].distance_to(path[index])
	return total
