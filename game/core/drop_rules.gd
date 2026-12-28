class_name DropRules
extends RefCounted
## Pure rules for the guns on the floor (PES-39, F18-Ok): the gun in the hand falls when a new
## one takes its place (N39), thrown a little ahead (W14, W15-A), and anybody may pick it up
## (N41-A) for some time (N42-A), with the ammo it had (N43-A).

const LIFETIME := 30.0  # s on the floor; then it goes (N42-A)
const BLINK_TIME := 3.0  # s: it blinks at the end, to warn that it goes (N42-A)
const BLINK_PERIOD := 0.25  # s it shows, then the same hidden, as on the mystery box
const THROW_DISTANCE := 1.0  # m ahead of the feet (W15-A)
const THROW_TIME := 0.4  # s of the arc (W15-A)
const THROW_HEIGHT := 1.2  # m over the feet where the throw starts: the chest (W15-A)
const ARC_HEIGHT := 0.3  # m the arc goes up over the straight line, in the middle
const WALL_GAP := 0.3  # m before a wall, a closed door or the box, when one is in the way (W16-Ok)
const SPIN_SPEED := 90.0  # degrees per second of the gun lying on the floor (H20-Ok)


## True when the feet of the player are close enough to the gun on the floor, as by a wall gun
## (K13-Ok). The server adds a little [param slack], since the position comes from the owner.
static func can_pick(drop: Vector3, player: Vector3, slack := 0.0) -> bool:
	return drop.distance_to(player) <= WeaponRules.BUY_DISTANCE + slack


## The direction of the throw: where the player looks, on the floor plane only (W15-A).
static func throw_direction(forward: Vector3) -> Vector3:
	var flat := Vector3(forward.x, 0.0, forward.z)
	if flat.is_zero_approx():
		return Vector3.FORWARD
	return flat.normalized()


## How far ahead the gun falls when the first wall is [param wall_distance] m ahead, or
## [constant INF] with none: 1 m, or less, to stay [constant WALL_GAP] before it (W16-Ok).
static func throw_length(wall_distance: float) -> float:
	return clampf(wall_distance - WALL_GAP, 0.0, THROW_DISTANCE)


## Where the gun is [param time] s into the throw, from [param from] to [param to]: a short arc
## that ends on the floor at [constant THROW_TIME] (W15-A).
static func arc_position(from: Vector3, to: Vector3, time: float) -> Vector3:
	var progress := clampf(time / THROW_TIME, 0.0, 1.0)
	var lift := 4.0 * ARC_HEIGHT * progress * (1.0 - progress)
	return from.lerp(to, progress) + Vector3.UP * lift


## True while the gun on the floor shows, with [param time_left] s to go: it blinks in the last
## [constant BLINK_TIME] s (N42-A).
static func shows(time_left: float) -> bool:
	if time_left > BLINK_TIME:
		return true
	return floori(maxf(time_left, 0.0) / BLINK_PERIOD) % 2 == 1


## The key and the text by a gun on the floor (H20-Ok, N45-A, H28-A): "E" and "Pegar Escopeta ·
## 6 / 30", or "Você já tem a Escopeta" ("o Grampeador", H24-A), with no key, when [param owned].
## [param key] is the name of the key to interact (K24-Ok).
static func prompt(
	key: String, weapon: int, owned: bool, ammo: int, reserve: int
) -> PackedStringArray:
	var weapon_name := WeaponRules.weapon_name(weapon)
	if owned:
		return ["", "Você já tem %s" % WeaponRules.name_with_article(weapon)]
	var reserve_text := WeaponRules.reserve_text(reserve)
	return [key, "Pegar %s · %d / %s" % [weapon_name, ammo, reserve_text]]


## The ammo a player says her gun has, kept inside what the gun holds: the server does not
## know it (N43-A, L12-A). It is also what she takes of the ammo of a gun on the floor. The
## [param share] of her class is the one of [method WeaponRules.max_reserve].
## Returns (magazine, reserve).
static func clean_ammo(weapon: int, ammo: int, reserve: int, share := 1.0) -> Vector2i:
	var clean_magazine := clampi(ammo, 0, WeaponRules.magazine(weapon))
	var full := WeaponRules.max_reserve(weapon, share)
	if full == WeaponRules.INFINITE:
		return Vector2i(clean_magazine, WeaponRules.INFINITE)
	return Vector2i(clean_magazine, clampi(reserve, 0, full))
