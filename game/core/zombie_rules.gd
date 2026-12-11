class_name ZombieRules
extends RefCounted
## Pure rules for the test zombies of M2 (Z3-Ok). Only the server applies them (L10-A).
## The values are proposed, to be tuned by playing.

const ALIVE_COUNT := 6  # zombies alive at the same time (W2-A, Z5-B)
const SPEED := 4.0  # m/s; Bia walks at 5 (Z9-B)
const STOP_DISTANCE := 1.0  # m: stops this close to the target, facing it (Z12-A)
const TARGET_INTERVAL := 0.5  # s between two choices of the nearest player (Z10-A)
const START_INTERVAL := 1.0  # s between two zombies when the match starts (Z8-B)
const RESPAWN_DELAY := 3.0  # s for a new zombie after one dies (Z8-B)
const SAFE_SPAWN_DISTANCE := 10.0  # m: spawn points closer to a player are avoided (Z7-A)


## The index of the target in [param targets] nearest to [param from], in a straight line
## (Z10-A), or -1 when there is no target.
static func nearest_target(from: Vector3, targets: Array[Vector3]) -> int:
	var nearest := -1
	var nearest_distance := INF
	for index in targets.size():
		var distance := from.distance_to(targets[index])
		if distance < nearest_distance:
			nearest = index
			nearest_distance = distance
	return nearest


## The indexes of the spawn points a new zombie may use (Z7-A): the ones farther than
## [constant SAFE_SPAWN_DISTANCE] from every player. When none is, only the point farthest
## from its nearest player. The horde draws one of them.
static func spawn_choices(points: Array[Vector3], players: Array[Vector3]) -> Array[int]:
	var choices: Array[int] = []
	var farthest := -1
	var farthest_distance := -1.0
	for index in points.size():
		var distance := _distance_to_nearest(points[index], players)
		if distance > SAFE_SPAWN_DISTANCE:
			choices.append(index)
		if distance > farthest_distance:
			farthest = index
			farthest_distance = distance
	if choices.is_empty() and farthest != -1:
		choices.append(farthest)
	return choices


## The waiting time of each zombie when the match starts: the first one right away, then
## one every [constant START_INTERVAL] seconds until [constant ALIVE_COUNT] (Z8-B).
static func start_delays() -> Array[float]:
	var delays: Array[float] = []
	for index in ALIVE_COUNT:
		delays.append(index * START_INTERVAL)
	return delays


static func _distance_to_nearest(point: Vector3, players: Array[Vector3]) -> float:
	var nearest := INF
	for player in players:
		nearest = minf(nearest, point.distance_to(player))
	return nearest
