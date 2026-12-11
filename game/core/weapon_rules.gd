class_name WeaponRules
extends RefCounted
## Pure rules for the pistol and the zombie health of M2 (Z3-Ok).
## The PC that shoots counts ammo, rate and spread; the server only applies the damage (L12-A).
## The values are proposed, to be tuned by playing.

const ZOMBIE_HEALTH := 100  # G3-B
const DAMAGE := 25  # per shot: 4 to the body, 2 to the head (G3-B)
const HEADSHOT_MULTIPLIER := 2  # G4-A
const HEAD_HEIGHT := 1.5  # m above the feet: the top 30 cm of the capsule is the head (G4-A)
const SHOT_INTERVAL := 0.15  # s, the shortest time between two shots, one per click (G5-A)
const MAGAZINE := 12  # shots; the reserve is endless in M2 (G6-A)
const RELOAD_TIME := 1.5  # s (G6-A)
const HIP_SPREAD_DEG := 1.5  # degrees around the crosshair when not aiming; 0 aiming (G7-A)
const RANGE := 100.0  # m, more than the whole grey map
const AIM_FOV := 60.0  # degrees, vertical, while aiming (G8-A)
const AIM_TIME := 0.15  # s to go into the aim and out of it (G8-A, X10-A)
const AIM_SENSITIVITY := 0.8  # the mouse turns slower while aiming, like the zoom (G8-A)


## The damage of one shot: double on the head (G3-B, G4-A).
static func damage(headshot: bool) -> int:
	return DAMAGE * HEADSHOT_MULTIPLIER if headshot else DAMAGE


## True when the shot hit [param height] metres above the feet of a zombie or more (G4-A).
static func is_headshot(height: float) -> bool:
	return height >= HEAD_HEIGHT


## True when the pistol fires on a click: loaded, not reloading and not too soon (G5-A, G6-A).
static func can_shoot(ammo: int, reloading: bool, time_since_shot: float) -> bool:
	return ammo > 0 and not reloading and time_since_shot >= SHOT_INTERVAL


## True when R reloads: only with a magazine that is not full (G6-A).
static func can_reload(ammo: int, reloading: bool) -> bool:
	return ammo < MAGAZINE and not reloading


## True when a click on an empty magazine starts the reload by itself (G6-A).
static func reloads_on_click(ammo: int, reloading: bool) -> bool:
	return ammo <= 0 and not reloading


## The cone of the shot, in degrees: exact while aiming (G7-A).
static func spread_degrees(aiming: bool) -> float:
	return 0.0 if aiming else HIP_SPREAD_DEG


## A direction inside a cone of [param spread_deg] degrees around [param forward].
## [param roll_a] and [param roll_b] are random numbers from 0 to 1: the first one picks how
## far from the center, the second one to which side, so that every spot of the cone is as
## likely as any other.
static func spread_direction(
	forward: Vector3, spread_deg: float, roll_a: float, roll_b: float
) -> Vector3:
	var axis := forward.normalized()
	if spread_deg <= 0.0:
		return axis
	var max_cos := cos(deg_to_rad(spread_deg))
	var angle := acos(lerpf(1.0, max_cos, roll_a))
	var side := axis.cross(Vector3.UP)
	if side.is_zero_approx():
		side = axis.cross(Vector3.RIGHT)  # looking straight up or down
	side = side.normalized().rotated(axis, roll_b * TAU)
	return axis.rotated(side, angle)
