class_name DoorRules
extends RefCounted
## Pure rules for the paid doors (RF-23, F15-A): how close to stand and the text to open one.
## The price is a value of each door, on the map (G16-A).

const OPEN_DISTANCE := 2.0  # m from the middle of the door, measured from the feet (K7-A)
const OPEN_TIME := 0.5  # s for the door to go up into the wall; the way is free at once (X14-B)


## True when a player with the feet at [param player] may open the door whose middle, on the
## floor, is at [param door] (K7-A). The server adds [param slack], because the position comes
## from the owner.
static func can_open(door: Vector3, player: Vector3, slack := 0.0) -> bool:
	return door.distance_to(player) <= OPEN_DISTANCE + slack


## The key and the text by the door, "E" and "Abrir porta · R$ 750" (H15-A, H28-A).
## [param key] is the name of the key to interact (K24-Ok).
static func prompt(key: String, price: int) -> PackedStringArray:
	return [key, "Abrir porta · %s" % MoneyRules.format(price)]
