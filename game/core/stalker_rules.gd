class_name StalkerRules
extends RefCounted
## Pure rules for the "Vulto", the zombie that only exists in the fog (N220-A, N221-A, N240-A),
## called "404" in the comments of the code, its first name (X257): it runs in, hits once, goes
## back out of sight and comes again from another side. How strong it is is in [ZombieKinds]. The
## values are proposed, to be tuned by playing.

## CHARGE: straight to the player. BACK: away from her. CIRCLE: around her, out of sight. LEAVE:
## she left the fog, and it goes away for good (N222-A).
enum State { CHARGE, BACK, CIRCLE, LEAVE }

const SPAWN_EVERY := 6.0  # s for each player on foot in the fog (N240-A)
const MAX_PER_PLAYER := 3  # hunting her at once (N240-A)
const NEAR := 13.0  # m from every player, at least, where it appears: out of sight
const FAR := 17.0  # m from its player, at most
const TRIES := 16  # places tried each time

const RADIUS := 14.0  # m from the player, when it goes around her
const OUT_OF_SIGHT := 12.0  # m from the player where it stops going back
const PACE := 0.7  # rad/s around the player: about as fast as it runs
const AHEAD := 0.4  # rad: it runs to a point this much ahead of itself
const LEAST_TURN := TAU / 4.0  # it comes back from at least this far to one side
const MOST_TURN := TAU * 0.4
const BACK_TIME := 3.0  # s: stuck on something, it gives up going back
const LEAVE_TIME := 3.0  # s until it is gone, at most


## A place around [param player], from two random numbers between 0 and 1.
static func candidate(player: Vector3, side: float, reach: float) -> Vector3:
	var direction := Vector3.FORWARD.rotated(Vector3.UP, side * TAU)
	return player + direction * lerpf(NEAR, FAR, reach)


## True when nobody in [param players] would see it appear at [param point].
static func is_hidden(point: Vector3, players: Array[Vector3]) -> bool:
	for player in players:
		if point.distance_to(player) < NEAR - 0.01:
			return false
	return true


## How far around the player it goes before coming back, in radians and to one of the sides, from
## a random number between 0 and 1.
static func turn(roll: float) -> float:
	var side := -1.0 if roll < 0.5 else 1.0
	return side * lerpf(LEAST_TURN, MOST_TURN, fposmod(roll * 2.0, 1.0))


## The way from [param from] to [param to] along the floor, or north when they are the same.
static func way(from: Vector3, to: Vector3) -> Vector3:
	var flat := Vector3(to.x - from.x, 0.0, to.z - from.z)
	return Vector3.FORWARD if flat.is_zero_approx() else flat.normalized()
