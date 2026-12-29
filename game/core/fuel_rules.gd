class_name FuelRules
extends RefCounted
## Pure rules for the puzzle of the gas station (RF-51, N277-A): find the fuel cans spread around
## the region, carry them one at a time to the generator and pour them, until it starts.

const CANS := 3  # N277-A
const PICK_DISTANCE := 1.5  # m from the can, measured from the feet, as by the guns on the floor
const POUR_DISTANCE := 1.8  # m from the generator
const POUR_TIME := 3.0  # s holding E, as to revive
const FAR := 45.0  # m from the generator: a can taken farther goes back to its place

## Who has a can, besides the peer id of a player.
const ON_FLOOR := 0
const POURED := -1


## [constant CANS] different places out of [param count], in an order that [param rng] draws.
static func draw_spots(count: int, rng: RandomNumberGenerator) -> PackedInt32Array:
	var left := range(count)
	var drawn := PackedInt32Array()
	while drawn.size() < CANS and not left.is_empty():
		drawn.append(left.pop_at(rng.randi_range(0, left.size() - 1)))
	return drawn


## How many cans are already in the generator.
static func poured(holders: PackedInt32Array) -> int:
	return holders.count(POURED)


static func is_full(holders: PackedInt32Array) -> bool:
	return holders.size() == CANS and poured(holders) == CANS


## The closest can on the floor within reach of the feet of a player, or -1. The server adds a
## little [param slack], since the position it knows comes from the owner.
static func closest(
	holders: PackedInt32Array, places: PackedVector3Array, feet: Vector3, slack := 0.0
) -> int:
	var best := -1
	var best_distance := PICK_DISTANCE + slack
	for index in holders.size():
		var distance := places[index].distance_to(feet)
		if holders[index] == ON_FLOOR and distance <= best_distance:
			best = index
			best_distance = distance
	return best


## The seconds of pouring so far: they go up while she pours and start over when she stops.
static func pour_progress(progress: float, pouring: bool, delta: float) -> float:
	return minf(POUR_TIME, progress + delta) if pouring else 0.0


## The text by the generator for who holds nothing.
static func generator_text(holders: PackedInt32Array) -> String:
	if is_full(holders):
		return "Gerador ligado"
	return "Gerador sem combustível · %d de %d galões" % [poured(holders), CANS]
