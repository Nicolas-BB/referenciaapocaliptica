class_name KillMarkRules
extends RefCounted
## Pure rules for the skull that marks a kill on the crosshair (PES-60, rounds 101 and 102):
## it is born big and see-through, shrinks to its size on the middle of the crosshair while it
## shows up, stays, and fades out at the end (H36, H40-B).

const TIME := 0.6  # s on the screen (H37-B)
const SIZE := 32.0  # px: the side of the skull at rest (H35-B)
const GROW := 2.0  # it is born this many times bigger (H40-B)
const DROP_TIME := 0.1  # s to shrink to SIZE while it shows up (H40-B)
const FADE_TIME := 0.2  # s at the end while it fades out (H40-B)


## The size of the skull, as a multiple of [constant SIZE], [param elapsed] seconds after the
## kill: from [constant GROW] down to 1 in [constant DROP_TIME], then 1.
static func scale_at(elapsed: float) -> float:
	return lerpf(GROW, 1.0, clampf(elapsed / DROP_TIME, 0.0, 1.0))


## How opaque the skull is, from 0 to 1, [param elapsed] seconds after the kill: it shows up
## while it shrinks, and fades out in the last [constant FADE_TIME].
static func alpha_at(elapsed: float) -> float:
	var appear := clampf(elapsed / DROP_TIME, 0.0, 1.0)
	var fade := clampf((TIME - elapsed) / FADE_TIME, 0.0, 1.0)
	return minf(appear, fade)


## True while the skull is on the screen, [param elapsed] seconds after the kill.
static func showing(elapsed: float) -> bool:
	return elapsed >= 0.0 and elapsed < TIME
