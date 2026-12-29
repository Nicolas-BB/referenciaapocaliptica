class_name BulletRules
extends RefCounted
## Pure rules for the bullets of the real guns (G46-A), a bright line that crosses the air and a
## spark where it ends. They only show: the damage comes from the lines of the shot, at once.

const SPEED := 220.0  # m/s in the air
const LENGTH := 3.0  # m of the bright line
const SPARK_TIME := 0.09  # s


## True when [param weapon] fires bullets, with a fire at the end of the barrel.
static func fires(weapon: int) -> bool:
	return (
		weapon
		in [
			WeaponRules.Weapon.REVOLVER,
			WeaponRules.Weapon.SMG,
			WeaponRules.Weapon.RIFLE,
			WeaponRules.Weapon.DOUBLE_BARREL,
			WeaponRules.Weapon.SNIPER,
			WeaponRules.Weapon.HEAVY,
		]
	)


## The back and the front of the bright line, in m from the gun, [param time] s after the shot at
## something [param distance] m away. When both are at the end, the line is gone.
static func line(time: float, distance: float) -> Vector2:
	var front := time * SPEED
	return Vector2(clampf(front - LENGTH, 0.0, distance), minf(front, distance))


## s from the shot until the line is gone.
static func flight_time(distance: float) -> float:
	return (distance + LENGTH) / SPEED
