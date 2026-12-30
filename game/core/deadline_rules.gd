class_name DeadlineRules
extends RefCounted
## Pure rules for the Deadline, the barcode scanner (PES-30, X214-A, X215-A): its laser sticks to
## a zombie and fills a bar over it (N165-A, N166-A). When the bar is full, the zombie blows up
## and hurts the ones around (N168-A). The values are proposed, to be tuned by playing.

const RANGE := 20.0  # m (N166-A)
const RANGE_SLACK := 2.0  # m the server adds: the places it knows arrive a little late
const STICK_DEG := 3.0  # degrees from the crosshair to the body, for the laser to stick
const HOLD_DEG := 10.0  # and to let go, once stuck: it follows a zombie that walks (N166-A)
const HOLD_TIME := 2.0  # s the bar waits, with no laser, before it empties (N167-A)
const EMPTY_TIME := 3.0  # s a full bar takes to empty
const BLAST_RADIUS := 3.0  # m (N168-A)
const BLAST_CENTER_DAMAGE := 200
const BLAST_EDGE_DAMAGE := 50  # at BLAST_RADIUS; beyond it, nothing
const BURN_TICK := 0.25  # s between two hits on a ShotTarget, which it does not stick to (RF-35)
const BURN_DAMAGE := 60  # each: 240 per second
const SLOW_BEEP := 0.4  # s between two beeps with the bar empty (X218-A)
const FAST_BEEP := 0.07  # and with the bar full

## s of one laser to fill the bar of each kind, in any wave (N165-A).
const FILL_TIMES := {
	ZombieKinds.Kind.COMMON: 1.5,
	ZombieKinds.Kind.FAST: 0.75,
	ZombieKinds.Kind.TANK: 6.0,
	ZombieKinds.Kind.BLOATED: 1.5,
	ZombieKinds.Kind.NOT_FOUND: 0.75,
	ZombieKinds.Kind.WEREWOLF: 9.0,
	ZombieKinds.Kind.HOUND: 0.5,
}


## True when [param weapon] has a laser that sticks, instead of firing on the click.
static func sticks(weapon: int) -> bool:
	return WeaponRules.base(weapon) == WeaponRules.Weapon.DEADLINE


## How much of the bar of a zombie of this [param kind] one laser fills in [param delta] s.
static func filled(kind: ZombieKinds.Kind, delta: float) -> float:
	return delta / FILL_TIMES[kind]


## The bar after [param delta] s more with no laser, [param idle] s after the last one let go: it
## waits, and then empties little by little (N167-A).
static func emptied(fill: float, idle: float, delta: float) -> float:
	if idle < HOLD_TIME:
		return fill
	return maxf(0.0, fill - delta / EMPTY_TIME)


## True when the laser that leaves [param origin], with the crosshair along [param forward],
## gets a body at [param point], up to [param degrees] away from the crosshair, counting how
## thick the body is. The walls are not known here.
static func reaches(origin: Vector3, forward: Vector3, point: Vector3, degrees: float) -> bool:
	if origin.distance_to(point) > RANGE:
		return false
	return off_by(origin, forward, point) <= deg_to_rad(degrees)


## How far the crosshair is from a body at [param point], in radians: 0 when it is on it.
static func off_by(origin: Vector3, forward: Vector3, point: Vector3) -> float:
	var line := point - origin
	var distance := line.length()
	if distance <= DeployRules.BODY_RADIUS:
		return 0.0
	return maxf(0.0, forward.angle_to(line) - asin(DeployRules.BODY_RADIUS / distance))


## The body the laser picks among [param points], all within reach: the closest to the
## crosshair and, with more than one under it, the one in front. -1 with none.
static func pick(origin: Vector3, forward: Vector3, points: Array[Vector3]) -> int:
	var best := -1
	var best_score := Vector2.INF  # compared by the angle, then by the distance
	for index in points.size():
		var point := points[index]
		var score := Vector2(off_by(origin, forward, point), origin.distance_to(point))
		if score < best_score:
			best = index
			best_score = score
	return best


## The damage of the blast to a zombie [param distance] m away (N168-A).
static func blast_damage(distance: float) -> int:
	if distance > BLAST_RADIUS:
		return 0
	return roundi(lerpf(BLAST_CENTER_DAMAGE, BLAST_EDGE_DAMAGE, distance / BLAST_RADIUS))


## s until the next beep: faster and faster as the bar fills (X218-A).
static func beep_wait(fill: float) -> float:
	return lerpf(SLOW_BEEP, FAST_BEEP, clampf(fill, 0.0, 1.0))


## Who filled the most of the bar and gets the money (G41-A): the key of the biggest of
## [param shares], the first one on a tie, or null with none.
static func biggest(shares: Dictionary) -> Variant:
	var best: Variant = null
	for who: Variant in shares:
		if best == null or shares[who] > shares[best]:
			best = who
	return best
