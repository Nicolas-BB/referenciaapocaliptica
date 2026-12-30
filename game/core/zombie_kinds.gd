class_name ZombieKinds
extends RefCounted
## Pure rules for the kinds of zombie (RF-28, PES-41): the values of each one, and which ones
## come in each wave. The values are proposed, to be tuned by playing.

## The common one, the "Estagiário", who runs, the "Segurança", the tank (X187-A), the
## "Estufado", who bursts (E18, X190-A), the "Vulto", who only exists in the fog (X257; it was
## the "404", X238-A, and NOT_FOUND comes from there), the werewolf, rare, who leaps, and the dog,
## weak, who comes in a pack (RF-78).
enum Kind { COMMON, FAST, TANK, BLOATED, NOT_FOUND, WEREWOLF, HOUND }

## "speed" is in m/s, and the one of the common grows with the waves (see [method speed]); over
## "run_from" m/s, it runs instead of walking; "health" is times the health of the common one in
## the same wave (N139-A); "damage" is per hit; "tear" is the s to tear off a board (N146-A);
## "flinch" is times the swing of a hit on the common one (N155-A); "pitch" is how high its voice
## is (X188-A). Only some have "interval", the s between two hits, for the ones with their own, and
## "tall", how high the body goes, times the one of a standing zombie.
const STATS := {
	Kind.COMMON:
	{
		"speed": ZombieRules.SPEED,
		"health": 1.0,
		"damage": 0,  # it grows with the waves, see [method damage]
		"tear": BarricadeRules.TEAR_TIME,
		"flinch": 1.0,
		"run_from": 2.5,  # it walks in waves 1 to 9, and runs from the tenth on (N371-Ok)
		"pitch": 1.0,
	},
	Kind.FAST:
	{
		"speed": 6.5,  # N241-A
		"health": 0.5,  # N139-A
		"damage": 15,  # N140-A
		"tear": BarricadeRules.TEAR_TIME,
		"flinch": 1.0,
		"run_from": 1.0,
		"pitch": 1.25,
	},
	Kind.TANK:
	{
		"speed": 1.5,  # N242-A
		"health": 4.0,  # N143-A
		"damage": 50,  # N144-A
		"tear": 0.75,
		"flinch": 1.0 / 3.0,
		"run_from": INF,
		"pitch": 0.75,  # X193-A
	},
	Kind.BLOATED:
	{
		"speed": 2.5,  # N243-A
		"health": 1.0,  # N152-A
		"damage": 0,  # it never hits: it bursts, see BlastRules
		"tear": BarricadeRules.TEAR_TIME,  # N154-A
		"flinch": 1.0,
		"run_from": INF,
		"pitch": 0.9,  # X198-A
	},
	Kind.NOT_FOUND:
	{
		"speed": 10.0,  # N240-A
		"health": 0.5,  # N220-A
		"damage": 40,  # N240-A
		"tear": BarricadeRules.TEAR_TIME,  # it never gets to one
		"flinch": 1.0,
		"run_from": 1.0,
		"pitch": 0.6,
	},
	Kind.WEREWOLF:
	{
		"speed": 7.5,  # N338-A: faster than who walks, slower than who runs
		"health": 6.0,  # N337-A
		"damage": 30,  # of the claws (N340-A); the one of the leap is in LeapRules
		"tear": 0.75,  # N341-A
		"flinch": 1.0 / 3.0,
		"run_from": 1.0,
		"pitch": 0.7,
	},
	Kind.HOUND:
	{
		"speed": 8.0,  # N347-A: faster than who walks, slower than who runs
		"health": 1.0 / 3.0,  # N346-A
		"damage": 10,  # N348-A
		"interval": 0.7,  # N348-A
		"tear": BarricadeRules.TEAR_TIME,  # N349-A
		"flinch": 1.0,
		"run_from": 2.0,
		"pitch": 1.0,
		"tall": 0.55,
	},
}

## The fast ones take the place of common ones from this wave on (N141-A).
const FAST_FIRST_WAVE := 4
const FAST_FIRST_PERCENT := 20  # % of that wave
const FAST_PERCENT_STEP := 5  # % more in each wave
const FAST_MAX_PERCENT := 40
## The tanks too: one in this wave, and one more every TANK_WAVE_STEP waves (N145-A).
const TANK_FIRST_WAVE := 7
const TANK_WAVE_STEP := 3
## The ones that burst too, always the same share of the wave (N153-A).
const BLOATED_FIRST_WAVE := 5
const BLOATED_PERCENT := 10
## Only one werewolf, in this wave and in one of every WEREWOLF_WAVE_STEP after it (N336-A).
const WEREWOLF_FIRST_WAVE := 10
const WEREWOLF_WAVE_STEP := 3
## A pack of dogs, in this wave and in one of every HOUND_WAVE_STEP after it: never in the ones of
## the werewolf (N343-A).
const HOUND_FIRST_WAVE := 8
const HOUND_WAVE_STEP := 3
const HOUND_PACK := 4  # with one player (N344-A)
const HOUNDS_PER_EXTRA_PLAYER := 2  # (N344-A)


## The m/s of [param kind] in [param wave]: only the common one gets faster (N226-A).
static func speed(kind: Kind, wave := 1) -> float:
	return ZombieRules.common_speed(wave) if kind == Kind.COMMON else STATS[kind].speed


## What a hit of [param kind] takes in [param wave]: only the common one gets stronger (N262-A).
static func damage(kind: Kind, wave := 1) -> int:
	return HealthRules.zombie_damage(wave) if kind == Kind.COMMON else STATS[kind].damage


static func tear_time(kind: Kind) -> float:
	return STATS[kind].tear


static func flinch(kind: Kind) -> float:
	return STATS[kind].flinch


static func run_from(kind: Kind) -> float:
	return STATS[kind].run_from


static func pitch(kind: Kind) -> float:
	return STATS[kind].pitch


## The s between two hits of [param kind] on somebody within its reach.
static func attack_interval(kind: Kind) -> float:
	return STATS[kind].get("interval", HealthRules.ATTACK_INTERVAL)


## How high the body of [param kind] goes, times the one of a standing zombie: whoever aims at a
## height over its feet aims this much lower.
static func tall(kind: Kind) -> float:
	return STATS[kind].get("tall", 1.0)


## True when [param kind] comes in a pack, all together after the same player (N345-A), and barks.
static func hunts_in_pack(kind: Kind) -> bool:
	return kind == Kind.HOUND


## True when [param kind] bursts instead of hitting (N148-A).
static func bursts(kind: Kind) -> bool:
	return kind == Kind.BLOATED


## True when [param kind] is extra: it does not count for the wave, pays nothing and leaves no
## power-up (N221-A).
static func is_extra(kind: Kind) -> bool:
	return kind == Kind.NOT_FOUND


## True when [param kind] howls, leaps over the players, and is worth a lot dead: more money and
## always a power-up (N339-A, N342-A).
static func leaps(kind: Kind) -> bool:
	return kind == Kind.WEREWOLF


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


## How many tanks come in [param wave] with [param players] players: they grow with the group
## as the total of the wave does, rounded down (N145-A).
static func tank_count(wave: int, players: int) -> int:
	if wave < TANK_FIRST_WAVE:
		return 0
	@warning_ignore("integer_division")
	var alone := 1 + (wave - TANK_FIRST_WAVE) / TANK_WAVE_STEP
	return floori(alone * WaveRules.group_factor(players))


## How many of the [param total] zombies of [param wave] burst, rounded down (N153-A).
static func bloated_count(wave: int, total: int) -> int:
	if wave < BLOATED_FIRST_WAVE:
		return 0
	@warning_ignore("integer_division")
	return total * BLOATED_PERCENT / 100


## How many werewolves come in [param wave], the same for any group: 1 in the waves 10, 13, 16...
## (N336-A).
static func werewolf_count(wave: int) -> int:
	if wave < WEREWOLF_FIRST_WAVE or (wave - WEREWOLF_FIRST_WAVE) % WEREWOLF_WAVE_STEP != 0:
		return 0
	return 1


## How many dogs come in [param wave] with [param players] players: a whole pack in the waves 8, 11,
## 14... (N343-A, N344-A).
static func hound_count(wave: int, players: int) -> int:
	if wave < HOUND_FIRST_WAVE or (wave - HOUND_FIRST_WAVE) % HOUND_WAVE_STEP != 0:
		return 0
	return HOUND_PACK + HOUNDS_PER_EXTRA_PLAYER * (maxi(players, 1) - 1)


## How many of the next ones of [param lineup] come all together: the dogs in a row at its start,
## or 1 for any other.
static func pack_size(lineup: Array[Kind]) -> int:
	var size := 0
	while size < lineup.size() and hunts_in_pack(lineup[size]):
		size += 1
	return maxi(size, 1)


## The kind of each zombie of [param wave] with [param players] players, in the order they
## come: the fast ones, the ones that burst and the werewolf are drawn among the common ones, and
## the tanks come only in the second half of the wave (N147-A, N153-A). The dogs come one after the
## other, in the second quarter of it.
static func lineup(wave: int, players: int) -> Array[Kind]:
	var hounds := hound_count(wave, players)
	var all := WaveRules.total(wave, players)
	var total := all - hounds
	var tanks := tank_count(wave, players)
	var kinds: Array[Kind] = []
	kinds.resize(total - tanks)
	kinds.fill(Kind.COMMON)
	var fast := fast_count(wave, all)
	for index in fast:
		kinds[index] = Kind.FAST
	for index in bloated_count(wave, all):
		kinds[fast + index] = Kind.BLOATED
	for index in werewolf_count(wave):
		kinds[-1 - index] = Kind.WEREWOLF
	kinds.shuffle()
	var places := range(ceili(total / 2.0), total)
	places.shuffle()
	places = places.slice(0, tanks)
	places.sort()  # from the first on, so each one lands exactly on its place
	for place: int in places:
		kinds.insert(place, Kind.TANK)
	@warning_ignore("integer_division")
	var den := randi_range(total / 4, total / 2)
	for hound in hounds:
		kinds.insert(den, Kind.HOUND)
	return kinds
