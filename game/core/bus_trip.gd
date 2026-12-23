class_name BusTrip
extends RefCounted
## The trip the bus is making (PES-48), with no nodes. The bus only leaves when somebody tells it
## to (N199-C): it waits a little, with the horn, then goes one or more legs with no stop on the
## way (N206-A), and stands at the stop it got to. The place of the bus depends only on these
## three values, so every PC works it out by itself.

const CLOCK_JUMP := 0.5  # s: a PC further than this from the clock of the server jumps to it
const CLOCK_RATE := 2.0  # 1/s: closer than that, it gets near little by little
const NOTICE_TIME := 6.0  # s the next stop shows after the departure (X232-A)
const ARRIVAL_TIME := 5.0  # s before the end of the trip, when it shows again

## The stop it stands at, or the one it left from, from 0 to [constant BusRules.STOPS] - 1.
var stop := 0
## How many legs of the lap this trip has; 0 with the bus standing and nobody calling.
var legs := 0
## s since the departure, negative while it waits to leave. With no trip, s standing.
var clock := 0.0


## Tells the bus to go [param count] legs ahead, [param wait] s from now.
func start(count: int, wait: float) -> void:
	legs = count
	clock = -wait


## Back to standing, before the departure (N207-A), or at a stop, at a new match.
func stand(at: int) -> void:
	stop = at
	legs = 0
	clock = 0.0


func is_waiting() -> bool:
	return legs > 0 and clock < 0.0


func is_moving() -> bool:
	return legs > 0 and clock >= 0.0


## The stop where this trip ends; with no trip, the next one of the lap.
func next_stop() -> int:
	return (stop + maxi(1, legs)) % BusRules.STOPS


## How many legs from here to [param other], always the same way round (W52-A); 0 when it is here.
func legs_to(other: int) -> int:
	return posmod(other - stop, BusRules.STOPS)


## s of the whole trip, from the departure on; 0 with none.
func duration() -> float:
	return BusRules.travel_time(legs * BusRules.LEG) if legs > 0 else 0.0


## s to the end of the trip, the wait included.
func seconds_left() -> float:
	return duration() - clock if legs > 0 else 0.0


## m along the lap.
func distance() -> float:
	var from := stop * BusRules.LEG
	return from + BusRules.way(clock, legs * BusRules.LEG) if legs > 0 else from


## The time goes on by [param delta] s; at the end of the trip, the bus stands at the new stop.
func advance(delta: float) -> void:
	clock += delta
	if legs > 0 and seconds_left() <= 0.0:
		stand(next_stop())


## This trip, on a PC, gets near the one of the [param server]: little by little, so the bus never
## hops; too far, or on another trip, at once. One PC may get to the stop a moment before the
## other: that is the same trip.
func follow(server: BusTrip, delta: float) -> void:
	if stop == server.stop and legs == server.legs:
		var gap := server.clock - clock
		var step := gap if absf(gap) > CLOCK_JUMP else gap * minf(1.0, CLOCK_RATE * delta)
		clock += step
		return
	if not _is_ending_at(server) and not server._is_ending_at(self):
		unpack(server.pack())


## The three values in one, for them to arrive together: the stop, the legs and the clock.
func pack() -> Vector3:
	return Vector3(stop, legs, clock)


func unpack(values: Vector3) -> void:
	stop = roundi(values.x)
	legs = roundi(values.y)
	clock = values.z


## The line at the panel, a [code][key, text][/code] pair, or an empty one to show nothing:
## leaving to the next one of [param titles] (N205-A), or giving it up (N207-A).
func panel_prompt(key: String, titles: PackedStringArray) -> PackedStringArray:
	if is_moving():
		return []
	if is_waiting():
		return [key, "Cancelar a partida"]
	return [key, "Partir · %s" % titles[next_stop()]]


## The line at the button of the stop [param at] (N206-A), like [method panel_prompt].
func stop_prompt(key: String, at: int) -> PackedStringArray:
	if legs == 0:
		return [key, "Chamar o ônibus"] if at != stop else []
	if next_stop() == at:
		return ["", "O ônibus chega em %d s" % ceili(seconds_left())]
	return [] if is_waiting() and at == stop else ["", "O ônibus está em viagem"]


## What the ones inside read, in the place of the voice of the GPS (X231-A, X232-A); empty when
## there is nothing to say.
func notice(titles: PackedStringArray) -> String:
	if legs == 0:
		return ""
	var title := titles[next_stop()]
	if is_waiting():
		return "Saindo em %d · próxima parada: %s" % [ceili(-clock), title]
	if seconds_left() < ARRIVAL_TIME:
		return "Chegando: %s" % title
	return "Próxima parada: %s" % title if clock < NOTICE_TIME else ""


## True when this trip is about to end where [param other] already stands.
func _is_ending_at(other: BusTrip) -> bool:
	return (
		is_moving()
		and seconds_left() < CLOCK_JUMP
		and other.legs == 0
		and other.stop == next_stop()
	)
