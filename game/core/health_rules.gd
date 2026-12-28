class_name HealthRules
extends RefCounted
## Pure rules for the health of the players and the attack of the zombies (Z3-Ok).
## Only the server applies them (L10-A). The values are proposed, to be tuned by playing,
## and are where the zombies start: the waves of M3 make them stronger (W3-Ok).

const PLAYER_HEALTH := 100  # with no coffee (B3-A); see CoffeeRules.max_health
const REGEN_DELAY := 8.0  # s without damage before the health comes back (N263-B; was 4, B3-A)
const REGEN_RATE := 10.0  # health per second: 100 in 10 s (N263-B; was 25, B3-A)
## Per hit of a common zombie, in waves 1, 2, 3... The last one goes on for ever, and starts when
## they begin to run (N262-A; was always 25, Z16-A).
const ZOMBIE_DAMAGE: Array[int] = [10, 10, 15, 15, 20, 25]
const ATTACK_INTERVAL := 1.0  # s between two hits (Z16-A)
const FIRST_ATTACK_DELAY := 0.5  # s from reaching the player to the first hit (Z16-A)
const ATTACK_REACH := 1.5  # m, sideways, between the zombie and the player (Z17-A)
const ATTACK_HEIGHT := 1.2  # m of height difference the hit still reaches (Z17-A)
const LOW_HEALTH := 30  # below it, the bar on the screen turns red (H27-B)


## True when the bar of [param health] shows the alert: red, with no blinking (H27-B).
static func is_low(health: int) -> bool:
	return health < LOW_HEALTH


## What a hit of a common zombie of [param wave] takes (N262-A).
static func zombie_damage(wave: int) -> int:
	return ZOMBIE_DAMAGE[clampi(wave, 1, ZOMBIE_DAMAGE.size()) - 1]


## The health left after a hit: never below zero.
static func after_damage(health: float, damage: int) -> float:
	return maxf(0.0, health - damage)


## The health after [param delta] seconds: it only comes back after [constant REGEN_DELAY]
## seconds without damage, at [constant REGEN_RATE] per second, up to [param full], which grows
## with the coffee (N237-A).
static func regenerated(
	health: float, time_since_damage: float, delta: float, full := PLAYER_HEALTH
) -> float:
	if time_since_damage < REGEN_DELAY:
		return health
	return minf(full, health + REGEN_RATE * delta)


## True when a zombie at [param zombie] reaches a player at [param player]: close enough
## sideways, and not too far above or below. Both are the positions of the feet (Z17-A).
static func can_reach(zombie: Vector3, player: Vector3) -> bool:
	var sideways := Vector2(player.x - zombie.x, player.z - zombie.z).length()
	return sideways <= ATTACK_REACH and absf(player.y - zombie.y) <= ATTACK_HEIGHT
