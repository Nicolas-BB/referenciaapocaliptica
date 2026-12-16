class_name BusRules
extends RefCounted
## Pure rules for the bus (PES-49): where it is at each moment of its lap. The lap is a square
## with round corners around the middle of the map, with two stops, one on each side. The
## place of the bus depends only on a clock, so every PC works it out by itself.
##
## The space of the bus: the origin is on the ground, in the middle of it, the front is -Z and
## the doors are on the right, +X.

## The command that opens the test (F26-A), after "--" in the command line.
const TEST_ARGUMENT := "--onibus"
const TEST_VERSION := "versão de teste do ônibus"

const WIDTH := 3.0  # m (W46-Ok)
const LENGTH := 9.0  # m (W46-Ok)
const HEIGHT := 2.7  # m

const SPEED := 8.0  # m/s, the speed of a running player (W43-B)
const START_TIME := 5.0  # s to reach it: a runner left behind catches the bus (W43-B)
const BRAKE_TIME := 2.5  # s to stop
const STOP_TIME := 8.0  # s at each stop (W46-Ok)
const STOPS := 2

const HALF_SIDE := 13.0  # m from the middle of the map to the sides of the lap
const CORNER_RADIUS := 10.0  # m
const CORNER := CORNER_RADIUS * PI / 2.0  # m along a corner
const HALF_STRAIGHT := HALF_SIDE - CORNER_RADIUS
const QUARTER := 2.0 * HALF_STRAIGHT + CORNER  # m from the middle of a side to the next one
const LAP := 4.0 * QUARTER  # m

const LEG := LAP / STOPS  # m from a stop to the next one
const START_WAY := SPEED * START_TIME / 2.0  # m it takes to reach the full speed
const BRAKE_WAY := SPEED * BRAKE_TIME / 2.0
const CRUISE_TIME := (LEG - START_WAY - BRAKE_WAY) / SPEED
const LEG_TIME := STOP_TIME + START_TIME + CRUISE_TIME + BRAKE_TIME  # s, the stop included
const LAP_TIME := LEG_TIME * STOPS  # s

const CLOCK_JUMP := 0.5  # s: a PC further than this from the clock of the server jumps to it
const CLOCK_RATE := 2.0  # 1/s: closer than that, it gets near little by little


## True when the game was opened with the command of the test (F26-A).
static func test_requested(arguments: PackedStringArray) -> bool:
	return arguments.has(TEST_ARGUMENT)


## The version of the game in the test: only PCs that opened the test play it together.
static func test_version(version: String) -> String:
	var clean := version.strip_edges()
	return TEST_VERSION if clean.is_empty() else "%s, %s" % [clean, TEST_VERSION]


## m along the lap at [param clock], in s. Both start at a stop, with the bus standing.
static func distance(clock: float) -> float:
	var time := fposmod(clock, LAP_TIME)
	var leg := floorf(time / LEG_TIME)
	return leg * LEG + _leg_distance(time - leg * LEG_TIME)


## m from the stop, [param time] s after the bus got there.
static func _leg_distance(time: float) -> float:
	var moving := time - STOP_TIME
	if moving <= 0.0:
		return 0.0
	if moving < START_TIME:
		return START_WAY * pow(moving / START_TIME, 2.0)
	if moving < START_TIME + CRUISE_TIME:
		return START_WAY + SPEED * (moving - START_TIME)
	var left := maxf(0.0, LEG_TIME - time)
	return LEG - BRAKE_WAY * pow(left / BRAKE_TIME, 2.0)


## The place of the bus [param way] m along the lap. It starts in the middle of the south side
## (+Z), going east: seen from above, it goes round to the left, with the doors outwards.
static func pose(way: float) -> Transform3D:
	var along := fposmod(way, LAP)
	var quarter := floorf(along / QUARTER)
	var turn := Transform3D(Basis(Vector3.UP, quarter * PI / 2.0), Vector3.ZERO)
	return turn * _quarter_pose(along - quarter * QUARTER)


static func _quarter_pose(way: float) -> Transform3D:
	if way < HALF_STRAIGHT:
		return Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(way, 0.0, HALF_SIDE))
	var in_corner := way - HALF_STRAIGHT
	if in_corner < CORNER:
		var angle := in_corner / CORNER_RADIUS
		var middle := Vector3(HALF_STRAIGHT, 0.0, HALF_STRAIGHT)
		var place := middle + Vector3(sin(angle), 0.0, cos(angle)) * CORNER_RADIUS
		return Transform3D(Basis(Vector3.UP, angle - PI / 2.0), place)
	return Transform3D(Basis(), Vector3(HALF_SIDE, 0.0, HALF_STRAIGHT - (in_corner - CORNER)))


## True when [param feet], in the space of the bus, are inside it: from there on, the player
## moves with the bus, with no key (K19-Ok).
static func is_inside(feet: Vector3) -> bool:
	return (
		absf(feet.x) < WIDTH / 2.0
		and absf(feet.z) < LENGTH / 2.0
		and feet.y > -0.5
		and feet.y < HEIGHT - 0.3
	)


## The clock of this PC, [param mine], after [param delta] s getting near the one of the
## [param server]. Little by little, so the bus never hops; too far, at once.
static func follow_clock(mine: float, server: float, delta: float) -> float:
	var gap := wrapf(server - mine, -LAP_TIME / 2.0, LAP_TIME / 2.0)
	if absf(gap) > CLOCK_JUMP:
		return server
	return fposmod(mine + gap * minf(1.0, CLOCK_RATE * delta), LAP_TIME)
