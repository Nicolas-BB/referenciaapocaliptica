class_name StormRules
extends RefCounted
## Pure rules of the storm outside (X114-A), with tests: when the lightning comes and how its
## light rises and fades.

const MIN_WAIT := 20.0  # s between two flashes of lightning (X121-A)
const MAX_WAIT := 45.0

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


## How long the light of a lightning lasts.
static func flash_seconds() -> float:
	return FLASH[-1].x


## How much light there is (0 to 1), this many seconds after the lightning.
static func light(seconds: float) -> float:
	for i in range(1, FLASH.size()):
		var from := FLASH[i - 1]
		var to := FLASH[i]
		if seconds >= from.x and seconds < to.x:
			return remap(seconds, from.x, to.x, from.y, to.y)
	return 0.0
