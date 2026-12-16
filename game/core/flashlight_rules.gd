class_name FlashlightRules
extends RefCounted
## Pure rules of the flashlight (RF-54), with tests. It has no battery (N91-A), and the zombies
## do not see it (N94-A).

const OWN_RANGE := 14.0  # m (N93-A)
const OTHERS_RANGE := 8.0  # m: with no shadow, the light of a colleague crosses walls (N93-A)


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
