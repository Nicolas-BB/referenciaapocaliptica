class_name SiegeRules
extends RefCounted
## Pure rules for the siege by the tower (RF-34, N298-A): with the three things of Fabiano in the
## box, the group holds out inside the fence, which closes with electricity (N299-A), until he
## shows up.

## BOSS: the fight against him (RF-35), with the fence still closed.
enum Phase { OFF, FIGHT, ENDING, BOSS, DONE }

const TIME := 60.0  # s (N307-A)
const ENDING_TIME := 7.0  # s from the first lightning to Fabiano in the flesh (N357-A)
const STRIKES: Array[float] = [0.0, 1.4, 2.8]  # s of each lightning in the ending
const GHOST_AT := 2.8  # s: he comes with the last one
const GHOST_STAYS := 4.2  # s, until he takes the place of his ghost
const THUNDER_DELAY := 0.15  # s: the lightning is right there

const EDGE := 0.5  # m from the fence, at least, for it not to close on somebody
const RISE_EDGE := 1.0  # m from the fence, at least, for a zombie to come out of the ground
const COMEBACK := 6.0  # m from the middle: where the ones who were out come back (N356-A)

const TITLE := "RESISTA"
const START_TEXT := "Ligar a caixa"
const WAITING_TEXT := "Falta gente dentro da cerca"


## True when [param point], in the space of the siege, is at least [param edge] m inside the fence
## of [param radius] m.
static func is_inside(point: Vector3, radius: float, edge := 0.0) -> bool:
	return Vector2(point.x, point.z).length() <= radius - edge


## True when all of [param standing], the players on their feet, are inside (N354-A).
static func may_start(standing: Array[Vector3], radius: float) -> bool:
	return (
		not standing.is_empty()
		and standing.all(func(at: Vector3) -> bool: return is_inside(at, radius, EDGE))
	)


## True when one of [param standing] is still inside: with nobody there, the siege is lost.
static func is_held(standing: Array[Vector3], radius: float) -> bool:
	return standing.any(func(at: Vector3) -> bool: return is_inside(at, radius))


## How many lightnings have come, [param seconds] after the start of the ending.
static func strikes(seconds: float) -> int:
	return STRIKES.filter(func(at: float) -> bool: return at <= seconds).size()


## Where the player of the slot [param slot] comes back, in the space of the siege: each one on
## another side of the tower, looking at it.
static func comeback(slot: int) -> Transform3D:
	var at := Vector3.BACK.rotated(Vector3.UP, (slot + 0.5) * TAU / 4.0) * COMEBACK
	return Transform3D(Basis.looking_at(-at), at)
