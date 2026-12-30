class_name KeepsakeRules
extends RefCounted
## Pure rules for the three things of Fabiano (RF-34, E23-A): with the internet back, each one is
## in a different place of the map, and the group takes them all to the box by the tower. They go
## in the pocket: one player may have them all, and still run and shoot (N305-A, N353-A).

const COUNT := 3
const PICK_DISTANCE := 1.5  # m from the thing, measured from the feet, as by the guns on the floor
const BOX_DISTANCE := 2.0  # m from the box

## Who has a thing, besides the peer id of a player.
const ON_FLOOR := 0
const IN_BOX := -1

## Of each thing, with its article. They change when the team picks others (N306-A).
const NAMES: Array[String] = ["o crachá", "a caneca", "o relógio"]


## [constant COUNT] different ones out of [param count], in an order that [param rng] draws.
static func draw(count: int, rng: RandomNumberGenerator) -> PackedInt32Array:
	var left := range(count)
	var drawn := PackedInt32Array()
	while drawn.size() < COUNT and not left.is_empty():
		drawn.append(left.pop_at(rng.randi_range(0, left.size() - 1)))
	return drawn


## The closest thing on the floor within reach of the feet of a player, or -1. The server adds a
## little [param slack], since the position it knows comes from the owner.
static func closest(
	holders: PackedInt32Array, places: PackedVector3Array, feet: Vector3, slack := 0.0
) -> int:
	var best := -1
	var best_distance := PICK_DISTANCE + slack
	for index in mini(holders.size(), places.size()):
		var distance := places[index].distance_to(feet)
		if holders[index] == ON_FLOOR and distance <= best_distance:
			best = index
			best_distance = distance
	return best


static func is_full(holders: PackedInt32Array) -> bool:
	return holders.size() == COUNT and holders.count(IN_BOX) == COUNT


## True when the thing [param index] is with somebody or in the box: its icon is lit (H73-A).
static func is_found(holders: PackedInt32Array, index: int) -> bool:
	return index < holders.size() and holders[index] != ON_FLOOR


static func pick_text(index: int) -> String:
	return "Pegar " + NAMES[index]


## The text by the box for who has [param carried] things.
static func box_text(holders: PackedInt32Array, carried: int) -> String:
	if carried > 0:
		return "Guardar na caixa"
	if is_full(holders):
		return "A caixa está completa"
	return "Faltam coisas dele aqui · %d de %d" % [holders.count(IN_BOX), COUNT]
