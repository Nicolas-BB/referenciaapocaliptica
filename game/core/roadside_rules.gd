class_name RoadsideRules
extends RefCounted
## Pure rules for the places of Ivaiporã by the road (W107-A): one on each way between two stops,
## in a clearing of the corn with thinner fog, for whoever is on the bus to see them. The points
## are in the space of the city (see [BusRoute]), as (x, z).

enum Place { TORII, LAKE, ARAUCARIA, CHURCH }

## Of each place: the stop before it, the m of road after that stop, and the side of the road, 1
## for the right of the bus and -1 for the left.
const SPOTS: Array[Vector3] = [
	Vector3(0, 150, 1), Vector3(1, 205, -1), Vector3(2, 150, 1), Vector3(3, 95, 1)
]
const REACHES: Array[float] = [8.0, 14.5, 8.0, 13.0]  # m of the clearing, from its middle
const FROM_ROAD := 8.0  # m from the middle of the road to the clearing: its strip has no corn

## How thick the fog gets there, from 0 to 1: about 17 m are seen. It is still the ground of the
## zombie of the fog: only the stops are safe from it (W88-A).
const FOG := 0.62
const FOG_REACH := 10.0  # m after the clearing with the fog as thin: the road is in it


## The middle of [param place], on the ground, with its front, +Z, to the road.
static func pose(place: Place) -> Transform3D:
	var spot := SPOTS[place]
	var bus := BusRoute.pose(BusRoute.stop_way(int(spot.x)) + spot.y)
	var away := spot.z * (REACHES[place] + FROM_ROAD) - Road.LANE
	return bus * Transform3D(Basis(Vector3.UP, -spot.z * PI / 2.0), Vector3(away, 0.0, 0.0))


static func middle(place: Place) -> Vector2:
	var origin := pose(place).origin
	return Vector2(origin.x, origin.z)


## The most fog at [param point], from [constant FOG] to 1. It closes in [param edge] m.
static func fog_at(point: Vector2, edge: float) -> float:
	var away := INF
	for place: Place in Place.values():
		away = minf(away, point.distance_to(middle(place)) - REACHES[place] - FOG_REACH)
	return lerpf(FOG, 1.0, smoothstep(0.0, edge, away))
