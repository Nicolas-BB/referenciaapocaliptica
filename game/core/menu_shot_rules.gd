class_name MenuShotRules
extends RefCounted
## Pure rules for the tour of the camera behind the main menu (X133-C, X135-A, X137-Ok), with
## tests: short shots one after another, the camera moving slowly in each one, the screen going
## dark between them, and back to the first shot after the last.

const SHOT_SECONDS := 12.0  # s of each shot
const SPEED := 0.3  # m/s of the camera
const FADE_SECONDS := 0.5  # s to go dark at the end of a shot, and again to come back


## The shot on the screen [param time] s after the tour started, out of [param count] shots.
static func shot(time: float, count: int) -> int:
	return int(floorf(maxf(time, 0.0) / SHOT_SECONDS)) % maxi(count, 1)


## How far the camera has moved, in m, [param time] s after the tour started.
static func travel(time: float) -> float:
	return fmod(maxf(time, 0.0), SHOT_SECONDS) * SPEED


## How dark the screen is, from 0 (clear) to 1 (black), [param time] s after the tour started.
## Dark at the start and at the end of every shot.
static func darkness(time: float) -> float:
	var inside := fmod(maxf(time, 0.0), SHOT_SECONDS)
	var edge := minf(inside, SHOT_SECONDS - inside)
	return clampf(1.0 - edge / FADE_SECONDS, 0.0, 1.0)
