class_name HealRules
extends RefCounted
## Pure rules for the skill of the Support, the healing beam (RF-80, E25-A): it sticks to a
## colleague and heals, with no need to keep aiming. With nobody in the crosshair, she heals
## herself, at half the pace (N317-A).

const RANGE := 10.0  # m (E25-A)
const RANGE_SLACK := 1.0  # m the server adds: the places it knows arrive a little late
const RATE := 20.0  # health per second (E25-A)
const SELF_RATE := 10.0  # health per second, on herself (N317-A)
const TIME := 6.0  # s, at most (E25-A)
const WAIT := 25.0  # s until the next one, after all of TIME (E25-A)
const AIM_DEG := 15.0  # degrees from the crosshair to the body, to start
const BLOCKED_TIME := 0.5  # s with a wall in between, or too far, before the beam lets go
const LIFT_TIME := 0.2  # s for the device to come up, and the same to go down
const CHEST := 1.2  # m over the feet, where the beam goes; crouched, a third less
const CROUCHED_CHEST := 0.8
const GAIN_TIME := 1.0  # s with the "+45" on the screen after the beam (H69-A)
const GAIN_FADE := 0.3  # s, the last ones, when it fades
const LIFE_FULL := Color(0.3, 0.9, 0.4)  # the bar of a colleague (H66-A)
const LIFE_HALF := Color(1.0, 0.8, 0.2)
const LIFE_LOW := Color(1.0, 0.2, 0.15)


static func has_beam(character: int) -> bool:
	return character == ClassRules.Class.SUPPORT


## The wait after [param used] s of healing: in proportion, so a short one costs little (N318-A).
static func wait_after(used: float) -> float:
	return WAIT * clampf(used / TIME, 0.0, 1.0)


## Health per second, on a colleague or [param on_herself].
static func rate(on_herself: bool) -> float:
	return SELF_RATE if on_herself else RATE


## The chest of a player with the feet at [param feet].
static func chest(feet: Vector3, crouched: bool) -> Vector3:
	return feet + Vector3.UP * (CROUCHED_CHEST if crouched else CHEST)


static func in_range(from: Vector3, to: Vector3, slack := 0.0) -> bool:
	return from.distance_to(to) <= RANGE + slack


## The index in [param chests], all within reach, of the one the closest to the crosshair, or -1
## with none near it: then she heals herself.
static func pick(origin: Vector3, forward: Vector3, chests: Array[Vector3]) -> int:
	var best := -1
	var best_angle := deg_to_rad(AIM_DEG)
	for index in chests.size():
		var angle := DeadlineRules.off_by(origin, forward, chests[index])
		if angle < best_angle:
			best = index
			best_angle = angle
	return best


## How much of the icon is dark, from 0, ready, to 1: it fills up during the wait, and empties
## while she heals (H64-A).
static func shade(healing: bool, used: float, wait_left: float) -> float:
	return clampf(used / TIME if healing else wait_left / WAIT, 0.0, 1.0)


## The color of the bar of a colleague with [param share] of her health, from 0 to 1: green, then
## yellow at half, then red (H66-A).
static func life_color(share: float) -> Color:
	if share >= 0.5:
		return LIFE_HALF.lerp(LIFE_FULL, minf(share * 2.0 - 1.0, 1.0))
	return LIFE_LOW.lerp(LIFE_HALF, maxf(share * 2.0, 0.0))


## How visible the "+45" is, from 0 to 1, with [param left] s to go (H69-A).
static func gain_alpha(left: float) -> float:
	return clampf(left / GAIN_FADE, 0.0, 1.0)
