class_name CornRules
extends RefCounted
## Pure rules for the corn of the open ground (W64-A, W76-A): where it grows, and how it moves and
## rustles where somebody walks (N249-A). It slows nobody (N247-A) and stops no shot (N248-A): it
## only hides. The points are in the space of the city (see [BusRoute]), as (x, z).

const CELL := 1.0  # m: the ground is a grid, and each cell has corn or not
const CORN := 255
const CLEAR := 0

const ROAD_STRIP := 4.0  # m with no corn on each side of the road
const EDGE_STRIP := 4.0  # m with no corn before the fence
## The clearing around each stop, in the space of the bus standing there: its doors face +X.
const CLEARING := Rect2(-14.4, -25.0, 63.5, 50.0)
## m more on each side of the clearing of each stop: the shopping street is longer (W99-A).
const WIDER: Array[float] = [0.0, 0.0, 0.0, 5.0]
## m more at the end of it: the shops around the square of the shopping street are behind the
## others (W105-A).
const DEEPER: Array[float] = [0.0, 0.0, 0.0, 5.0]
## m more across the road from it: the vacant lot in front of the office (W120-A).
const BEHIND: Array[float] = [9.0, 0.0, 0.0, 0.0]
const STEP := 0.7  # m between the points that clear the ground: no cell is missed

const RUSTLE_FROM := 0.4  # m/s: slower than this, it makes no sound
const RUSTLE_FULL := 6.0  # m/s: as loud as it gets
const RUSTLE_RANGE := 18.0  # m
const RUSTLE_QUIET_DB := -14.0


## The grid of [param bounds], row by row from its north-west corner: [constant CORN] or
## [constant CLEAR] for each cell.
static func grid(bounds: Rect2) -> PackedByteArray:
	var size := grid_size(bounds)
	var cells := PackedByteArray()
	cells.resize(size.x * size.y)
	var inner := bounds.grow(-EDGE_STRIP)
	for row in size.y:
		for column in size.x:
			var middle := bounds.position + (Vector2(column, row) + Vector2.ONE * 0.5) * CELL
			cells[row * size.x + column] = CORN if inner.has_point(middle) else CLEAR
	var half := Road.WIDTH / 2.0 + ROAD_STRIP
	for index in ceili(BusRoute.length() / STEP):
		var place := BusRoute.pose(index * STEP)
		_clear(cells, bounds, place, Rect2(-Road.LANE - half, 0.0, 2.0 * half, 0.0))
	for stop in BusRoute.STOPS.size():
		_clear(cells, bounds, BusRoute.stop_pose(stop), clearing(stop))
	var over := RoadRules.TUNNEL_SIDE
	var length := RoadRules.TUNNEL_LENGTH + 2.0
	var hill := Rect2(-Road.LANE - over, -length / 2.0, 2.0 * over, length)
	_clear(cells, bounds, BusRoute.pose(RoadRules.tunnel_middle()), hill)
	for stop in TowerRules.TRAIL_STOPS:
		var points := TowerRules.trail(stop)
		for index in points.size() - 1:
			for part: float in [0.0, 1.0 / 3.0, 2.0 / 3.0]:
				var point := points[index].lerp(points[index + 1], part)
				clear_circle(cells, bounds, point, TowerRules.TRAIL_WIDTH / 2.0)
	clear_circle(cells, bounds, TowerRules.PLACE, TowerRules.CLEARING)
	for place: RoadsideRules.Place in RoadsideRules.Place.values():
		var middle := RoadsideRules.middle(place)
		clear_circle(cells, bounds, middle, RoadsideRules.REACHES[place])
	return cells


## The place with no corn around the stop [param stop], in the space of the bus standing there.
static func clearing(stop: int) -> Rect2:
	return CLEARING.grow_individual(BEHIND[stop], WIDER[stop], DEEPER[stop], WIDER[stop])


static func grid_size(bounds: Rect2) -> Vector2i:
	return Vector2i((bounds.size / CELL).ceil())


## True when there is corn at [param point], in the [param cells] of [param bounds].
static func grows_at(cells: PackedByteArray, bounds: Rect2, point: Vector2) -> bool:
	var index := _index(bounds, point)
	return index != -1 and cells[index] == CORN


## True when any cell of [param part] has corn.
static func grows_in(cells: PackedByteArray, bounds: Rect2, part: Rect2) -> bool:
	var count := Vector2i((part.size / CELL).ceil())
	for row in count.y:
		for column in count.x:
			var middle := part.position + (Vector2(column, row) + Vector2.ONE * 0.5) * CELL
			if grows_at(cells, bounds, middle):
				return true
	return false


## Where the plant [param index] of a square of [param side] by [param side] goes in the list: the
## first half is every other plant, as on a chessboard, so drawing only that half leaves no hole.
static func slot_of(index: int, side: int) -> int:
	var second := (index % side + floori(index / float(side))) % 2 == 1
	return floori(index / 2.0) + (ceili(side * side / 2.0) if second else 0)


## How much somebody at [param speed] m/s shakes the corn, from 0 to 1.
static func shake(speed: float) -> float:
	return clampf(inverse_lerp(RUSTLE_FROM, RUSTLE_FULL, speed), 0.0, 1.0)


## dB of the rustle for this [method shake].
static func rustle_db(amount: float) -> float:
	return lerpf(RUSTLE_QUIET_DB, 0.0, sqrt(amount))


static func _clear(cells: PackedByteArray, bounds: Rect2, place: Transform3D, part: Rect2) -> void:
	for row in ceili(part.size.y / STEP) + 1:
		for column in ceili(part.size.x / STEP) + 1:
			var local := part.position + Vector2(column, row) * STEP
			var point := place * Vector3(local.x, 0.0, local.y)
			var index := _index(bounds, Vector2(point.x, point.z))
			if index != -1:
				cells[index] = CLEAR


## No corn in the cells with the middle within [param reach] m of [param point].
static func clear_circle(
	cells: PackedByteArray, bounds: Rect2, point: Vector2, reach: float
) -> void:
	var count := ceili(reach / CELL)
	var middle := bounds.position + ((point - bounds.position) / CELL).floor() * CELL
	middle += Vector2.ONE * CELL / 2.0
	for row in range(-count, count + 1):
		for column in range(-count, count + 1):
			var cell := middle + Vector2(column, row) * CELL
			var index := _index(bounds, cell)
			if index != -1 and cell.distance_to(point) <= reach:
				cells[index] = CLEAR


static func _index(bounds: Rect2, point: Vector2) -> int:
	var size := grid_size(bounds)
	var cell := Vector2i(((point - bounds.position) / CELL).floor())
	if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
		return -1
	return cell.y * size.x + cell.x
