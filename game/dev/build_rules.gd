extends RefCounted
## Pure rules of the build mode (PES-42): the grid, the names of the pieces and where a piece
## goes when the crosshair moves.

const GRID := 0.1  # m (N89-A)
const TURN := 15.0  # degrees for each step of the wheel (N89-A)
const FINE_STEP := 0.01  # m for each arrow key, off the grid
const FINE_TURN := 1.0  # degrees for each step of the wheel, off the grid
const TOUCH := 0.02  # m: this close, a piece is on top of another one


## True when [param other] is a part of the piece [param main] next to it: the same name with
## more words, like "Desk1LegWest" of "Desk1". "Desk10" is another piece.
static func is_part(main: String, other: String) -> bool:
	if other.length() <= main.length() or not other.begins_with(main):
		return false
	var next := other[main.length()]
	return next != next.to_lower()


## The name of a copy of [param original]: the same word with the first number not in
## [param taken]. "Desk2" becomes "Desk3", and "Fern" becomes "Fern2".
static func copy_name(original: String, taken: PackedStringArray) -> String:
	var word := original.rstrip("0123456789")
	var number := 1 if word != original else 2
	while taken.has(word + str(number)):
		number += 1
	return word + str(number)


## [param place] on the grid, except on the axis of [param wall], the direction that comes out
## of the wall the piece leans on: there it stays touching the wall.
static func snapped_place(place: Vector3, wall: Vector3) -> Vector3:
	return Vector3(
		place.x if absf(wall.x) > 0.5 else snappedf(place.x, GRID),
		place.y,
		place.z if absf(wall.z) > 0.5 else snappedf(place.z, GRID)
	)


## Where a piece that was at [param from] goes when the point [param anchor] of it moves to
## [param to], with [param angle] more of turn, in radians.
static func moved(from: Transform3D, anchor: Vector3, to: Vector3, angle: float) -> Transform3D:
	var turn := Transform3D(Basis(Vector3.UP, angle), Vector3.ZERO)
	var there := Transform3D(Basis.IDENTITY, to)
	return there * turn * Transform3D(Basis.IDENTITY, -anchor) * from


## How far the box goes from its middle in the direction [param direction].
static func reach(box: AABB, direction: Vector3) -> float:
	return (box.size * 0.5).dot(direction.abs())


## True when [param point], the middle of the bottom of a piece, touches the top of the box
## placed by [param place] (F24-A).
static func rests_on(point: Vector3, box: AABB, place: Transform3D) -> bool:
	var into := place.affine_inverse()
	var below := into * (point - Vector3.UP * TOUCH)
	var above := into * (point + Vector3.UP * TOUCH)
	return box.has_point(below) and not box.has_point(above)


## The 12 edges of the box as pairs of points, with the box placed by [param place].
static func edges(box: AABB, place: Transform3D) -> PackedVector3Array:
	var points := PackedVector3Array()
	for corner in 8:
		for bit: int in [1, 2, 4]:
			if corner & bit == 0:
				points.append(place * box.get_endpoint(corner))
				points.append(place * box.get_endpoint(corner | bit))
	return points


## The turn, in radians, that takes a piece from a wall facing [param from] to another one
## facing [param to].
static func wall_turn(from: Vector3, to: Vector3) -> float:
	return Vector3(from.x, 0.0, from.z).signed_angle_to(Vector3(to.x, 0.0, to.z), Vector3.UP)
