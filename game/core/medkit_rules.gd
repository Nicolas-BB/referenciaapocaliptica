class_name MedkitRules
extends RefCounted
## Pure rules for the medical kit (RF-74, N264-A to N266-A): bought at a cabinet, carried one at a
## time, and used with a key anywhere to get the full health back.

const PRICE := 500  # N265-A
const USE_TIME := 2.0  # s walking, with no shot (N266-A)
const LIFT_TIME := 0.3  # s for the kit to come up, and the same to go down


## True when the feet of the player are close enough to the cabinet, as by the wall guns. The
## server adds a little [param slack], since the position it knows comes from the owner.
static func can_buy(cabinet: Vector3, player: Vector3, slack := 0.0) -> bool:
	return cabinet.distance_to(player) <= WeaponRules.BUY_DISTANCE + slack


## True when a player with a kit may start to use it: hurt, with both hands free.
static func can_use(has_kit: bool, health: int, full: int, busy: bool) -> bool:
	return has_kit and health < full and not busy


## The key and the text by the cabinet, with no key for who already has a kit. [param key] is the
## name of the key to interact (K24-Ok), and [param cost] what this player pays, by her class
## (N255-A).
static func prompt(key: String, has_kit: bool, cost: int) -> PackedStringArray:
	if has_kit:
		return ["", "Você já tem um kit médico"]
	return [key, "Kit médico · %s" % MoneyRules.format(cost)]


## How high the kit is, from 0, out of the screen, to 1, in front of her, with [param left] s of
## the use to go. The gun is as low as the kit is high.
static func lift(left: float) -> float:
	if left <= 0.0 or left >= USE_TIME:
		return 0.0
	return smoothstep(0.0, 1.0, minf(left, USE_TIME - left) / LIFT_TIME)
