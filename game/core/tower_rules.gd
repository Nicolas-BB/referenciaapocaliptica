class_name TowerRules
extends RefCounted
## Pure rules for the power tower in the middle of the map (W74-A, W75-A): where it is, the
## clearing around it (W79-A), the trails through the corn (W78-B) and its red light. The points
## are in the space of the city (see [BusRoute]), as (x, z).

const PLACE := Vector2(-10, 0)
const HEIGHT := 40.0  # m (W77-A)
const CLEARING := 16.0  # m around the tower with no corn
const FENCE := 15.0  # m from the tower to the broken fence

## The stops with a trail: all the regions of the city, and not the first one (W78-B).
const TRAIL_STOPS: Array[int] = [1, 2, 3]
const TRAIL_WIDTH := 3.0  # m
const TRAIL_START := -11.0  # m to the right of the bus: the other side of the road
const TRAIL_STEP := 2.0  # m between two points
const TRAIL_SWAY := 9.0  # m to each side: from the road, nobody sees the end of it
const TRAIL_BENDS := 1.5  # how many times it goes to one side and to the other

const BLINK := 2.0  # s from one light to the next: far under the 3 per second that are safe
const LIT := 0.9  # s
const FADE := 0.2  # s to light up, and to go out

## m from the camera: a tower further than this is drawn here, and smaller (see [method nearer]).
const DRAWN_AT := 130.0
const FAR := 150.0  # m the camera sees; in the fog it sees less, and the tower comes closer

## In the fog only the light shows, as a weak and wide stain (W87-A): times its size, and how
## strong it still is.
const FOG_SIZE := 3.0
const FOG_LIGHT := 0.35


## The points in the middle of the trail from the stop [param stop] to the clearing.
static func trail(stop: int) -> PackedVector2Array:
	var from := BusRoute.stop_pose(stop) * Vector3(TRAIL_START, 0.0, 0.0)
	var start := Vector2(from.x, from.z)
	var way := PLACE - start
	var end := PLACE - way.normalized() * (FENCE - 1.0)
	var side := way.normalized().orthogonal()
	var count := ceili(start.distance_to(end) / TRAIL_STEP)
	var points := PackedVector2Array()
	for index in count + 1:
		var part := index / float(count)
		# It leaves the road and gets to the tower with no sway.
		var sway := sin(part * TAU * TRAIL_BENDS) * sin(part * PI) * TRAIL_SWAY
		points.append(start.lerp(end, part) + side * sway)
	return points


## How strong the red light is, from 0 to 1, [param seconds] after any start.
static func light(seconds: float) -> float:
	var time := fposmod(seconds, BLINK)
	return smoothstep(0.0, FADE, time) * (1.0 - smoothstep(LIT - FADE, LIT, time))


## The camera only sees up to [param far] m, and the tower must be seen from the whole map. From
## afar, its picture is brought closer and shrunk by this much: on the screen, it is the same.
static func nearer(distance: float, far := FAR) -> float:
	return minf(1.0, DRAWN_AT * far / FAR / maxf(distance, 0.001))
