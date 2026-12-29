class_name BoxRules
extends RefCounted
## Pure rules for the mystery box (RF-26, F17-Ok): the price, the draw between the guns, the times,
## the turns of the guns over the box and the texts. The server
## draws and charges (L16-Ok); every PC animates on its own.
## Now and then the box is empty: the money comes back and the box goes to another spot of the map
## (N315-A), where a beam of light in the sky shows it (W112-A).

## Free; the draw running; the gun waiting over the box to be taken (K9-B); empty, about to leave.
enum State { IDLE, ROLLING, READY, EMPTY }

const NOTHING := -1  # the prize of an empty box
const SURE_DRAWS := 3  # the first ones in each spot always give a gun (N315-A)
const EMPTY_CHANCE := 0.2  # of each draw after them (N315-A)
const EMPTY_TIME := 3.0  # s it stays there, empty, and then it is in the other spot
const SINK_TIME := 1.0  # s to go into the floor, at the end of that, and to come out of it
const SINK_DEPTH := 1.0  # m
const BEAM_FOG_LIGHT := 0.35  # of the beam, in the thickest fog

const PRICE := 950  # N37-A
const ROLL_TIME := 3.0  # s of the draw (K10-A)
const TAKE_TIME := 8.0  # s the gun waits to be taken; then it goes, with the money (K10-A, K12-A)
const BLINK_TIME := 2.0  # s: the waiting gun blinks at the end, to warn that it goes (H19-Ok)
const BLINK_PERIOD := 0.25  # s it shows, then the same hidden
const FLIPS := 12  # turns of the guns over the box in a draw, slower and slower (H17-Ok)
## The guns the box draws from: the ones of the wall (N35-B), the Deadline (G38-A) and the ones with
## real bullets (G48-A), the Deploy (G49-A) and the four special ones (G50-A).
const PRIZES: Array[int] = [
	WeaponRules.Weapon.REVOLVER,
	WeaponRules.Weapon.DAILY,
	WeaponRules.Weapon.SNIPER,
	WeaponRules.Weapon.SMG,
	WeaponRules.Weapon.CROSSBOW,
	WeaponRules.Weapon.SPRINT,
	WeaponRules.Weapon.HEAVY,
	WeaponRules.Weapon.RIFLE,
	WeaponRules.Weapon.LAUNCHER,
	WeaponRules.Weapon.DOUBLE_BARREL,
	WeaponRules.Weapon.DEPLOY,
	WeaponRules.Weapon.DEADLINE,
]
## Of each prize, in order (G51-A).
const CHANCES: Array[float] = [
	0.13, 0.11, 0.07, 0.13, 0.08, 0.11, 0.06, 0.1, 0.03, 0.09, 0.04, 0.05
]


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


## True when the draw after [param draws] others in the same spot finds nothing, from a random
## [param roll] from 0 to 1 (N315-A). With only one of the [param spots] on the map, never: the box
## would have nowhere to go.
static func is_empty(draws: int, roll: float, spots: int) -> bool:
	return spots > 1 and draws >= SURE_DRAWS and roll < EMPTY_CHANCE


## The spot the box goes to, out of [param spots], from a random [param roll] from 0 to 1: any but
## [param current], which is -1 at a new match, when any of them will do (W112-A).
static func next_spot(current: int, spots: int, roll: float) -> int:
	if current < 0 or spots < 2:
		return clampi(floori(roll * spots), 0, spots - 1)
	return (current + 1 + clampi(floori(roll * (spots - 1)), 0, spots - 2)) % spots


## m under the floor, [param time] s after the box was found empty: it only sinks at the end.
static func sunk(time: float) -> float:
	return SINK_DEPTH * smoothstep(EMPTY_TIME - SINK_TIME, EMPTY_TIME, time)


## The gun over the box [param time] s into the draw: they take turns, slower and slower, and
## stop on [param prize] a little before the end, so that it shows still (H17-Ok). An empty box
## looks the same until then, and stops on [constant NOTHING].
static func shown_weapon(time: float, prize: int) -> int:
	var progress := clampf(time / ROLL_TIME, 0.0, 1.0)
	var flips := mini(floori((FLIPS + 1) * (1.0 - pow(1.0 - progress, 2.0))), FLIPS)
	if prize == NOTHING and flips == FLIPS:
		return NOTHING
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
		State.EMPTY:
			return ["", "Vazia! Seu dinheiro voltou" if mine else "Caixa vazia"]
	return [key, "Caixa misteriosa · %s" % MoneyRules.format(cost)]
