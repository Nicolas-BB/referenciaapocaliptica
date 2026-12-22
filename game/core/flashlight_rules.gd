class_name FlashlightRules
extends RefCounted
## Pure rules of the flashlight (RF-54), with tests. It has no battery (N91-A), and the zombies
## do not see it (N94-A).

const OWN_RANGE := 14.0  # m (N93-A)
const OTHERS_RANGE := 8.0  # m: with no shadow, the light of a colleague crosses walls (N93-A)
const CLICK_RANGE := 10.0  # m: how far the click of a colleague is heard (N124-A)
const CLICK_UNIT_SIZE := 3.0  # m: full volume up to here, like the steps
const QUIET_TIME := 1000  # ms after a colleague appears: what comes then is not a click


## True when the light going from [param before] to [param after] is a click to hear,
## [param age] ms after the player appeared on this PC. Right after joining a match, the light
## a colleague had already turned off comes as a change, and it is not one (N124-A).
static func clicks(before: bool, after: bool, is_mine: bool, age: int) -> bool:
	return before != after and (is_mine or age >= QUIET_TIME)


## True when the light of a player shows: turned on, standing or down. A spectator has no
## flashlight (N95-A).
static func is_lit(on: bool, state: int) -> bool:
	return on and state != DownRules.State.SPECTATOR


## How far the light goes: the own one, or the one of a colleague (N93-A).
static func light_range(is_mine: bool) -> float:
	return OWN_RANGE if is_mine else OTHERS_RANGE


## The height of the light over the feet, the same of the eyes (Q2-Ok, X12-A).
static func height(crouched: bool, state: int) -> float:
	if state == DownRules.State.DOWN:
		return DownRules.DOWN_CAMERA_HEIGHT
	return Movement.CROUCH_CAMERA_HEIGHT if crouched else Movement.STAND_CAMERA_HEIGHT
