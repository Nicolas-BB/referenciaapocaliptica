class_name PostItRules
extends RefCounted
## Pure rules for the sticky notes of the Daily (PES-36, N72-C): each pellet of a shot shows as
## one. They only show: the damage comes from the lines of the shot, at once.

const SIZE := 0.12  # m, a little more than a real one (N76-B)
const SPEED := 80.0  # m/s in the air (N77-B)
const STICK_TIME := 5.0  # s on what it hit (N73-B)
const FADE_TIME := 0.5  # s, the last ones, to fade away (N73-B)
const MAX_COUNT := 200  # on each PC; past it, the oldest goes away (N75-A)
## Yellow, pink, green and blue (N72-C).
const COLORS: Array[Color] = [
	Color(1.0, 0.9, 0.3), Color(1.0, 0.45, 0.7), Color(0.5, 0.9, 0.45), Color(0.4, 0.75, 1.0)
]


## True when [param weapon] throws sticky notes instead of showing a flash (X86, N72-C).
static func throws(weapon: int) -> bool:
	return weapon == WeaponRules.Weapon.DAILY


## How much of the way a note has gone, from 0 to 1, [param time] s after the shot, to
## something [param distance] m away.
static func flight(time: float, distance: float) -> float:
	if distance <= 0.0:
		return 1.0
	return clampf(time * SPEED / distance, 0.0, 1.0)


## How much a note shows, from 1 to 0, [param time] s after it stuck: whole until the last
## [constant FADE_TIME] (N73-B).
static func opacity(time: float) -> float:
	return clampf((STICK_TIME - time) / FADE_TIME, 0.0, 1.0)


## How many of the oldest notes go away when there are [param count] (N75-A).
static func surplus(count: int) -> int:
	return maxi(0, count - MAX_COUNT)
