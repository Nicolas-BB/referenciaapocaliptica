class_name SoundRules
extends RefCounted
## Pure rules for the sounds of the zombies and the players (PES-60, part 2). Every PC plays
## them from what already reaches it: nothing new goes over the network (L25-A).

const MOAN_MIN_WAIT := 4.0  # s between two moans of a zombie, drawn between both (N102-A)
const MOAN_MAX_WAIT := 10.0
const MAX_MOANS := 6  # zombies moaning at once on one PC (N103-A)
const ZOMBIE_RANGE := 25.0  # m: how far a zombie is heard (N104-A)
const PLAYER_RANGE := 40.0  # m: the hit, the fall and the revive of a colleague (N108-B)
const STEP_DISTANCE := 2.0  # m walked on the floor for each step (N105-A)
const STEP_RANGE := 15.0  # m: how far the steps of a colleague are heard (N107-A)
const CROUCHED_STEP_DB := -8.0  # crouched, a step is this much softer (N106-A)
const DEATH_DB := -6.0  # the last moan of a zombie is this much softer, under the kill (X172-A)
## Crouched and faster than crouched walking by this much (m/s) is a slide: no steps.
const SLIDE_MARGIN := 0.5
## A move longer than this (m) in one frame is a jump of place (respawn, bus): not walked.
const TELEPORT := 1.0


## The seconds until the next moan of a zombie, for a [param roll] from 0 to 1.
static func moan_wait(roll: float) -> float:
	return lerpf(MOAN_MIN_WAIT, MOAN_MAX_WAIT, clampf(roll, 0.0, 1.0))


## True when one more zombie may moan, with [param moaning] already moaning on this PC.
static func can_moan(moaning: int) -> bool:
	return moaning < MAX_MOANS


## True when the health going from [param before] to [param after] is a hit (X154-A).
## Going up is the regen or a new match.
static func is_hit(before: int, after: int) -> bool:
	return after < before


## True when the state going from [param before] to [param after] is a fall (X155-A).
static func fell(before: int, after: int) -> bool:
	return before == DownRules.State.STANDING and after == DownRules.State.DOWN


## True when the state going from [param before] to [param after] is a revive (X155-A).
static func revived(before: int, after: int) -> bool:
	return before == DownRules.State.DOWN and after == DownRules.State.STANDING


## True while the heart beats for the owner: low health, standing or down (X156-A, X159-A).
## A spectator has no heart.
static func heart_beats(health: int, state: int) -> bool:
	return state != DownRules.State.SPECTATOR and HealthRules.is_low(health)


## True when a player moving over the floor at [param speed] m/s takes steps: not in the
## air, and not sliding (X157-A).
static func takes_steps(airborne: bool, crouched: bool, speed: float) -> bool:
	if airborne:
		return false
	return not (crouched and speed > Movement.CROUCH_SPEED + SLIDE_MARGIN)


## The meters walked since the last step, after [param moved] meters more in one frame.
static func walked(so_far: float, moved: float) -> float:
	if moved > TELEPORT:
		return so_far
	return so_far + moved


## The volume of a step, in dB over the normal one (N106-A).
static func step_db(crouched: bool) -> float:
	return CROUCHED_STEP_DB if crouched else 0.0
