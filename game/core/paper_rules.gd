class_name PaperRules
extends RefCounted
## Pure rules for the papers that the guns throw in the place of a flash (PES-36): the sticky
## notes of the Sprint (N79-A) and the paper balls of the Daily (X94-A). They only show: the
## damage comes from the lines of the shot, at once.

const SPEED := 80.0  # m/s in the air (N77-B, N82-Ok)
const FADE_TIME := 0.5  # s, the last ones, to fade away (N73-B)
const MAX_COUNT := 200  # of each kind, on each PC; past it, the oldest goes away (N75-A, N82-Ok)


## True when [param weapon] throws papers instead of showing a flash (N79-A, N82-Ok).
static func throws(weapon: int) -> bool:
	return weapon in [WeaponRules.Weapon.DAILY, WeaponRules.Weapon.SPRINT]


## How much of the way a paper has gone, from 0 to 1, [param time] s after the shot, to
## something [param distance] m away.
static func flight(time: float, distance: float) -> float:
	if distance <= 0.0:
		return 1.0
	return clampf(time * SPEED / distance, 0.0, 1.0)


## How much a paper shows, from 1 to 0, [param time] s after it stopped, when it stays for
## [param stay] s: whole until the last [constant FADE_TIME] (N73-B, N82-Ok).
static func opacity(time: float, stay: float) -> float:
	return clampf((stay - time) / FADE_TIME, 0.0, 1.0)


## How many of the oldest papers go away when there are [param count] of a kind (N75-A).
static func surplus(count: int) -> int:
	return maxi(0, count - MAX_COUNT)
