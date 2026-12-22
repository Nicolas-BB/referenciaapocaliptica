class_name FlinchRules
extends RefCounted
## Pure rules for the reaction of a zombie to a hit (RF-58, PES-65): the part that was hit
## swings back, the way of the shot, and returns. Only a picture: the damage, the walk and the
## attack stay the same. The server finds the part and tells every PC (N111-A, L26-A).

## The parts that swing, each with all that hangs from it (N112-A).
enum Part { HEAD, BODY, LEFT_ARM, RIGHT_ARM, LEFT_LEG, RIGHT_LEG }

const ANGLE := deg_to_rad(15.0)  # of one hit, at its farthest (N112-A)
const MAX_ANGLE := deg_to_rad(30.0)  # of all the hits still swinging, added up (N128-A)
const GO_TIME := 0.05  # s to the farthest: fast, as a jerk (N129-A)
const BACK_TIME := 0.2  # s from there back to the clip (N129-A)
const TIME := GO_TIME + BACK_TIME


## The angle of the swing of one hit, [param time] s after it (N129-A).
static func angle_at(time: float) -> float:
	if time <= 0.0 or time >= TIME:
		return 0.0
	if time < GO_TIME:
		return ANGLE * time / GO_TIME
	return ANGLE * (1.0 - smoothstep(0.0, BACK_TIME, time - GO_TIME))


## The axis to turn a part around, for its end to go the way of the shot. [param along] goes
## from the joint of the part to its end. A part that points straight along the shot has no
## side to go to: it goes up.
static func axis(along: Vector3, direction: Vector3) -> Vector3:
	var turn := along.normalized().cross(direction.normalized())
	if turn.length() < 0.1:
		turn = along.normalized().cross(Vector3.UP)
	if turn.length() < 0.1:
		return Vector3.RIGHT
	return turn.normalized()


## The swings of the hits on one part added up, each one its axis times its angle, up to
## [constant MAX_ANGLE] (N128-A).
static func added(swings: Array[Vector3]) -> Vector3:
	var sum := Vector3.ZERO
	for swing in swings:
		sum += swing
	return sum.limit_length(MAX_ANGLE)


## The index of the limb that the line of a shot passes the closest to, each limb a line from
## [param starts] to [param ends] with its [param thickness] around it, or -1 with no limbs.
## The shape the shots see is wider than the body, so where it was hit does not tell the part.
static func closest_limb(
	from: Vector3,
	to: Vector3,
	starts: PackedVector3Array,
	ends: PackedVector3Array,
	thickness: PackedFloat32Array
) -> int:
	var best := -1
	var best_distance := INF
	for index in starts.size():
		var points := Geometry3D.get_closest_points_between_segments(
			from, to, starts[index], ends[index]
		)
		var distance := points[0].distance_to(points[1]) - thickness[index]
		if distance < best_distance:
			best = index
			best_distance = distance
	return best
