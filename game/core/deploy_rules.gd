class_name DeployRules
extends RefCounted
## Pure rules for the Deploy, the megaphone (PES-30, X199-A, X200-A): the first word charges it
## (N162-A), and the scream hurts, again and again while it lasts, every zombie inside a cone in
## front of the player (N173-A, N174-A, N175-A).

## What comes out of the megaphone: nothing, the word of the charge, or the scream.
enum Voice { NONE, CHARGE, SCREAM }

const CHARGE_TIME := 1.0  # s holding the button until the scream starts by itself (N162-A)
const SCREAM_TIME := 2.0  # s (N173-A)
const RANGE := 8.0  # m (N174-A)
const CONE_DEG := 40.0  # degrees in all: half to each side of the crosshair (N174-A)
const TICK := 0.25  # s between two hits of one scream: 50 each, 200 per second (N175-A)
const BODY_RADIUS := 0.35  # m around the line from the feet to the head
const BODY_LOW := 0.2  # m over the feet: the ends of the line of the body
const BODY_HIGH := 1.6
const BODY_STEPS := 7  # points of that line the cone looks at


## True when [param weapon] charges and screams, instead of firing on the click (N162-A).
static func screams(weapon: int) -> bool:
	return WeaponRules.base(weapon) == WeaponRules.Weapon.DEPLOY


## How much of the charge is done, from 0 to 1, [param time] s after it started: the ring
## around the crosshair (H43-A).
static func progress(time: float) -> float:
	return clampf(time / CHARGE_TIME, 0.0, 1.0)


## True while the charge goes on: she still holds the button and may still act, with no menu,
## switch or strike in the way (N162-A, N170-A).
static func keeps_charging(holding: bool, can_act: bool) -> bool:
	return holding and can_act


## How many hits a whole scream has.
static func ticks() -> int:
	return roundi(SCREAM_TIME / TICK)


## How many hits a scream has given [param time] s after it started: the first one at once.
static func ticks_by(time: float) -> int:
	return clampi(floori(time / TICK) + 1, 0, ticks())


## The point of a body standing on [param feet] the closest to the middle of the cone that
## leaves [param origin] along [param forward]. [param tall] is how high it goes, times the one of
## a standing zombie.
static func aimed_point(origin: Vector3, forward: Vector3, feet: Vector3, tall := 1.0) -> Vector3:
	var best := feet + Vector3.UP * BODY_LOW
	var best_angle := INF
	for step in BODY_STEPS:
		var height := lerpf(BODY_LOW, BODY_HIGH * tall, step / float(BODY_STEPS - 1))
		var point := feet + Vector3.UP * height
		var angle := forward.angle_to(point - origin)
		if angle < best_angle:
			best = point
			best_angle = angle
	return best


## True when the cone that leaves [param origin] along [param forward] gets a body at
## [param point], counting how thick it is (N174-A). The walls are not known here.
static func reaches(origin: Vector3, forward: Vector3, point: Vector3) -> bool:
	var line := point - origin
	var distance := line.length()
	if distance > RANGE:
		return false
	if distance <= BODY_RADIUS:
		return true
	var thickness := asin(BODY_RADIUS / distance)
	return forward.angle_to(line) - thickness <= deg_to_rad(CONE_DEG / 2.0)


## How wide the cone is [param distance] m from its start: the waves of the scream (X207-A).
static func cone_radius(distance: float) -> float:
	return distance * tan(deg_to_rad(CONE_DEG / 2.0))
