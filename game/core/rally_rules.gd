class_name RallyRules
extends RefCounted
## Pure rules for the skill of the Sales, the war cry (RF-80, E25-A): everybody near enough at that
## moment, who cries too, does more damage for a while, wherever they go (N331-A). Two cries do not
## add up: the second one starts the time again (N333-A).

const RANGE := 10.0  # m (E25-A)
const POWER := 1.25  # times the damage (E25-A)
const TIME := 8.0  # s (E25-A)
const WAIT := 45.0  # s, from the cry (E25-A, N334-A)
const WAVE_TIME := 0.7  # s of the golden wave, from the feet to RANGE (X295-A)


static func can_cry(character: int) -> bool:
	return character == ClassRules.Class.SALES


## Through walls too (N331-A).
static func in_range(from: Vector3, to: Vector3) -> bool:
	return from.distance_to(to) <= RANGE


## The damage of a hit of [param amount] by a player with the bonus or not.
static func damage(amount: int, boosted: bool) -> int:
	return roundi(amount * POWER) if boosted else amount


## How much of the icon is dark, from 0, ready, to 1 (H64-A).
static func shade(wait_left: float) -> float:
	return clampf(wait_left / WAIT, 0.0, 1.0)


## How full the symbol of the bonus is, from 1 down to 0 (H72-A).
static func share_left(time_left: float) -> float:
	return clampf(time_left / TIME, 0.0, 1.0)


## The radius of the wave [param time] s after the cry: fast at first, and slower at the end.
static func wave_radius(time: float) -> float:
	var way := clampf(time / WAVE_TIME, 0.0, 1.0)
	return RANGE * (1.0 - pow(1.0 - way, 2.0))
