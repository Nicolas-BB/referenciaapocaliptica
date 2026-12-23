class_name RoadRules
extends RefCounted
## Pure rules for what changes along the road between the stops: the dirt road from the data
## center to the mall (W73-A, W80-A), the tunnel on the way back to the office (W81-A) and the
## lamps that fail (W84-A). The places are in m after the first stop, along the [BusRoute].

const DIRT_STOP := 2  # the dirt road is after this stop
const DIRT_AWAY := 40.0  # m of asphalt after this stop, and before the next one
const RAMP := 24.0  # m where the asphalt breaks up little by little

const TUNNEL_STOP := 3  # the tunnel is after this stop
const TUNNEL_AWAY := 214.4  # m from this stop to the middle of the tunnel
const TUNNEL_LENGTH := 40.0  # m
const TUNNEL_SIDE := 16.0  # m from the middle of the road: the earth over the tunnel ends before
const TUNNEL_SLACK := 6.0  # m with no lamp before and after it

const FAULTY_EACH := 5  # one lamp in this many fails now and then
const OUT_EACH := 6  # and one in this many is out


## How much asphalt is left at [param along]: 1 for all of it, 0 on the dirt road.
static func asphalt(along: float) -> float:
	var leg := BusRoute.between(DIRT_STOP, 1)
	var way := fposmod(along - BusRoute.stop_way(DIRT_STOP), BusRoute.length())
	if way >= leg:
		return 1.0
	var from_end := minf(way, leg - way)
	return clampf(1.0 - (from_end - DIRT_AWAY) / RAMP, 0.0, 1.0)


static func tunnel_middle() -> float:
	return BusRoute.stop_way(TUNNEL_STOP) + TUNNEL_AWAY


static func in_tunnel(along: float, slack := 0.0) -> bool:
	var half := BusRoute.length() / 2.0
	var away := fposmod(along - tunnel_middle() + half, BusRoute.length()) - half
	return absf(away) <= TUNNEL_LENGTH / 2.0 + slack


## No lamps on the dirt road (W80-A), and the tunnel has its own.
static func has_lamp(along: float) -> bool:
	return asphalt(along) >= 1.0 and not in_tunnel(along, TUNNEL_SLACK)


## How the lamp [param number] of the road works, counting from the first stop.
static func lamp_state(number: int) -> LampFailure.State:
	if number % FAULTY_EACH == 2:
		return LampFailure.State.FAULTY
	if number % OUT_EACH == 4:
		return LampFailure.State.OUT
	return LampFailure.State.LIT
