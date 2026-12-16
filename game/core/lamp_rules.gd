class_name LampRules
extends RefCounted
## Pure rules of the ceiling lamp that fails now and then (X115-A), with tests. Only for the
## looks: each PC runs its own, and nothing in the match depends on it.

## A light that flashes more than this can harm people with photosensitive epilepsy.
const MAX_FLASHES_PER_SECOND := 3

const MIN_WAIT := 6.0  # s of steady light between two failures
const MAX_WAIT := 14.0

## One failure, step by step: how long each step lasts (s) and how much light it has (0 to 1).
const FAILURE: Array[Vector2] = [
	Vector2(0.12, 0.2),
	Vector2(0.5, 1.0),
	Vector2(0.15, 0.1),
	Vector2(0.45, 0.8),
	Vector2(0.9, 0.0),
]


## How long a whole failure lasts.
static func failure_seconds() -> float:
	var total := 0.0
	for step in FAILURE:
		total += step.x
	return total


## How much light the lamp has (0 to 1), this many seconds into a failure. Before and after it,
## the light is steady.
static func light(seconds: float) -> float:
	if seconds < 0.0:
		return 1.0
	var end := 0.0
	for step in FAILURE:
		end += step.x
		if seconds < end:
			return step.y
	return 1.0
