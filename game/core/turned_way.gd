class_name TurnedWay
extends RefCounted
## An open way of straights and round curves for the bus out of the road (RF-36), from its first
## point to its last one. The points are in the space of the city, as (x, z); see [BusRoute].

var length := 0.0  # m

var _pieces: Array[Dictionary] = []  # where each straight and the curve after it start


## [param points] are the corners, with no curves, and [param radius] is the one of all the curves.
func _init(points: Array[Vector2], radius: float) -> void:
	var from := points[0]
	for index in range(1, points.size()):
		var way := points[index - 1].direction_to(points[index])
		var heading := atan2(-way.x, -way.y)
		var turn := 0.0
		var cut := 0.0
		if index < points.size() - 1:
			var next := points[index].direction_to(points[index + 1])
			turn = angle_difference(heading, atan2(-next.x, -next.y))
			cut = radius * tan(absf(turn) / 2.0)
		var straight := from.distance_to(points[index]) - cut
		_pieces.append(
			{
				"start": length,
				"from": from,
				"heading": heading,
				"straight": straight,
				"turn": turn,
				"radius": radius
			}
		)
		length += straight + radius * absf(turn)
		if index < points.size() - 1:
			from = points[index] + points[index].direction_to(points[index + 1]) * cut


## m of the shortest straight: less than 0 when two curves do not fit between their corners.
func tightest() -> float:
	var least := INF
	for piece in _pieces:
		least = minf(least, piece.straight)
	return least


## The place of the bus [param along] m after the start, with its front, -Z, to where it goes.
func pose(along: float) -> Transform3D:
	var way := clampf(along, 0.0, length)
	var piece := _pieces[0]
	for other in _pieces:
		if other.start <= way:
			piece = other
	var ahead := _ahead(piece.heading)
	var on_straight := minf(way - piece.start, piece.straight)
	var place: Vector2 = piece.from + ahead * on_straight
	var turned: float = (way - piece.start - on_straight) / piece.radius * signf(piece.turn)
	var heading: float = piece.heading + turned
	if turned != 0.0:
		var side: float = piece.radius * signf(piece.turn)
		place += (_left(piece.heading) - _left(heading)) * side
	return Transform3D(Basis(Vector3.UP, heading), Vector3(place.x, 0.0, place.y))


static func _ahead(heading: float) -> Vector2:
	return Vector2(-sin(heading), -cos(heading))


static func _left(heading: float) -> Vector2:
	return Vector2(-cos(heading), sin(heading))
