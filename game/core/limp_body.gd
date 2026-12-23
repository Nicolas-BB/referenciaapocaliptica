class_name LimpBody
extends RefCounted
## The body of a dead zombie falling with no muscles (ragdoll), as 15 points joined by sticks that
## keep their lengths: pure math, with no nodes. Each step moves the points by their own speed and
## the gravity, pulls the sticks back to their lengths and takes the points out of the floor and
## the walls. It is much lighter than a real body with joints for each part, for the weak PCs.
## [Ragdoll] puts the bones of the zombie on these points.

enum Point {
	HIPS,
	NECK,
	HEAD,
	LEFT_SHOULDER,
	LEFT_ELBOW,
	LEFT_HAND,
	RIGHT_SHOULDER,
	RIGHT_ELBOW,
	RIGHT_HAND,
	LEFT_HIP,
	LEFT_KNEE,
	LEFT_FOOT,
	RIGHT_HIP,
	RIGHT_KNEE,
	RIGHT_FOOT,
}

## Two points that keep their distance.
const STICKS: Array[Vector2i] = [
	Vector2i(Point.HIPS, Point.NECK),
	Vector2i(Point.NECK, Point.LEFT_SHOULDER),
	Vector2i(Point.NECK, Point.RIGHT_SHOULDER),
	Vector2i(Point.LEFT_SHOULDER, Point.RIGHT_SHOULDER),
	Vector2i(Point.HIPS, Point.LEFT_HIP),
	Vector2i(Point.HIPS, Point.RIGHT_HIP),
	Vector2i(Point.LEFT_HIP, Point.RIGHT_HIP),
	Vector2i(Point.LEFT_SHOULDER, Point.LEFT_HIP),
	Vector2i(Point.RIGHT_SHOULDER, Point.RIGHT_HIP),
	Vector2i(Point.LEFT_SHOULDER, Point.RIGHT_HIP),
	Vector2i(Point.RIGHT_SHOULDER, Point.LEFT_HIP),
	Vector2i(Point.HIPS, Point.LEFT_SHOULDER),
	Vector2i(Point.HIPS, Point.RIGHT_SHOULDER),
	Vector2i(Point.NECK, Point.LEFT_HIP),
	Vector2i(Point.NECK, Point.RIGHT_HIP),
	Vector2i(Point.NECK, Point.HEAD),
	Vector2i(Point.LEFT_SHOULDER, Point.LEFT_ELBOW),
	Vector2i(Point.LEFT_ELBOW, Point.LEFT_HAND),
	Vector2i(Point.RIGHT_SHOULDER, Point.RIGHT_ELBOW),
	Vector2i(Point.RIGHT_ELBOW, Point.RIGHT_HAND),
	Vector2i(Point.LEFT_HIP, Point.LEFT_KNEE),
	Vector2i(Point.LEFT_KNEE, Point.LEFT_FOOT),
	Vector2i(Point.RIGHT_HIP, Point.RIGHT_KNEE),
	Vector2i(Point.RIGHT_KNEE, Point.RIGHT_FOOT),
]
## Two points that never get closer than this share of their distance in a straight body: the
## head does not sink into the chest, and the arms and the legs do not fold flat.
const APART := [
	[Point.HEAD, Point.HIPS, 0.85],
	[Point.HEAD, Point.LEFT_SHOULDER, 0.75],
	[Point.HEAD, Point.RIGHT_SHOULDER, 0.75],
	[Point.LEFT_HAND, Point.LEFT_SHOULDER, 0.45],
	[Point.RIGHT_HAND, Point.RIGHT_SHOULDER, 0.45],
	[Point.LEFT_FOOT, Point.LEFT_HIP, 0.45],
	[Point.RIGHT_FOOT, Point.RIGHT_HIP, 0.45],
	[Point.LEFT_KNEE, Point.RIGHT_KNEE, 0.8],
	[Point.LEFT_FOOT, Point.RIGHT_FOOT, 0.8],
	[Point.LEFT_HAND, Point.HIPS, 0.35],
	[Point.RIGHT_HAND, Point.HIPS, 0.35],
]
## The knees and the elbows only bend one way: the joint, its two ends and the way, 1 to the front
## of the body and -1 to the back.
const BENDS := [
	[Point.LEFT_KNEE, Point.LEFT_HIP, Point.LEFT_FOOT, 1.0],
	[Point.RIGHT_KNEE, Point.RIGHT_HIP, Point.RIGHT_FOOT, 1.0],
	[Point.LEFT_ELBOW, Point.LEFT_SHOULDER, Point.LEFT_HAND, -1.0],
	[Point.RIGHT_ELBOW, Point.RIGHT_SHOULDER, Point.RIGHT_HAND, -1.0],
]
const RADIUS := 0.07  # m from a point of a limb to the floor
const TRUNK_RADIUS := 0.12  # m, of the hips, the neck, the head, the shoulders
const LIMBS: Array[Point] = [
	Point.LEFT_ELBOW,
	Point.LEFT_HAND,
	Point.LEFT_KNEE,
	Point.LEFT_FOOT,
	Point.RIGHT_ELBOW,
	Point.RIGHT_HAND,
	Point.RIGHT_KNEE,
	Point.RIGHT_FOOT,
]
const ROUNDS := 4  # times the sticks are pulled back in each step
const ROUNDS_IN_CROWD := 2  # with more than CROWD of them falling, to spare the weak PCs
const CROWD := 8
const DRAG := 0.99  # of the speed left after a step
const GRIP := 0.6  # of the speed along the floor left after a step on it
const MAX_MOVE := 0.25  # m in a step: a mistake never sends the body flying
const STILL := 0.003  # m in a step: with every point slower than this, it lies still

var points := PackedVector3Array()
var _before := PackedVector3Array()  # where they were one step ago: that is their speed
var _lengths := PackedFloat32Array()  # of the STICKS
var _least := PackedFloat32Array()  # of APART
var _radius := PackedFloat32Array()  # of the points


## The points where the body is now, all of them going at [param velocity].
func _init(at: PackedVector3Array, velocity: Vector3, delta: float) -> void:
	points = at.duplicate()
	for stick in STICKS:
		_lengths.append(at[stick.x].distance_to(at[stick.y]))
	for pair: Array in APART:
		_least.append(_straight(pair[0], pair[1]) * pair[2])
	for index in at.size():
		_before.append(at[index] - velocity * delta)
		_radius.append(RADIUS if index in LIMBS else TRUNK_RADIUS)


## A shove of [param velocity] m/s on some of the points.
func push(which: Array[Point], velocity: Vector3, delta: float) -> void:
	for point in which:
		_before[point] -= velocity * delta


## One step of [param delta] s. [param stop] takes where a point was, where it goes and its radius,
## and gives back where it may be: out of the floor and the walls. [param falling] is how many
## bodies are falling now. Returns false when all of it lies still.
func step(delta: float, gravity: float, stop: Callable, falling := 1) -> bool:
	var fall := Vector3.DOWN * gravity * delta * delta
	var from := points.duplicate()
	for index in points.size():
		points[index] += (points[index] - _before[index]).limit_length(MAX_MOVE) * DRAG + fall
	_bend()
	for round_number in ROUNDS if falling <= CROWD else ROUNDS_IN_CROWD:
		_pull()
	var moving := false
	for index in points.size():
		var free: Vector3 = stop.call(from[index], points[index], _radius[index])
		_before[index] = from[index]
		if free != points[index]:
			# On the floor or a wall: it drags along it, and does not bounce.
			_before[index] = free - (free - from[index]) * GRIP
			_before[index].y = free.y
			points[index] = free
		if points[index].distance_squared_to(from[index]) > STILL * STILL:
			moving = true
	return moving


## The bus took the body along by [param move].
func carry(move: Transform3D) -> void:
	points = move * points
	_before = move * _before


## The way the front of the body looks. The left of a body is +X with its front to +Z.
func front() -> Vector3:
	var up := points[Point.NECK] - points[Point.HIPS]
	var left := points[Point.LEFT_SHOULDER] - points[Point.RIGHT_SHOULDER]
	return left.cross(up).normalized()


func _pull() -> void:
	for index in STICKS.size():
		var stick := STICKS[index]
		var gap := points[stick.y] - points[stick.x]
		var length := maxf(gap.length(), 0.0001)
		var fix := gap * (0.5 * (length - _lengths[index]) / length)
		points[stick.x] += fix
		points[stick.y] -= fix
	for index in APART.size():
		var one: int = APART[index][0]
		var other: int = APART[index][1]
		var gap := points[other] - points[one]
		var length := maxf(gap.length(), 0.0001)
		if length < _least[index]:
			var fix := gap * (0.5 * (length - _least[index]) / length)
			points[one] += fix
			points[other] -= fix


## A knee or an elbow on the wrong side of the line between its ends goes back to it.
func _bend() -> void:
	var ahead := front()
	for joint: Array in BENDS:
		var middle := (points[joint[1]] + points[joint[2]]) / 2.0
		var way: Vector3 = ahead * joint[3]
		var wrong := minf(0.0, (points[joint[0]] - middle).dot(way))
		points[joint[0]] -= way * wrong * 0.5


## The distance between two points along the sticks that join them, with the body straight.
func _straight(one: int, other: int) -> float:
	for joint: Array in BENDS:
		if one == joint[2] and other == joint[1]:
			var middle := points[joint[0]]
			return middle.distance_to(points[one]) + middle.distance_to(points[other])
	return points[one].distance_to(points[other])
