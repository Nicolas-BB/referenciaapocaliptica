class_name GrenadeRules
extends RefCounted
## Pure rules for the grenades of the Launcher, the "Rojão" (G50-A): the arc in the air and the
## blast where they touch something. The server follows each one and decides; the other PCs only
## draw it along the same arc. The blast never hurts a player. The speed, the fall and the size of
## the bodies are proposed, to be tuned by playing.

const SPEED := 30.0  # m/s out of the gun
const GRAVITY := 14.0  # m/s²
const MAX_TIME := 5.0  # s: one that touched nothing bursts in the air
const RADIUS := 3.5  # m of the blast (G50-A)
const EDGE_DAMAGE := 60  # at RADIUS, from the damage of the gun in the middle (G50-A)
const LIFT := 0.1  # m from what it touched, for the walls around not to hide the blast
const BODY_HEIGHT := 1.8  # m of a zombie: the blast counts from the closest point of its body
const BODY_RADIUS := 0.35  # m
const CHEST := 1.0  # m over the feet: a wall between it and the blast stops it


## True when [param weapon] throws grenades in the place of tracing lines.
static func throws(weapon: int) -> bool:
	return WeaponRules.base(weapon) == WeaponRules.Weapon.LAUNCHER


## Where a grenade is [param time] s after it left [param origin] along [param direction].
static func place(origin: Vector3, direction: Vector3, time: float) -> Vector3:
	return origin + direction * SPEED * time + Vector3.DOWN * GRAVITY * time * time / 2.0


## m from a blast at [param point] to the body of a zombie with the feet at [param feet].
static func distance(point: Vector3, feet: Vector3) -> float:
	var closest := Vector3(feet.x, clampf(point.y, feet.y, feet.y + BODY_HEIGHT), feet.z)
	return maxf(0.0, point.distance_to(closest) - BODY_RADIUS)


## The damage of [param weapon], upgraded or not, to a body [param away] m from the blast.
static func damage(away: float, weapon: int) -> int:
	if away > RADIUS:
		return 0
	var center := WeaponRules.damage(false, WeaponRules.base(weapon))
	var amount := roundi(lerpf(center, EDGE_DAMAGE, away / RADIUS))
	return amount * UpgradeRules.DAMAGE if WeaponRules.is_upgraded(weapon) else amount
