class_name InternetRules
extends RefCounted
## Pure rules for turning the internet back on (RF-53, E21-A): one player at the network cabinet
## presses 10 keys, each one in time, while the others protect her (N281-A, N282-A). A mistake, or
## a key not pressed in time, goes back 2 (N283-A). What is done stays when she falls or leaves,
## for another to go on.

const KEYS := 10  # N282-A
const KEY_TIME := 1.5  # s for each key (N282-A)
const BACK := 2  # keys lost by a mistake (N283-A)
const PRIZE := 5000  # for whom has the gun of the hand already upgraded (N284-A)
const LEAD_TIME := 1.0  # s from the start to the first key
const WRONG_TIME := 0.8  # s in red after a mistake, before the next key
const LATE := 0.25  # s the server waits more, for the key to come through the network
const MISSES := 3  # keys in a row with nothing pressed: she is gone, and the place is free
const DISTANCE := 1.9  # m from the wall behind the cabinet, measured from the feet
## The keys it may ask for, around the left hand, by their places on the keyboard.
const LETTERS: Array[int] = [KEY_Q, KEY_W, KEY_E, KEY_R, KEY_A, KEY_S, KEY_D, KEY_F]


## A key drawn by [param rng], never the [param last] one again.
static func draw(rng: RandomNumberGenerator, last: int) -> int:
	var letter := last
	while letter == last:
		letter = LETTERS[rng.randi_range(0, LETTERS.size() - 1)]
	return letter


## How many keys are done after a mistake.
static func after_mistake(done: int) -> int:
	return maxi(0, done - BACK)


static func is_done(done: int) -> bool:
	return done >= KEYS


## The place on the keyboard of the key in [param event], or 0 if the cabinet never asks for it.
static func letter_of(event: InputEventKey) -> int:
	return event.physical_keycode if LETTERS.has(event.physical_keycode) else 0


## The key and the text by the cabinet, with everything else repaired. [param busy] is true while
## somebody else is at it.
static func prompt(key: String, busy: bool, done: int, solved: bool) -> PackedStringArray:
	if solved:
		return ["", "Internet religada"]
	if busy:
		return ["", "Proteja quem está religando"]
	if done > 0:
		return [key, "Continuar a religar a internet · %d de %d" % [done, KEYS]]
	return [key, "Religar a internet"]
