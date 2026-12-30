class_name ZombieRules
extends RefCounted
## Pure rules for the zombies (Z3-Ok). Only the server applies them (L10-A), except the clip
## shown and the speed seen, which every PC works out from what reaches it (L21-Ok).
## The values are proposed, to be tuned by playing. How many come is in [WaveRules], and what
## changes from one kind to another in [ZombieKinds].

## What a zombie shows on each PC (N57-B, L21-Ok). The last three are only of the [Leaper].
enum Clip { IDLE, WALK, ATTACK, DEATH, RUN, HOWL, CROUCH, LEAP }

const SPEED := 1.0  # m/s of the common one in wave 1 (N245; was 0.4 in every wave, X49)
const TOP_SPEED := 4.5  # m/s from TOP_SPEED_WAVE on (N226-A)
const TOP_SPEED_WAVE := 21  # up to it, each wave is a little faster (N371-Ok; was 11, N245)
const TURN_SPEED := TAU  # rad/s: a full turn in 1 s, half a turn in 0.5 s (N110-A)
const STOP_DISTANCE := 1.0  # m: stops this close to the target, facing it (Z12-A)
const TARGET_INTERVAL := 0.5  # s between two choices of the nearest player (Z10-A)
const SAFE_SPAWN_DISTANCE := 10.0  # m: spawn points closer to a player are avoided (Z7-A)
const DEATH_TIME := 3.0  # s the dead zombie stays: it falls, lies, then goes (N57-B, X46-B, X51-A)
const ATTACK_TIME := 1.0  # s of the attack shown at each hit and each board torn (X45-B, N58-A)
const MOVING_SPEED := 0.1  # m/s: above it, the zombie shows the walk; below, it stands (L21-Ok)
const MIN_PLAY_SPEED := 0.5  # the clips of the legs follow the speed, from half their pace
const MAX_PLAY_SPEED := 2.5  # up to this many times it, as the ones of the players (N63-C)
const SPEED_WINDOW := 0.2  # s: each PC averages the speed it sees over about this (L21-Ok)
const FLOOR_HEIGHT := 2.6  # m: a bigger difference of height is another floor (PES-47)
const STAIRS_DISTANCE := 30.0  # m added to a target on another floor, for the way by the stairs
const ENTRY_RANGE := 30.0  # m: the entries farther than this from the player do not count (N204-A)
const LEFT_BEHIND := 60.0  # m from every player: farther, it comes back near somebody (N211-A)
const SPREAD_DISTANCE := 0.7  # m: closer than this to another one, it opens to the side (N314)
const SPREAD_SPEED := 1.5  # m/s, at most, to the side


## True when two heights are on different floors of a building.
static func other_floor(height: float, other: float) -> bool:
	return absf(height - other) > FLOOR_HEIGHT


## The index of the target in [param targets] nearest to [param from], in a straight line
## (Z10-A), or -1 when there is no target. Someone on another floor counts as
## [constant STAIRS_DISTANCE] farther: right under the feet is still a long way by the stairs.
static func nearest_target(from: Vector3, targets: Array[Vector3]) -> int:
	var nearest := -1
	var nearest_distance := INF
	for index in targets.size():
		var distance := from.distance_to(targets[index])
		if other_floor(from.y, targets[index].y):
			distance += STAIRS_DISTANCE
		if distance < nearest_distance:
			nearest = index
			nearest_distance = distance
	return nearest


## True when a zombie at [param from] is too far from every one of the [param players] (N211-A).
## With no players, nobody left it.
static func is_left_behind(from: Vector3, players: Array[Vector3]) -> bool:
	return not players.is_empty() and _distance_to_nearest(from, players) > LEFT_BEHIND


## The indexes of the entries near [param player] (N204-A): on the same floor, up to
## [constant ENTRY_RANGE]. With none, every entry.
static func near_entries(points: Array[Vector3], player: Vector3) -> Array[int]:
	var near: Array[int] = []
	var all: Array[int] = []
	for index in points.size():
		all.append(index)
		var point := points[index]
		var flat := Vector2(point.x - player.x, point.z - player.z).length()
		if flat <= ENTRY_RANGE and not other_floor(point.y, player.y):
			near.append(index)
	return all if near.is_empty() else near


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


## Zombies go through each other (N314): this is how fast the zombie [param own] of [param places]
## opens to the side of [param front], the way it goes, so that they do not look like only one.
## Never forwards nor backwards: nobody holds back the one that comes running behind.
static func spread(places: Array[Vector3], own: int, front: Vector3) -> Vector3:
	var side := Vector3(-front.z, 0.0, front.x).normalized()
	var push := 0.0
	for index in places.size():
		var away := places[own] - places[index]
		var distance := Vector2(away.x, away.z).length()
		if index == own or distance >= SPREAD_DISTANCE or other_floor(away.y, 0.0):
			continue
		var sideways := away.dot(side)
		if absf(sideways) < 0.01:  # one right behind the other: each one takes its own side
			sideways = 1.0 if own < index else -1.0
		push += signf(sideways) * (1.0 - distance / SPREAD_DISTANCE)
	return side * clampf(push, -1.0, 1.0) * SPREAD_SPEED


## The turn of a zombie, in radians, that faces [param direction] on the floor. The front of a
## node is -Z.
static func facing(direction: Vector3) -> float:
	return atan2(-direction.x, -direction.z)


## The turn of a zombie after [param delta] s of turning from [param current] towards
## [param goal], by the shorter side and at most at [constant TURN_SPEED] (N110-A).
static func turned(current: float, goal: float, delta: float) -> float:
	return rotate_toward(current, goal, TURN_SPEED * delta)


## The speed of the common one in [param wave], in m/s: a little more in each wave, up to
## [constant TOP_SPEED] in [constant TOP_SPEED_WAVE] (N226-A, N371-Ok).
static func common_speed(wave: int) -> float:
	return lerpf(SPEED, TOP_SPEED, clampf((wave - 1.0) / (TOP_SPEED_WAVE - 1), 0.0, 1.0))


## The clip a zombie shows (N57-B, L21-Ok): dead, none, it goes limp; then a hit or a board
## plays the attack to its end ([param attack_left] s still to go); else it walks while the
## speed seen by this PC is over [constant MOVING_SPEED], and stands below it. Over
## [param run_from] m/s it shows the run, even with an attack still to end: else it would slide
## along the floor, hitting nobody.
static func clip(dead: bool, attack_left: float, speed: float, run_from := INF) -> Clip:
	if dead:
		return Clip.DEATH
	if speed > run_from:
		return Clip.RUN
	if attack_left > 0.0:
		return Clip.ATTACK
	return Clip.WALK if speed > MOVING_SPEED else Clip.IDLE


## How fast a clip of the legs plays, for the feet, which go at [param feet] m/s in the file, to
## follow the [param speed] of the zombie and not slide along the floor.
static func play_speed(speed: float, feet: float) -> float:
	return clampf(speed / feet, MIN_PLAY_SPEED, MAX_PLAY_SPEED)


## The speed seen by this PC, averaged over about [constant SPEED_WINDOW] (L21-Ok): each
## frame moves [param average] towards [param measured], the distance of the frame over its
## time. One late update of the position does not flip the clip.
static func average_speed(average: float, measured: float, delta: float) -> float:
	return lerpf(average, measured, minf(1.0, delta / SPEED_WINDOW))


## How much of the [param drift] of the walk clip (the hips going forward from
## [param start] to [param end]) comes off the hips at [param time] (X59-A): none at the
## start, all at the end, growing evenly, so the repeat no longer jumps back. Only the part
## along the floor comes off: the clip keeps the up and down of the step ([param up]).
static func walk_drift(
	drift: Vector3, up: Vector3, time: float, start: float, end: float
) -> Vector3:
	var along_floor := drift - up * drift.dot(up)
	return along_floor * (time - start) / (end - start)


static func _distance_to_nearest(point: Vector3, players: Array[Vector3]) -> float:
	var nearest := INF
	for player in players:
		nearest = minf(nearest, point.distance_to(player))
	return nearest
