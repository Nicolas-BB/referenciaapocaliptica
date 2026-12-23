class_name PropRules
extends RefCounted
## Pure rules for the objects that move when somebody bumps into them or shoots them: chairs,
## the fern and the fire extinguisher (PES-37, W29-A, N86-B, N88-A).

const BODY_RADIUS := 0.35  # m: the body of a player and of a zombie
const PUSH_GAIN := 10.0  # m/s for each metre the body is already inside the object
const PUSH_SPEED := 2.5  # m/s: the fastest a bump makes an object go (N88-A)
const SHOT_PUSH := 12.0  # N·s of one whole shot, split between its pellets (N86-B)
const MAX_SPEED := 3.0  # m/s: many shots in a row do not throw an object away (N88-A)
const MAX_SPIN := 6.0  # rad/s
const LOWEST := -3.0  # m from its place: below it, the object left the map and goes back
const MOVED_DISTANCE := 0.002  # m: a smaller move is not sent to the others (N85-B)
const MOVED_ANGLE := 0.005  # rad: the same, for a turn
const SMOOTHING := 18.0  # 1/s: how fast the other PCs follow what the server sent
const JUMP_DISTANCE := 1.5  # m: farther than this it went back to its place: no slide there


## The speed an object of radius [param radius] needs to leave the way of a body whose middle
## is [param distance] m from its own, sideways: 0 when they do not touch.
static func push_speed(distance: float, radius: float) -> float:
	return clampf((radius + BODY_RADIUS - distance) * PUSH_GAIN, 0.0, PUSH_SPEED)


## The push of each pellet of [param weapon], in N·s: the shotgun pushes as much as the others.
static func pellet_push(weapon: int) -> float:
	return SHOT_PUSH / WeaponRules.pellets(weapon)


## True when the object moved or turned enough for the others to know (N85-B).
static func moved(
	place: Vector3, turn: Quaternion, new_place: Vector3, new_turn: Quaternion
) -> bool:
	return place.distance_to(new_place) > MOVED_DISTANCE or turn.angle_to(new_turn) > MOVED_ANGLE


## How much of the way to the last place received the object covers in [param delta] s, 0 to 1.
static func follow(delta: float) -> float:
	return 1.0 - exp(-SMOOTHING * delta)
