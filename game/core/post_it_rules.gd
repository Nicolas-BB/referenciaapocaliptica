class_name PostItRules
extends RefCounted
## Pure rules for the sticky notes that the Sprint throws one by one, spinning like a shuriken
## (PES-36, N79-A). What they share with the paper balls is in PaperRules.

const SPIN := 8.0  # turns per second in the air (N80-A)
const TILT_DEG := 35.0  # leaned to who throws, who would only see the edge of a flat paper
const SIZE := 0.12  # m, a little more than a real one (N76-B)
const STICK_TIME := 5.0  # s on what it hit (N73-B)
## Yellow, pink, green and blue (N72-C).
const COLORS: Array[Color] = [
	Color(1.0, 0.9, 0.3), Color(1.0, 0.45, 0.7), Color(0.5, 0.9, 0.45), Color(0.4, 0.75, 1.0)
]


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
