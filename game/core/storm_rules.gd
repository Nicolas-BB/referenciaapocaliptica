class_name StormRules
extends RefCounted
## Pure rules of the storm outside (X114-A), with tests: in which waves it rains (W67-A), when the
## lightning comes, how its light rises and fades, when its thunder comes and how far the rain is
## heard.

const RAIN_CHANCE := 0.3  # of each wave (W67-A)
const FIRST_RAINY_WAVE := 2  # the first wave is always dry (W93-A)
const RAIN_FADE := 5.0  # s for the rain to come and to go (W91-A)

const MIN_WAIT := 20.0  # s between two flashes of lightning (X121-A), only in the rain (W92-A)
const MAX_WAIT := 45.0
const MIN_THUNDER_DELAY := 1.0  # s from the lightning to its thunder (N122-A)
const MAX_THUNDER_DELAY := 3.0
const MIN_DRY_WAIT := 45.0  # s between two thunders from far away, with no rain (W92-A)
const MAX_DRY_WAIT := 90.0
const DRY_THUNDER_DB := -14.0  # so far away that nobody sees its light
const RAIN_RANGE := 25.0  # m: how far the rain is heard (N121-A)
const RAIN_UNIT_SIZE := 4.0  # m: full volume up to here, then softer up to RAIN_RANGE

## The light of one lightning: the second and how much light there is then (0 to 1). It rises
## only once: with the lamp that fails at the same time, the hall still stays inside
## [constant LampRules.MAX_FLASHES_PER_SECOND].
const FLASH: Array[Vector2] = [
	Vector2(0.0, 0.0),
	Vector2(0.06, 1.0),
	Vector2(0.18, 0.55),
	Vector2(0.35, 0.5),
	Vector2(0.9, 0.0),
]


## True when it rains in the wave [param wave], for a [param roll] from 0 to 1.
static func rains(wave: int, roll: float) -> bool:
	return wave >= FIRST_RAINY_WAVE and roll < RAIN_CHANCE


## The seconds until the next lightning or, with no rain, the next thunder from far away, for a
## [param roll] from 0 to 1.
static func wait(raining: bool, roll: float) -> float:
	if raining:
		return lerpf(MIN_WAIT, MAX_WAIT, roll)
	return lerpf(MIN_DRY_WAIT, MAX_DRY_WAIT, roll)


## How long the light of a lightning lasts.
static func flash_seconds() -> float:
	return FLASH[-1].x


## The seconds from a lightning to its thunder, for a [param roll] from 0 to 1 (N122-A).
static func thunder_delay(roll: float) -> float:
	return lerpf(MIN_THUNDER_DELAY, MAX_THUNDER_DELAY, clampf(roll, 0.0, 1.0))


## Where the rain number [param index] of [param count] starts in a sound of [param length] s:
## apart from the others, so that they do not sound as one.
static func rain_start(index: int, count: int, length: float) -> float:
	return length * index / count


## How much light there is (0 to 1), this many seconds after the lightning.
static func light(seconds: float) -> float:
	for i in range(1, FLASH.size()):
		var from := FLASH[i - 1]
		var to := FLASH[i]
		if seconds >= from.x and seconds < to.x:
			return remap(seconds, from.x, to.x, from.y, to.y)
	return 0.0
