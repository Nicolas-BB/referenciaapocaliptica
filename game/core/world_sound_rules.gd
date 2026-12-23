class_name WorldSoundRules
extends RefCounted
## Pure rules for the sounds of the world and of the waves (PES-60, part 3). Every PC plays
## them from what already reaches it (L25-A); only the kill comes in a message of the server
## (X161-A).

## The sound of a barricade when its boards change (X169-Ok).
enum Board { NONE, TEAR, BREAK, NAIL }

const RANGE := 25.0  # m: how far a door, the box and a barricade are heard (N117-A)
const UNIT_SIZE := 5.0  # m: full volume up to here, then softer up to RANGE
## s of the pause still to go when the suspense starts: its peak comes 8 s into the file, with the
## start of the wave.
const SUSPENSE_LEAD := 8
const ROLL_SLOW_TIME := 1.0  # s at the end of the draw while the roulette slows down (N119-A)
const ROLL_END_PITCH := 0.7  # the speed of the roulette when the draw ends (N119-A)


## True when the seconds of the pause going from [param before] to [param after] start the
## suspense. Joining in the middle of a pause, the count comes from 0, and it does not.
static func suspense_starts(before: int, after: int) -> bool:
	return after == SUSPENSE_LEAD and before > after


## True when the seconds of the pause going from [param before] to [param after] start
## [param wave]. At the end of a match there is no wave.
static func wave_starts(before: int, after: int, wave: int) -> bool:
	return wave > 0 and before > 0 and after == 0


## True when the wave going from [param before] to [param after] is the end of a wave (X139-A).
## A new match goes back to 1, and joining brings the wave from 0: neither is the end of one.
static func wave_ended(before: int, after: int) -> bool:
	return before >= 1 and after == before + 1


## The speed of the roulette [param time] seconds into the draw: normal, then slower in the
## last second, down to [constant ROLL_END_PITCH] (N119-A).
static func roll_pitch(time: float) -> float:
	var slow_from := BoxRules.ROLL_TIME - ROLL_SLOW_TIME
	if time <= slow_from:
		return 1.0
	return lerpf(1.0, ROLL_END_PITCH, clampf((time - slow_from) / ROLL_SLOW_TIME, 0.0, 1.0))


## The sound of the boards going from [param before] to [param after], as [enum Board]: a
## board torn off, the last one breaking, or a board put back (X169-Ok). Any other jump (a new
## match, a PC joining) makes no sound.
static func board_sound(before: int, after: int) -> Board:
	if after == before - 1:
		return Board.BREAK if after == 0 else Board.TEAR
	if after == before + 1:
		return Board.NAIL
	return Board.NONE
