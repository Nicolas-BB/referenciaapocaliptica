class_name RoadEdgeRules
extends RefCounted
## Pure rules for what stands by the road between the stops (W117-A): the wooden poles, the traffic
## signs and the loose trees. The places are the same on every PC, and out of the way of the bus, of
## the stops, of the trails, of the tunnel and of the places of Ivaiporã.
##
## A place is a Vector2: m after the first stop, along the [BusRoute], and m to the right of the
## middle of the road.

enum Sign { LIMIT, LEFT, RIGHT, STOP_AHEAD }

const STOP_FREE := 28.0  # m of road with nothing, before and after each stop
const TUNNEL_FREE := 8.0  # m, before and after the tunnel

const POLE_SIDE := 8.7  # m: on the right of the bus, since the lamps are on the left
const POLE_SPACE := 32.0  # m between two poles, more or less
const WIRE_MOST := 47.0  # m: farther than this, no wire goes from one pole to the next

const TREE_SIDE := Vector2(9.7, 10.7)  # m: at the edge of the corn
const TREE_SPACE := Vector2(13.0, 25.0)  # m between two trees of the same side
const TREE_FROM_LAMP := 7.0  # m: the leaves would cover the light
const TREE_FROM_POLE := 3.5  # m

const SIGN_SIDE := 8.2  # m
const SIGN_SPACE := 9.0  # m between two signs, at least
const STOP_SIGN := 110.0  # m before the stop it tells about
const CURVE_AHEAD := 24.0  # m: a curve sign is as far from the curve
const CURVE_TURN := 0.35  # radians in those m: less than this is no curve
const CURVE_SPACE := 60.0  # m between two signs of the same curve

const SHIFT := 2.0  # m of each try to find a free place
const TRIES := 8  # to each side
const SEED := 117


## One traffic sign, looking at whoever comes on the bus.
class Mark:
	var place := Vector2.ZERO
	var kind := Sign.LIMIT
	var stop := 0  # the one ahead


## Where the road after the stop [param stop] starts and ends, in m after the first stop.
static func leg(stop: int) -> Vector2:
	var start := BusRoute.stop_way(stop)
	return Vector2(start + STOP_FREE, start + BusRoute.between(stop, 1) - STOP_FREE)


## The poles of the road after the stop [param stop], in order.
static func poles(stop: int) -> Array[Vector2]:
	var taken := places_of(signs(stop))
	var found: Array[Vector2] = []
	var way := leg(stop)
	var count := roundi((way.y - way.x) / POLE_SPACE)
	for index in count:
		var along := lerpf(way.x, way.y, (index + 0.5) / count)
		var place := _find(Vector2(along, POLE_SIDE), taken, 3.0)
		if place != Vector2.INF:
			found.append(place)
	return found


## True when a wire goes from one pole to the other.
static func are_wired(from: Vector2, to: Vector2) -> bool:
	return absf(to.x - from.x) <= WIRE_MOST


## The loose trees of the road after the stop [param stop], on both sides.
static func trees(stop: int) -> Array[Vector2]:
	var random := RandomNumberGenerator.new()
	random.seed = SEED + stop
	var things := places_of(signs(stop))
	things.append_array(poles(stop))
	var lamps := Road.lamp_places(stop)
	var found: Array[Vector2] = []
	var way := leg(stop)
	for side: float in [-1.0, 1.0]:
		var along := way.x + random.randf() * TREE_SPACE.x
		while along < way.y:
			var place := Vector2(along, side * random.randf_range(TREE_SIDE.x, TREE_SIDE.y))
			along += random.randf_range(TREE_SPACE.x, TREE_SPACE.y)
			var shaded := false
			for lamp in lamps:
				shaded = shaded or (side < 0.0 and absf(lamp - place.x) < TREE_FROM_LAMP)
			if not shaded and is_free(place) and _is_apart(place, things, TREE_FROM_POLE):
				found.append(place)
	return found


## The traffic signs of the road after the stop [param stop]: the speed limit, one before each
## curve, and the one that tells the next stop.
static func signs(stop: int) -> Array[Mark]:
	var way := leg(stop)
	var next := (stop + 1) % BusRoute.STOPS.size()
	var found: Array[Mark] = []
	_add_sign(found, way.x + 4.0, Sign.LIMIT, next)
	_add_sign(found, way.y + STOP_FREE - STOP_SIGN, Sign.STOP_AHEAD, next)
	var last := -INF
	var along := way.x
	while along < way.y - CURVE_AHEAD:
		var turn := _turn(along + CURVE_AHEAD)
		if absf(turn) > CURVE_TURN and along - last > CURVE_SPACE:
			_add_sign(found, along, Sign.LEFT if turn > 0.0 else Sign.RIGHT, next)
			last = along
		along += SHIFT
	return found


static func places_of(marks: Array[Mark]) -> Array[Vector2]:
	var places: Array[Vector2] = []
	for mark in marks:
		places.append(mark.place)
	return places


## m of road from [param along] to the stop [param stop].
static func distance_to(stop: int, along: float) -> float:
	return fposmod(BusRoute.stop_way(stop) - along, BusRoute.length())


## True when nothing of the map is at [param place], on one side of the road.
static func is_free(place: Vector2) -> bool:
	if RoadRules.in_tunnel(place.x, TUNNEL_FREE):
		return false
	var at := Road.point(place.x, place.y)
	var point := Vector2(at.x, at.z)
	for stop in BusRoute.STOPS.size():
		var local := BusRoute.stop_pose(stop).affine_inverse() * at
		if CornRules.clearing(stop).grow(1.0).has_point(Vector2(local.x, local.z)):
			return false
	for stop in TowerRules.TRAIL_STOPS:
		for step in TowerRules.trail(stop):
			if step.distance_to(point) < TowerRules.TRAIL_WIDTH:
				return false
	for spot: RoadsideRules.Place in RoadsideRules.Place.values():
		var reach := RoadsideRules.REACHES[spot]
		var local := RoadsideRules.pose(spot).affine_inverse() * at
		# The clearing, and what is between it and the road: whoever is on the bus sees it.
		if absf(local.x) < reach + 1.0 and absf(local.z) < reach + RoadsideRules.FROM_ROAD:
			return false
	return true


static func _add_sign(found: Array[Mark], along: float, kind: Sign, stop: int) -> void:
	var taken := places_of(found)
	var dirt := BusRoute.stop_way(RoadRules.DIRT_STOP) + RoadRules.DIRT_AWAY
	taken.append(Vector2(dirt, Litter.SIGN_SIDE))  # "the asphalt ends"
	var place := _find(Vector2(along, SIGN_SIDE), taken, SIGN_SPACE)
	if place == Vector2.INF:
		return
	var mark := Mark.new()
	mark.place = place
	mark.kind = kind
	mark.stop = stop
	found.append(mark)


## The free place nearest to [param place] along the road, or Vector2.INF when there is none.
static func _find(place: Vector2, taken: Array[Vector2], apart: float) -> Vector2:
	for index in TRIES * 2 + 1:
		var shift := ceilf(index / 2.0) * SHIFT * (1.0 if index % 2 == 0 else -1.0)
		var tried := place + Vector2(shift, 0.0)
		if is_free(tried) and _is_apart(tried, taken, apart):
			return tried
	return Vector2.INF


## True when all the [param others] on the same side of the road are [param apart] m from it.
static func _is_apart(place: Vector2, others: Array[Vector2], apart: float) -> bool:
	return others.all(
		func(other: Vector2) -> bool:
			return signf(other.y) != signf(place.y) or absf(other.x - place.x) >= apart
	)


## How much the road turns in the next m, in radians: positive to the left.
static func _turn(along: float) -> float:
	var ahead := BusRoute.pose(along + CURVE_AHEAD).basis.get_euler().y
	return angle_difference(BusRoute.pose(along).basis.get_euler().y, ahead)
