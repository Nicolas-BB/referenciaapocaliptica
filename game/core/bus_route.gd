class_name BusRoute
extends RefCounted
## Pure rules for the way the bus goes round the city: an uneven loop of wide curves (W72-A),
## always the same way round (W52-A), with the doors outwards. To change the loop, change only
## [constant CORNERS], [constant RADII] and [constant STOPS]: the road, the lamps and the ground
## follow it, and a test tells when a region of the city is out of its stop.
##
## The space of the loop: the origin is on the ground, in the middle of the city; +X is east and
## -Z is north. Seen from above, the bus goes round to the left.

## The corners of the loop, as if it had no curves: (x, z), in m.
const CORNERS: Array[Vector2] = [
	Vector2(113, -70),
	Vector2(66, -140),
	Vector2(-58, -168),
	Vector2(-140, -112),
	Vector2(-116, -22),
	Vector2(-166, 78),
	Vector2(-86, 164),
	Vector2(18, 126),
	Vector2(80, 166),
	Vector2(113, 112),
]
## m of the curve that rounds each corner.
const RADII: Array[float] = [45.0, 40.0, 45.0, 45.0, 60.0, 45.0, 45.0, 60.0, 30.0, 30.0]
## Each stop, in the order of the loop: the corner before it and how many m after that corner. The
## first one is at (113, 0), the street of the map that receives the city.
const STOPS: Array[Vector2] = [Vector2(9, 112), Vector2(1, 62), Vector2(4, 52), Vector2(6, 55)]

static var _pieces: Array[Piece] = []
static var _length := 0.0


## A curve and the straight after it.
class Piece:
	var start := 0.0  # m from the first corner
	var from := Vector2.ZERO  # where the curve starts
	var heading := 0.0  # where the front points there, in radians around Y
	var turn := 0.0  # radians, positive to the left
	var radius := 0.0
	var curve := 0.0  # m along the curve
	var straight := 0.0  # m


## m of the whole loop.
static func length() -> float:
	_build()
	return _length


## m from the first stop to the stop [param stop], along the loop.
static func stop_way(stop: int) -> float:
	return fposmod(_way_of(stop) - _way_of(0), length())


## m from the stop [param stop] to the one [param legs] ahead.
static func between(stop: int, legs: int) -> float:
	if legs <= 0:
		return 0.0
	return fposmod(stop_way((stop + legs) % STOPS.size()) - stop_way(stop), length())


## The place of the bus [param along] m after the first stop.
static func pose(along: float) -> Transform3D:
	var way := fposmod(along + _way_of(0), length())
	var piece := _pieces[0]
	for other in _pieces:
		if other.start <= way:
			piece = other
	var on_curve := minf(way - piece.start, piece.curve)
	var turned := on_curve / piece.radius * signf(piece.turn)
	var side := signf(piece.turn) * piece.radius
	# The middle of the curve is on the left of the bus, or on the right when it turns right.
	var middle := piece.from + _left(piece.heading) * side
	var heading := piece.heading + turned
	var place := middle - _left(heading) * side
	place += _ahead(heading) * maxf(0.0, way - piece.start - piece.curve)
	return Transform3D(Basis(Vector3.UP, heading), Vector3(place.x, 0.0, place.y))


## The place of the stop [param stop].
static func stop_pose(stop: int) -> Transform3D:
	return pose(stop_way(stop))


static func _way_of(stop: int) -> float:
	_build()
	var corner := int(STOPS[stop].x)
	var piece := _pieces[corner]
	return piece.start + piece.curve + STOPS[stop].y - _cut(corner)


## m that the curve of the corner [param index] takes from the straights on both sides of it.
static func _cut(index: int) -> float:
	return RADII[index] * tan(absf(_turn(index)) / 2.0)


static func _turn(index: int) -> float:
	return angle_difference(_heading(index - 1), _heading(index))


## Where the front points on the straight after the corner [param index].
static func _heading(index: int) -> float:
	var way := _corner(index + 1) - _corner(index)
	return atan2(-way.x, -way.y)


static func _corner(index: int) -> Vector2:
	return CORNERS[posmod(index, CORNERS.size())]


static func _ahead(heading: float) -> Vector2:
	return Vector2(-sin(heading), -cos(heading))


static func _left(heading: float) -> Vector2:
	return Vector2(-cos(heading), sin(heading))


static func _build() -> void:
	if not _pieces.is_empty():
		return
	var way := 0.0
	for index in CORNERS.size():
		var piece := Piece.new()
		var next := (index + 1) % CORNERS.size()
		piece.start = way
		piece.heading = _heading(index - 1)
		piece.from = CORNERS[index] - _ahead(piece.heading) * _cut(index)
		piece.turn = _turn(index)
		piece.radius = RADII[index]
		piece.curve = piece.radius * absf(piece.turn)
		piece.straight = CORNERS[index].distance_to(CORNERS[next]) - _cut(index) - _cut(next)
		way += piece.curve + piece.straight
		_pieces.append(piece)
	_length = way
