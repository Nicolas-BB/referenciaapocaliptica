class_name ZombieKinds
extends RefCounted
## Pure rules for the kinds of zombie (RF-28, PES-41): the values of each one, and which ones
## come in each wave. The values are proposed, to be tuned by playing.

## The common one, and the "Estagiário", who runs (X187-A).
enum Kind { COMMON, FAST }

## "speed" is in m/s; "health" is times the health of the common one in the same wave (N139-A);
## "damage" is per hit; "pitch" is how high its voice is (X188-A).
const STATS := {
	Kind.COMMON:
	{
		"speed": ZombieRules.SPEED,
		"health": 1.0,
		"damage": HealthRules.ZOMBIE_DAMAGE,
		"runs": false,
		"pitch": 1.0,
	},
	Kind.FAST:
	{
		"speed": 4.0,  # N138-A
		"health": 0.5,  # N139-A
		"damage": 15,  # N140-A
		"runs": true,
		"pitch": 1.25,
	},
}

## The fast ones take the place of common ones from this wave on (N141-A).
const FAST_FIRST_WAVE := 4
const FAST_FIRST_PERCENT := 20  # % of that wave
const FAST_PERCENT_STEP := 5  # % more in each wave
const FAST_MAX_PERCENT := 40


static func speed(kind: Kind) -> float:
	return STATS[kind].speed


static func damage(kind: Kind) -> int:
	return STATS[kind].damage


static func runs(kind: Kind) -> bool:
	return STATS[kind].runs


static func pitch(kind: Kind) -> float:
	return STATS[kind].pitch


## The health of a zombie of [param kind] in [param wave]: it grows with the common one.
static func health(kind: Kind, wave: int) -> int:
	return roundi(WaveRules.zombie_health(wave) * STATS[kind].health)


## How many of the [param total] zombies of [param wave] are fast, rounded down (N141-A).
static func fast_count(wave: int, total: int) -> int:
	if wave < FAST_FIRST_WAVE:
		return 0
	var percent := FAST_FIRST_PERCENT + FAST_PERCENT_STEP * (wave - FAST_FIRST_WAVE)
	@warning_ignore("integer_division")
	return total * mini(percent, FAST_MAX_PERCENT) / 100


## The kind of each of the [param total] zombies of [param wave], in the order they come: the
## fast ones are drawn among the common ones (N147-A).
static func lineup(wave: int, total: int) -> Array[Kind]:
	var kinds: Array[Kind] = []
	kinds.resize(total)
	kinds.fill(Kind.COMMON)
	for index in fast_count(wave, total):
		kinds[index] = Kind.FAST
	kinds.shuffle()
	return kinds
