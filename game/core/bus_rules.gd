class_name BusRules
extends RefCounted
## Pure rules for the bus (PES-48): the lap, how it speeds up and stops, and what is inside it.
## The lap is a square with round corners around the middle of the city, with a stop in the middle
## of each side (W51-B), always the same way round (W52-A). Which trip it is making is in
## [BusTrip].
##
## The space of the bus: the origin is on the ground, in the middle of it, the front is -Z and
## the doors are on the right, +X. The space of the lap: the origin is on the ground, in the
## middle of the city.

const WIDTH := 3.0  # m (W46-Ok)
const LENGTH := 9.0  # m (W46-Ok)
const HEIGHT := 2.7  # m

const SPEED := Movement.RUN_SPEED  # m/s, the speed of a running player (W43-B)
const START_TIME := 5.0  # s to reach it: a runner left behind catches the bus (W43-B)
const BRAKE_TIME := 2.5  # s to stop
const DEPART_WAIT := 5.0  # s from the horn to the departure (N205-A)
const CALL_WAIT := 10.0  # s from the horn to the departure, called from another stop (N206-A)
const STOPS := 4  # W51-B

const HALF_SIDE := 113.0  # m from the middle of the city to the sides of the lap (W55-A)
const CORNER_RADIUS := 15.0  # m
const CORNER := CORNER_RADIUS * PI / 2.0  # m along a corner
const HALF_STRAIGHT := HALF_SIDE - CORNER_RADIUS
const LEG := 2.0 * HALF_STRAIGHT + CORNER  # m from a stop to the next one
const LAP := STOPS * LEG  # m

const START_WAY := SPEED * START_TIME / 2.0  # m it takes to reach the full speed
const BRAKE_WAY := SPEED * BRAKE_TIME / 2.0

const PANEL := Vector3(0.0, 0.0, -4.2)  # under the panel at the front, in the space of the bus
const PANEL_DISTANCE := 1.4  # m from there to use it (N205-A)
const RUN_OVER_SPEED := 2.0  # m/s: slower than this, it does not hurt the zombies (N212-A)
const RUN_OVER_GAP := 0.5  # m around the bus where it gets them: about half a zombie


## s of a trip of [param length] m, from standing to standing.
static func travel_time(length: float) -> float:
	return START_TIME + (length - START_WAY - BRAKE_WAY) / SPEED + BRAKE_TIME


## m from the start of a trip of [param length] m, [param time] s after the departure.
static func way(time: float, length: float) -> float:
	if time <= 0.0:
		return 0.0
	if time < START_TIME:
		return START_WAY * pow(time / START_TIME, 2.0)
	var left := travel_time(length) - time
	if left <= 0.0:
		return length
	if left < BRAKE_TIME:
		return length - BRAKE_WAY * pow(left / BRAKE_TIME, 2.0)
	return START_WAY + SPEED * (time - START_TIME)


## The place of the bus [param along] m along the lap. It starts in the middle of the east side
## (+X), going north: seen from above, it goes round to the left, with the doors outwards.
static func pose(along: float) -> Transform3D:
	var on_lap := fposmod(along, LAP)
	var side := floorf(on_lap / LEG)
	var turn := Transform3D(Basis(Vector3.UP, side * PI / 2.0), Vector3.ZERO)
	return turn * _side_pose(on_lap - side * LEG)


static func _side_pose(along: float) -> Transform3D:
	if along < HALF_STRAIGHT:
		return Transform3D(Basis(), Vector3(HALF_SIDE, 0.0, -along))
	var in_corner := along - HALF_STRAIGHT
	if in_corner < CORNER:
		var angle := in_corner / CORNER_RADIUS
		var middle := Vector3(HALF_STRAIGHT, 0.0, -HALF_STRAIGHT)
		var place := middle + Vector3(cos(angle), 0.0, -sin(angle)) * CORNER_RADIUS
		return Transform3D(Basis(Vector3.UP, angle), place)
	var after := HALF_STRAIGHT - (in_corner - CORNER)
	return Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(after, 0.0, -HALF_SIDE))


## True when [param feet], in the space of the bus, are inside it: from there on, the player
## moves with the bus, with no key (K19-Ok).
static func is_inside(feet: Vector3) -> bool:
	return (
		absf(feet.x) < WIDTH / 2.0
		and absf(feet.z) < LENGTH / 2.0
		and feet.y > -0.5
		and feet.y < HEIGHT - 0.3
	)


## True when the bus, going at [param speed] m/s, runs over a zombie with the [param feet] there,
## in the space of the bus (N212-A).
static func runs_over(feet: Vector3, speed: float) -> bool:
	return (
		speed >= RUN_OVER_SPEED
		and absf(feet.x) < WIDTH / 2.0 + RUN_OVER_GAP
		and absf(feet.z) < LENGTH / 2.0 + RUN_OVER_GAP
		and absf(feet.y) < HEIGHT
	)


## True when a player with the [param feet] there, in the space of the bus, may use the panel. The
## server adds [param slack], because the position comes from the owner.
static func can_use_panel(feet: Vector3, slack := 0.0) -> bool:
	return is_inside(feet) and Vector2(feet.x, feet.z - PANEL.z).length() <= PANEL_DISTANCE + slack
