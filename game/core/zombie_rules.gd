class_name ZombieRules
extends RefCounted
## Pure rules for the zombies (Z3-Ok). Only the server applies them (L10-A).
## The values are proposed, to be tuned by playing. How many come is in [WaveRules].

const SPEED := 4.0  # m/s in every wave; Bia walks at 5 (Z9-B, Z27-A)
const STOP_DISTANCE := 1.0  # m: stops this close to the target, facing it (Z12-A)
const TARGET_INTERVAL := 0.5  # s between two choices of the nearest player (Z10-A)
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


static func _distance_to_nearest(point: Vector3, players: Array[Vector3]) -> float:
	var nearest := INF
	for player in players:
		nearest = minf(nearest, point.distance_to(player))
	return nearest
