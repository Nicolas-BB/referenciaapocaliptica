extends StaticBody3D
## A round flower bed of the square (W105-A), with a wooden bench all around it, as in the main
## square of Ivaiporã. The origin is on the ground, in the middle.

const BENCH := 1.3  # m from the middle to the edge of the bench
const POT := 0.88  # m, to the edge of the earth
const SEAT := 0.44  # m from the ground
const POT_TOP := 0.66
const BOARDS := 30
const LEAVES := 46
const FLOWERS := 26
const WOOD := Color(0.5, 0.3, 0.17)
const STONE := Color(0.44, 0.5, 0.42)
const PETALS: Array[Color] = [
	Color(0.75, 0.14, 0.12), Color(0.8, 0.25, 0.5), Color(0.85, 0.82, 0.78)
]

## Each number places the plants in another way, always the same on every PC.
@export var number := 1


func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = number * 101
	var rods := BlockArt.new()
	rods.add(Vector3.UP * 0.19, Vector3(BENCH * 1.7, 0.38, BENCH * 1.7), STONE.darkened(0.5))
	rods.add(Vector3.UP * POT_TOP / 2.0, Vector3(POT * 2.0, POT_TOP, POT * 2.0), STONE)
	rods.add(Vector3.UP * POT_TOP, Vector3(POT * 1.8, 0.02, POT * 1.8), Color(0.2, 0.13, 0.09))
	rods.build(BlockArt.rod())
	add_child(rods)
	var boards := BlockArt.new()
	for index in BOARDS:
		var turn := Basis(Vector3.UP, index * TAU / BOARDS)
		var middle := turn * Vector3(0, SEAT - 0.04, (BENCH + POT) / 2.0)
		var size := Vector3(TAU * BENCH / BOARDS * 0.95, 0.08, BENCH - POT)
		boards.add(middle, size, WOOD.darkened(random.randf_range(0.0, 0.25)), turn)
	boards.build()
	add_child(boards)
	var plants := BlockArt.new()
	for index in LEAVES + FLOWERS:
		var angle := random.randf() * TAU
		var away := sqrt(random.randf()) * (POT - 0.12)
		var hill := (1.0 - away / POT) * 0.34
		var place := Vector3(cos(angle) * away, POT_TOP + hill, sin(angle) * away)
		if index < LEAVES:
			var leaf := Color(0.13, 0.32, 0.12).lightened(random.randf() * 0.15)
			plants.add(place, Vector3.ONE * random.randf_range(0.22, 0.36), leaf)
		else:
			var petal := PETALS[random.randi_range(0, PETALS.size() - 1)]
			plants.add(
				place + Vector3.UP * 0.14, Vector3.ONE * random.randf_range(0.08, 0.12), petal
			)
	plants.build(BlockArt.ball())
	add_child(plants)
