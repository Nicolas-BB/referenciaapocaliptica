class_name DownRules
extends RefCounted
## Pure rules of going down, reviving, watching and the end of the match (F10-A), with tests.
## A player with no health goes down; a colleague revives her holding E, or she becomes a
## spectator until the end of the wave; when nobody is standing, the match ends and starts
## again on the same server (N6-A, N22-A, N10-A).

enum State { STANDING, DOWN, SPECTATOR }

const BLEED_OUT_TIME := 30.0  # s on the floor until she becomes a spectator (N13-B)
const REVIVE_TIME := 3.0  # s holding E (N14-A)
const REVIVE_DISTANCE := 2.0  # m between the feet (N14-A)
const REVIVE_HEALTH := 50  # B4-B
const GAME_OVER_TIME := 5.0  # s of the end screen (N17-A)
const DOWN_CAMERA_HEIGHT := 0.4  # m (X12-A)
const SPECTATOR_BACK := 3.0  # m behind the followed colleague (N15-A)
const SPECTATOR_UP := 1.5  # m above the feet of the followed colleague
const SPECTATOR_WALL_GAP := 0.2  # m before a wall, when one is behind the colleague (W23-A)


## True when [param reviver] stands close enough to [param downed] to revive her.
static func can_revive(reviver: Vector3, downed: Vector3) -> bool:
	return reviver.distance_to(downed) <= REVIVE_DISTANCE


## The time she still has on the floor. It stops while someone revives her (N13-B).
static func bleed_left(left: float, being_revived: bool, delta: float) -> float:
	if being_revived:
		return left
	return maxf(0.0, left - delta)


## The progress of the revive, in seconds. Letting go of E, or walking away, sets it back to
## zero (N14-A).
static func revive_progress(progress: float, being_revived: bool, delta: float) -> float:
	if not being_revived:
		return 0.0
	return minf(REVIVE_TIME, progress + delta)


## The match ends when there are players and none of them is standing (N6-A).
static func is_game_over(states: Array[int]) -> bool:
	return not states.is_empty() and not states.has(State.STANDING)


## The peer id the spectator follows after [param current]: the next standing colleague in
## the order of the ids, back to the first after the last; -1 with nobody standing (N15-A).
static func next_followed(current: int, standing: Array[int]) -> int:
	if standing.is_empty():
		return -1
	var ordered := standing.duplicate()
	ordered.sort()
	for peer_id in ordered:
		if peer_id > current:
			return peer_id
	return ordered[0]


## How far behind the colleague the camera of the spectator stays when the first wall is
## [param wall_distance] m behind her, or [constant INF] with none: [constant SPECTATOR_BACK],
## or less, to stay [constant SPECTATOR_WALL_GAP] before the wall (W23-A).
static func spectator_back(wall_distance: float) -> float:
	return clampf(wall_distance - SPECTATOR_WALL_GAP, 0.0, SPECTATOR_BACK)


## "0:30": the countdown of the time on the floor, rounded up to whole seconds (H6-A).
static func clock(seconds: float) -> String:
	var whole := ceili(maxf(0.0, seconds))
	return "%d:%02d" % [floori(whole / 60.0), whole % 60]
