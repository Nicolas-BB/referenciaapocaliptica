class_name BlastRules
extends RefCounted
## Pure rules for the blast of the "Estufado", the zombie that bursts (E18, PES-41). Only the
## server applies the damage; every PC works out how swollen the belly is. The values are
## proposed, to be tuned by playing.

const FUSE_TIME := 1.0  # s swelling, from reaching the player to the blast (N148-A)
const RADIUS := 3.0  # m (N149-A)
const CENTER_DAMAGE := 80  # (N149-A)
const EDGE_DAMAGE := 20  # at RADIUS; beyond it, nothing (N149-A)
const HEIGHT := 1.0  # m over the feet: a wall between the two at this height stops it (N158-A)


## The damage to someone [param distance] m away from the feet of the zombie (N149-A).
static func damage(distance: float) -> int:
	if distance > RADIUS:
		return 0
	return roundi(lerpf(CENTER_DAMAGE, EDGE_DAMAGE, distance / RADIUS))


## How swollen the belly is [param time] s after it began, from 0 to 1.
static func swelling(time: float) -> float:
	return smoothstep(0.0, FUSE_TIME, time)
