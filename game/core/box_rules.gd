class_name BoxRules
extends RefCounted
## Pure rules for the mystery box (RF-26, F17-Ok): the price, the draw between the guns of the
## wall and the Deadline, the times, the turns of the guns over the box and the texts. The server
## draws and charges (L16-Ok); every PC animates on its own.

## Free; the draw running; the gun waiting over the box to be taken (K9-B).
enum State { IDLE, ROLLING, READY }

const PRICE := 950  # N37-A
const ROLL_TIME := 3.0  # s of the draw (K10-A)
const TAKE_TIME := 8.0  # s the gun waits to be taken; then it goes, with the money (K10-A, K12-A)
const BLINK_TIME := 2.0  # s: the waiting gun blinks at the end, to warn that it goes (H19-Ok)
const BLINK_PERIOD := 0.25  # s it shows, then the same hidden
const FLIPS := 12  # turns of the guns over the box in a draw, slower and slower (H17-Ok)
## The guns the box draws from: the ones of the wall (N35-B) and the Deadline (G38-A). The Deploy
## waits for the voice the team is going to record (D42-A); with it, the chances go back to 35%,
## 35%, 15% and 15%.
const PRIZES: Array[int] = [
	WeaponRules.Weapon.DAILY,
	WeaponRules.Weapon.SPRINT,
	WeaponRules.Weapon.DEADLINE,
]
const CHANCES: Array[float] = [0.4, 0.4, 0.2]  # of each prize, in order (D42-A)


## True when the feet of the player are close enough to the box, as by a wall gun (K9-B).
## The server adds a little [param slack], since the position it knows comes from the owner.
static func can_use(box: Vector3, player: Vector3, slack := 0.0) -> bool:
	return box.distance_to(player) <= WeaponRules.BUY_DISTANCE + slack


## The gun of a draw, from a random [param roll] from 0 to 1, by the [constant CHANCES] of each
## one, no matter which guns the player has (N38-B, G39-A).
static func pick(roll: float) -> int:
	var edge := 0.0
	for index in PRIZES.size():
		edge += CHANCES[index]
		if roll < edge:
			return PRIZES[index]
	return PRIZES[-1]


## The gun over the box [param time] s into the draw: they take turns, slower and slower, and
## stop on [param prize] a little before the end, so that it shows still (H17-Ok).
static func shown_weapon(time: float, prize: int) -> int:
	var progress := clampf(time / ROLL_TIME, 0.0, 1.0)
	var flips := mini(floori((FLIPS + 1) * (1.0 - pow(1.0 - progress, 2.0))), FLIPS)
	var index := posmod(PRIZES.find(prize) - (FLIPS - flips), PRIZES.size())
	return PRIZES[index]


## True while the gun waiting to be taken shows, with [param time_left] s to go: it blinks in
## the last [constant BLINK_TIME] s (H19-Ok).
static func shows_waiting_gun(time_left: float) -> bool:
	if time_left > BLINK_TIME:
		return true
	return floori(maxf(time_left, 0.0) / BLINK_PERIOD) % 2 == 1


## The key and the text by the box (H18-Ok, H19-Ok, H28-A), with no key when there is nothing to
## do. [param mine] is true for the player who paid for the draw; [param owned] and [param full]
## say whether she has the [param prize], with full ammo.
## [param key] is the name of the key to interact (K24-Ok), and [param cost] is what this player
## pays, by her class (N255-A).
static func prompt(
	key: String, state: State, prize: int, mine: bool, owned: bool, full: bool, cost := PRICE
) -> PackedStringArray:
	match state:
		State.ROLLING:
			return ["", "Sorteando..." if mine else "Caixa ocupada"]
		State.READY:
			if owned and full:
				return ["", "Munição cheia"]
			if owned:
				return [key, WeaponRules.ammo_text(prize)]
			return [key, "Pegar %s" % WeaponRules.weapon_name(prize)]
	return [key, "Caixa misteriosa · %s" % MoneyRules.format(cost)]
