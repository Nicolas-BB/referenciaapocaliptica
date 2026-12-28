class_name FogRules
extends RefCounted
## Pure rules for the fog of the city (RF-52): it covers the road and the corn, and leaves out the
## stops and the clearing of the tower (W66-A, W88-A). In the tunnel it is thinner (W89-A), and also
## around the places by the road (see [RoadsideRules]). The points are in the space of the city
## (see [BusRoute]), as (x, z).

const SIGHT := 8.0  # m seen in the fog (X235-A)
const TUNNEL_SIGHT := 20.0  # m (W89-A)
const CLEAR_SIGHT := 60.0  # m seen from a place with no fog: farther, there is fog again
const RAIN_SIGHT := 28.0  # m seen from there in the rain (W90-A)
const GAS_SIGHT := 7.0  # m seen in the gas of a trap (N269-A)
const NO_FOG := 1000.0  # m: up in the office, the fog of the street does not show
const EDGE := 16.0  # m for the fog to close, out of a clear place (W60-A)
const TUNNEL_EDGE := 8.0  # m for it to thin out, from the mouth of the tunnel in
const TUNNEL_HALF := 9.0  # m from the middle of the road to its walls, and a little more
const THICK := 0.6  # from 0 to 1: from here on, it is the ground of the 404

const BEGIN := 0.15  # times the sight: nearer than this, nothing is foggy
const END := 1.35  # times the sight: from here on, only the fog shows
const BUS_LENGTH := 6.0  # m: from inside the bus, the fog starts after it (X236-A)


## How thick the fog is at [param point], from 0 to 1.
static func thickness(point: Vector2) -> float:
	var away := point.distance_to(TowerRules.PLACE) - TowerRules.CLEARING
	for stop in BusRoute.STOPS.size():
		var local := BusRoute.stop_pose(stop).affine_inverse() * Vector3(point.x, 0.0, point.y)
		away = minf(away, _distance_to(CornRules.clearing(stop), Vector2(local.x, local.z)))
	return minf(smoothstep(0.0, EDGE, away), RoadsideRules.fog_at(point, EDGE))


## How much [param point] is in the tunnel, from 0 at its mouths to 1 inside.
static func in_tunnel(point: Vector2) -> float:
	var middle := BusRoute.pose(RoadRules.tunnel_middle())
	var local := middle.affine_inverse() * Vector3(point.x, 0.0, point.y)
	if absf(local.x + Road.LANE) > TUNNEL_HALF:
		return 0.0
	return clampf((RoadRules.TUNNEL_LENGTH / 2.0 - absf(local.z)) / TUNNEL_EDGE, 0.0, 1.0)


## m seen from [param point], with this much [param rain], from 0 to 1. In the thick of the fog and
## in the tunnel, the rain changes nothing (W90-A).
static func sight(point: Vector2, rain := 0.0) -> float:
	var clear := lerpf(CLEAR_SIGHT, RAIN_SIGHT, rain)
	var outside := clear * pow(SIGHT / clear, thickness(point))
	return lerpf(outside, maxf(outside, TUNNEL_SIGHT), in_tunnel(point))


## m seen with the camera in the gas of a trap (N269-A), [param gas] from 0 to 1, where it would see
## [param outside]. It never makes a place clearer.
static func sight_in_gas(outside: float, gas: float) -> float:
	return outside * pow(minf(GAS_SIGHT, outside) / outside, gas)


## True where the 404 hunts: deep in the fog, and not in the tunnel (W89-A).
static func is_thick(point: Vector2) -> bool:
	return thickness(point) >= THICK and in_tunnel(point) == 0.0


## Where the fog starts and where it covers everything, in m from the eyes, for a [param sight].
static func reach(sight_now: float, on_the_bus: bool) -> Vector2:
	var past := BUS_LENGTH if on_the_bus else 0.0
	return Vector2(sight_now * BEGIN + past, sight_now * END + past)


static func _distance_to(rect: Rect2, point: Vector2) -> float:
	var nearest := point.clamp(rect.position, rect.end)
	return point.distance_to(nearest)
