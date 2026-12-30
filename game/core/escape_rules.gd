class_name EscapeRules
extends RefCounted
## Pure rules for the escape (RF-36, E24-A): after Fabiano falls, the bus leaves the road, goes over
## the corn to the tower and waits by the fence for as long as it takes (N313-A). When everybody on
## their feet is in it, it leaves the city by the gate over the road (N303-A), and the match is won
## in the tunnel. The points are in the space of the city (see [BusRoute]), as (x, z).

## CALLED: Fabiano fell, and the bus still has a trip to end, or some time to spare.
enum Stage { OFF, CALLED, COMING, WAITING, LEAVING, OVER }

const ARRIVES_AT := 20.0  # s after the victory (N313-A)
const BOARD_TIME := 3.0  # s with everybody in, before it leaves
const FADE_TIME := 2.0  # s for the screen to go black, in the tunnel
const RADIUS := 12.0  # m of the curves out of the road
const TREAD := 2.4  # m to each side of the bus with the corn down
const TREAD_AHEAD := 7.0  # m before the middle of the bus

const CLOCK_JUMP := 0.5  # s: a PC further than this from the clock of the server jumps to it
const CLOCK_RATE := 2.0  # 1/s: closer than that, it gets near little by little

## Where it waits: by the opening of the fence to the north, going east, with its doors, on the
## right, to the tower.
const PARK := Vector2(-9.0, -17.6)
const LINE_UP := -40.0  # x of the last corner before that
## The corners from each stop to there. The one of the first stop goes round to face east.
const COMING: Array[PackedVector2Array] = [
	[Vector2(113, -27), Vector2(LINE_UP, -52)],
	[Vector2(-18, -159)],
	[Vector2(-145, 36), Vector2(-130.5, 49.9)],
	[Vector2(-12.5, 137.1)],
]
## The way out: over the corn, then the road of the first stop the other way round, by the gate
## (W106-A) and into the tunnel (W81-A).
const LEAVING: Array[Vector2] = [PARK, Vector2(20, -17.6), Vector2(113, -52), Vector2(113, 84)]

const COMING_TEXT := "O ônibus está vindo buscar vocês"
const SIGN := "DESTINO: LONGE DAQUI"
const INSIDE_SIGN := "PRÓXIMA PARADA: LONGE DAQUI"

static var _coming: Array[TurnedWay] = []
static var _leaving: TurnedWay = null


## From the stop [param stop] to the tower.
static func coming(stop: int) -> TurnedWay:
	if _coming.is_empty():
		for index in COMING.size():
			var from := BusRoute.stop_pose(index).origin
			var points: Array[Vector2] = [Vector2(from.x, from.z)]
			points.append_array(COMING[index])
			points.append(Vector2(LINE_UP, PARK.y))
			points.append(PARK)
			_coming.append(TurnedWay.new(points, RADIUS))
	return _coming[stop]


## From the tower to the tunnel.
static func leaving() -> TurnedWay:
	if _leaving == null:
		_leaving = TurnedWay.new(LEAVING, RADIUS)
	return _leaving


static func coming_time(stop: int) -> float:
	return BusRules.travel_time(coming(stop).length)


## m it has gone [param clock] s after the start of [param stage]. It does not brake in the tunnel.
static func way(stage: Stage, stop: int, clock: float) -> float:
	if stage == Stage.COMING:
		return BusRules.way(clock, coming(stop).length)
	if stage == Stage.WAITING:
		return coming(stop).length
	var end := leaving().length
	return minf(BusRules.way(clock, end + BusRules.BRAKE_WAY), end)


## How black the screen is with [param left] m to go, from 0 to 1.
static func fade(left: float) -> float:
	return clampf(1.0 - left / (BusRules.SPEED * FADE_TIME), 0.0, 1.0)


## True when all the ones on their feet are in the bus: [param riding] has one value for each.
static func may_leave(riding: Array[bool]) -> bool:
	return not riding.is_empty() and riding.all(func(is_in: bool) -> bool: return is_in)


static func waiting_text(inside: int, standing: int) -> String:
	if standing <= 1:
		return "Entre no ônibus para fugir da cidade"
	return "Entrem no ônibus para fugir da cidade · %d de %d" % [inside, standing]
