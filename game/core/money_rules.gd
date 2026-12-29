class_name MoneyRules
extends RefCounted
## Pure rules for the money of each player (N18-A, F11-A, F13-A).
## The server pays the player whose shot hit a zombie (L15-A); the values are proposed, to be
## tuned by playing.

const START := 500  # every player starts with it, and goes back to it at a new match (G11-A)
const HIT := 10  # a shot that hits and does not kill (G10-A)
const KILL := 50  # the shot that kills, in place of the hit (G10-A)
const HEAD_KILL := 80  # the shot that kills with a headshot (G10-A)
const WEREWOLF_KILL := 200  # with a headshot or not (N342-A)
const HOUND_KILL := 30  # with a headshot or not (N350-A)


## What one shot that hit a zombie of [param kind] pays: the kill, if it killed, in place of the
## hit (G10-A).
static func reward(killed: bool, headshot: bool, kind := ZombieKinds.Kind.COMMON) -> int:
	if not killed:
		return HIT
	if ZombieKinds.leaps(kind):
		return WEREWOLF_KILL
	if ZombieKinds.hunts_in_pack(kind):
		return HOUND_KILL
	return HEAD_KILL if headshot else KILL


## The money as the screen shows it, with a dot between the thousands: "R$ 1.250" (H10-A).
## [param amount] is never below 0.
static func format(amount: int) -> String:
	var digits := str(amount)
	var groups := ""
	while digits.length() > 3:
		groups = "." + digits.right(3) + groups
		digits = digits.left(digits.length() - 3)
	return "R$ " + digits + groups
