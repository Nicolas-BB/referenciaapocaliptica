class_name PostItRules
extends RefCounted
## Pure rules for the sticky notes that the Sprint throws one by one, spinning like a shuriken
## (PES-36, N79-A). They only show: the damage comes from the line of the shot, at once.

const WEAPON := WeaponRules.Weapon.SPRINT  # throws notes instead of showing a flash (N79-A)
const SPIN := 8.0  # turns per second in the air (N80-A)
const TILT_DEG := 35.0  # leaned to who throws, who would only see the edge of a flat paper
const SIZE := 0.12  # m, a little more than a real one (N76-B)
const SPEED := 80.0  # m/s in the air (N77-B)
const STICK_TIME := 5.0  # s on what it hit (N73-B)
const FADE_TIME := 0.5  # s, the last ones, to fade away (N73-B)
const MAX_COUNT := 200  # on each PC; past it, the oldest goes away (N75-A)
## Yellow, pink, green and blue (N72-C).
const COLORS: Array[Color] = [
	Color(1.0, 0.9, 0.3), Color(1.0, 0.45, 0.7), Color(0.5, 0.9, 0.45), Color(0.4, 0.75, 1.0)
]


## True when [param weapon] throws sticky notes instead of showing a flash (N79-A).
static func throws(weapon: int) -> bool:
	return weapon == WEAPON


## The color of a note, as an index of [constant COLORS], and its roll on the wall, in radians.
## They come from the direction of the shot, so every PC draws the same note. Returns
## (color, roll).
static func look(direction: Vector3) -> Vector2:
	var number := absi(hash(direction))
	return Vector2(number % COLORS.size(), deg_to_rad(number / COLORS.size() % 360))


## How a note that flies along [param direction] is turned, [param time] s after the shot: flat
## and leaned to who threw it, spinning around its own middle (N80-A).
static func spinning(direction: Vector3, time: float) -> Basis:
	var ahead := direction.slide(Vector3.UP)
	if ahead.length() < 0.001:
		ahead = Vector3.FORWARD  # straight up or down
	var flat := Basis.looking_at(ahead) * Basis(Vector3.RIGHT, deg_to_rad(TILT_DEG - 90.0))
	return flat * Basis(Vector3.BACK, TAU * SPIN * time)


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
