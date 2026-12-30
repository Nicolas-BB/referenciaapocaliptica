class_name FabianoRules
extends RefCounted
## Pure rules for the fight against Fabiano (RF-35), in three phases (N300-A), with a shield that
## falls when the group breaks the three power boxes (N301-A). The points are in the space of the
## fight: the origin is on the ground, in the middle of the fence.

## What he is doing. RISE: he stands still, throwing sparks, before each phase (N365-A). READY,
## THROW and SHOCK: he gets ready for the move. DIZZY: he ran into something (N361-A).
enum State { OFF, RISE, WALK, READY, CHARGE, DIZZY, THROW, SHOCK, DEAD }
enum Move { CHARGE, THROW, SHOCK }

const PHASES := 3
const HEALTH := 9000  # with one player (N308-A)
const HEALTH_EXTRA := 6000  # more for each other player
const SPEED: Array[float] = [3.5, 4.0, 4.5]  # m/s, by phase (N358-A)
const GAP: Array[float] = [5.0, 4.0, 3.0]  # s of walking before each move (N359-A)
const RISE_TIME := 3.0  # s (N365-A)
const PHOTO_TIME := 3.0  # s the photo stops him (N311-A)
const TALL := 2.5  # m (X277-A)

const STOP := 1.3  # m from the player he walks to
const SLAP_REACH := 2.0  # m, on the ground
const SLAP_HEIGHT := 2.0  # m up or down that a slap, or the charge, still gets
const SLAP_DAMAGE := 20  # (N360-A)
const SLAP_GAP := 1.0  # s, also before the first one
const SLAP_WARNING := 0.4  # s close to him before the first slap

const READY_TIME := 1.0  # s before he runs (N361-A)
const LOCKED := 0.25  # s, the last ones: he no longer turns, so there is time to step aside
const CHARGE_SPEED := 12.0  # m/s
const CHARGE_TIME := 2.2  # s at most, from one side of the fence to the other
const CHARGE_DAMAGE := 40  # (N310-A)
const CHARGE_REACH := 1.3  # m from the middle of him
const DIZZY_TIME := 2.0  # s
const CRASH := 0.6  # how straight he must run into a wall, from 0 to 1

const THROW_TIME := 0.7  # s before the first one leaves his hands
const THROW_GAP := 0.6  # s from one to the next
const THROW_SPEED := 15.0  # m/s (N362-A)
const THROW_DAMAGE := 25  # (N310-A)
const THROW_RADIUS := 2.0  # m from where it falls
const THROW_FROM := 2.3  # m from the ground
const THROW_LEAST := 0.5  # s in the air, at least, to be seen
const THROW_ARC := 0.12  # m up, for each m to the target

const SHOCK_TIME := 0.8  # s with his hands on the ground
const SHOCK_WARNING := 1.5  # s from the light on the ground to the shock (N363-A)
const SHOCK_DAMAGE := 35  # (N310-A)
const SHOCK_RADIUS := 3.0  # m
const SHOCK_MORE := 3  # circles, besides the ones under the players
const HIT_HEIGHT := 1.5  # m up: a jump does not save anybody

const BOXES := 3
const BOX_HEALTH := 400  # with one player (N364-A)
const BOX_HEALTH_EXTRA := 200
const BOX_AWAY := 10.0  # m from the tower
const BOX_SWAY := 0.5  # radians to each side of its third of the circle
const SHIELD_DOWN := 15.0  # s (N309-A)

const ZOMBIES := 4  # alive, with one player (N367-A)
const ZOMBIES_EXTRA := 1
const ZOMBIE_GAP := 4.0  # s from one to the next

const PRIZE := 5000  # to each one (N312-A)
const LIES := 5.0  # s on the ground, defeated


static func full_health(players: int) -> int:
	return HEALTH + HEALTH_EXTRA * (maxi(players, 1) - 1)


static func box_health(players: int) -> int:
	return BOX_HEALTH + BOX_HEALTH_EXTRA * (maxi(players, 1) - 1)


static func zombies_alive(players: int) -> int:
	return ZOMBIES + ZOMBIES_EXTRA * (maxi(players, 1) - 1)


## The health left at the end of [param phase], from 0 on, out of [param full] (N308-A).
static func floor_of(phase: int, full: int) -> int:
	return roundi(full * (PHASES - 1 - phase) / float(PHASES))


## What is left of him after a hit of [param amount]: a phase never takes from the next one, since
## its shield comes back at once (N365-A).
static func after_hit(health: int, amount: int, phase: int, full: int) -> int:
	return maxi(floor_of(phase, full), health - amount)


## How full the part [param phase] of the bar is, from 0 to 1.
static func share(health: int, phase: int, full: int) -> float:
	var least := floor_of(phase, full)
	var most := floor_of(phase - 1, full)
	return clampf(inverse_lerp(least, most, health), 0.0, 1.0)


## The moves add up from one phase to the next (N359-A).
static func moves(phase: int) -> Array[Move]:
	var all: Array[Move] = [Move.CHARGE, Move.THROW, Move.SHOCK]
	return all.slice(0, phase + 1)


## The next move, for a [param roll] from 0 to 1: never the one he has just done, when there is
## another. [param last] is -1 before the first one.
static func next_move(phase: int, last: int, roll: float) -> Move:
	var choices := moves(phase)
	if choices.size() > 1 and last >= 0:
		choices.erase(last as Move)
	return choices[clampi(floori(roll * choices.size()), 0, choices.size() - 1)]


static func throws(phase: int) -> int:
	return 3 if phase == PHASES - 1 else 1


## s in the air to a place [param away] m from him.
static func flight(away: float) -> float:
	return maxf(THROW_LEAST, away / THROW_SPEED)


## Where the thing thrown is, [param part] of the way, from 0 to 1.
static func arc(from: Vector3, to: Vector3, part: float) -> Vector3:
	var up := from.distance_to(to) * THROW_ARC * 4.0 * part * (1.0 - part)
	return from.lerp(to, part) + Vector3.UP * up


## True when somebody with the feet at [param feet] is in a circle of [param radius] on the
## ground around [param middle].
static func is_hit(middle: Vector3, feet: Vector3, radius: float) -> bool:
	var away := Vector2(feet.x - middle.x, feet.z - middle.z).length()
	return away <= radius and absf(feet.y - middle.y) <= HIT_HEIGHT


static func is_near(him: Vector3, feet: Vector3, reach: float) -> bool:
	var away := Vector2(feet.x - him.x, feet.z - him.z).length()
	return away <= reach and absf(feet.y - him.y) <= SLAP_HEIGHT


## Where the box [param index] may be, around the tower, for a [param roll] from 0 to 1 and the
## [param turn] of all of them, in radians: each one in its third, so they are never together.
static func box_spot(index: int, turn: float, roll: float) -> Vector3:
	var angle := turn + index * TAU / BOXES + lerpf(-BOX_SWAY, BOX_SWAY, roll)
	return Vector3.BACK.rotated(Vector3.UP, angle) * BOX_AWAY


## True when he ran straight into a wall whose face looks at [param normal].
static func crashes(way: Vector3, normal: Vector3) -> bool:
	return -way.dot(normal) >= CRASH
