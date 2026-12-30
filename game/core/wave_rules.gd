class_name WaveRules
extends RefCounted
## Pure rules for the waves of M3 (N19-A, F11-A). Only the server applies them (L15-A).
## The values are proposed, to be tuned by playing.

const FIRST_TOTAL := 6  # zombies in wave 1 with one player (N369-Ok)
const TOTAL_STEP := 3  # more zombies in each wave (N369-Ok)
const EXTRA_PLAYER_FACTOR := 0.5  # the total grows by half of it for each extra player (Z23-A)
const FIRST_ALIVE_LIMIT := 8  # zombies alive at the same time with one player (N370-Ok)
const ALIVE_PER_EXTRA_PLAYER := 1  # (N370-Ok)
const SPAWN_INTERVAL := 0.5  # s between two zombies (N227-A)
const HEALTH_STEP := 10  # more zombie health in each wave (N228-A)
const PAUSE_TIME := 10.0  # s between two waves, and before wave 1 (N20-A)
const OCCUPIED_DISTANCE := 1.0  # m: a spawn point with a zombie closer than this is taken (Z28-A)


## How many zombies [param wave] has with [param players] players (Z22-A, Z23-A).
static func total(wave: int, players: int) -> int:
	var base := FIRST_TOTAL + TOTAL_STEP * (wave - 1)
	return floori(base * group_factor(players))


## How many times bigger a wave is with [param players] players than with one (Z23-A).
static func group_factor(players: int) -> float:
	return 1.0 + EXTRA_PLAYER_FACTOR * (maxi(players, 1) - 1)


## How many zombies may be alive at the same time with [param players] players (N370-Ok).
static func alive_limit(players: int) -> int:
	return FIRST_ALIVE_LIMIT + ALIVE_PER_EXTRA_PLAYER * (maxi(players, 1) - 1)


## The health of each zombie of [param wave]: [constant WeaponRules.ZOMBIE_HEALTH] in wave 1, then
## [constant HEALTH_STEP] more in each wave (N228-A).
static func zombie_health(wave: int) -> int:
	return WeaponRules.ZOMBIE_HEALTH + HEALTH_STEP * (wave - 1)


## The indexes of the spawn points with no zombie closer than [constant OCCUPIED_DISTANCE]
## (Z28-A).
static func free_points(points: Array[Vector3], zombies: Array[Vector3]) -> Array[int]:
	var free: Array[int] = []
	for index in points.size():
		var taken := false
		for zombie in zombies:
			if points[index].distance_to(zombie) < OCCUPIED_DISTANCE:
				taken = true
				break
		if not taken:
			free.append(index)
	return free


## The wave shown on the end screen (H9-A). During the pause, [param wave] is already the
## next one, which nobody fought yet, so it is the one before.
static func reached_wave(wave: int, fighting: bool) -> int:
	return wave if fighting else maxi(1, wave - 1)
