class_name UpgradeRules
extends RefCounted
## Pure rules for the machine that upgrades the guns (PES-62, RF-29, E14-A): the 3D printer, called
## "Oficina" (X257; it was "Refatorar", X229-A). It takes the gun of the hand for a price and gives
## it back better: twice the damage and more ammo (N195-A), once for each gun (N194-A). The machine
## knows nothing of the map it stands on: any map, or the bus, may have one, many or none.
## An upgraded gun is told apart by its number, in [method WeaponRules.upgrade].

## Free; working on a gun; the gun waiting for its owner (N197-A).
enum State { IDLE, WORKING, READY }

const PRICE := 2500  # G42-A
const WORK_TIME := 3.0  # s (N197-A)
const TAKE_TIME := 30.0  # s the gun waits for its owner; then it falls to the floor, for anybody
const DAMAGE := 2  # times: the shots, the scream and the blast of the Deadline (N195-A)
const PACE := 2.0  # times: how fast the Deadline fills the bar (N195-A)
const AMMO := 1.5  # times: the magazine and the reserve (N195-A)


## True when the feet of the player are close enough to the machine, as by the mystery box. The
## server adds a little [param slack], since the position it knows comes from the owner.
static func can_use(machine: Vector3, player: Vector3, slack := 0.0) -> bool:
	return machine.distance_to(player) <= WeaponRules.BUY_DISTANCE + slack


## True when the machine takes [param weapon]: a gun not upgraded yet (N194-A, N196-A).
## -1 is no gun.
static func can_upgrade(weapon: int) -> bool:
	return weapon >= 0 and not WeaponRules.is_upgraded(weapon)


## The gun among the [param owned] ones that gets better when the internet comes back (N284-A):
## the one in the hand, [param held], or, with the knife there, the last one she got that still
## may. -1 with none.
static func pick(held: int, owned: Array[int]) -> int:
	if held != KnifeRules.HELD:
		return held if can_upgrade(held) and held in owned else -1
	for index in range(owned.size() - 1, -1, -1):
		if can_upgrade(owned[index]):
			return owned[index]
	return -1


## The key and the text by the machine, with no key when there is nothing to do. [param mine] is
## true for who paid; [param inside] is the gun in the machine, and [param weapon] the one she
## would put in, or -1 with none. [param key] is the name of the key to interact (K24-Ok), and
## [param cost] is what this player pays, by her class (N255-A).
static func prompt(
	key: String, state: State, inside: int, mine: bool, weapon: int, cost := PRICE
) -> PackedStringArray:
	if state != State.IDLE:
		if not mine:
			return ["", "Oficina ocupada"]
		if state == State.WORKING:
			return ["", "Melhorando..."]
		return [key, "Pegar %s" % WeaponRules.weapon_name(inside)]
	if weapon < 0:
		return ["", "Nenhuma arma para melhorar"]
	if not can_upgrade(weapon):
		return ["", "Esta arma já foi melhorada"]
	return [key, "Melhorar %s · %s" % [WeaponRules.weapon_name(weapon), MoneyRules.format(cost)]]
