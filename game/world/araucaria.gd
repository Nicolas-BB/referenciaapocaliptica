class_name Araucaria
extends StaticBody3D
## The araucaria by the road, the tree of Paraná (W107-A), next to the sign of the city, like the
## one at the crossing of Ivaiporã: a bare trunk and a crown like a cup, lit from the ground. The
## origin is on the ground, in the middle of the place, with the front to +Z.

const TREE := Vector3(0, 0, 1.5)
## The trunk: (m over the ground, m wide), from the ground up.
const TRUNK: Array[Vector2] = [
	Vector2(0, 0.85), Vector2(3.5, 0.66), Vector2(7.5, 0.54), Vector2(11.4, 0.4)
]
## The rounds of branches: (m over the ground, m of each branch).
const ROUNDS: Array[Vector2] = [
	Vector2(8.0, 4.4), Vector2(9.1, 4.3), Vector2(10.1, 3.5), Vector2(11.0, 2.3)
]
const BRANCHES := 9
## A branch, (part of its length, m up): it goes down and then up, like the arm of a candlestick.
const BEND: Array[Vector2] = [
	Vector2(0, 0), Vector2(0.5, -0.12), Vector2(0.85, 0.18), Vector2(1, 0.7)
]
const STUBS := 5  # dry branches on the trunk
const SEED := 107

const BARK := Color(0.25, 0.18, 0.14)
const LEAVES := Color(0.1, 0.2, 0.09)
const METAL := Color(0.3, 0.31, 0.33)
const PLATE := Color(0.02, 0.22, 0.12)


func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = SEED
	var rods := BlockArt.new()
	var balls := BlockArt.new()
	for index in TRUNK.size() - 1:
		var from := TREE + Vector3.UP * TRUNK[index].x
		var to := TREE + Vector3.UP * (TRUNK[index + 1].x + 0.05)
		Torii.add_rod(rods, from, to, TRUNK[index].y, BARK)
	for storey in ROUNDS.size():
		for index in BRANCHES:
			var turn := (
				(index + 0.5 * (storey % 2)) * TAU / BRANCHES + random.randf_range(-0.1, 0.1)
			)
			_add_branch(rods, balls, ROUNDS[storey], turn, random.randf_range(0.9, 1.1))
	for index in STUBS:
		var foot := TREE + Vector3.UP * (3.2 + index * 0.95)
		var out := Vector3(0.75, 0.1, 0).rotated(Vector3.UP, index * 2.4)
		Torii.add_rod(rods, foot, foot + out, 0.07, BARK)
	rods.build(BlockArt.rod())
	balls.build(BlockArt.ball())
	add_child(rods)
	add_child(balls)
	_add_sign()


func _add_branch(
	rods: BlockArt, balls: BlockArt, storey: Vector2, turn: float, length: float
) -> void:
	var last := Vector3.ZERO
	for index in BEND.size():
		var out := Vector3(BEND[index].x * storey.y * length, BEND[index].y, 0)
		var point := TREE + Vector3.UP * storey.x + out.rotated(Vector3.UP, turn)
		if index > 0:
			Torii.add_rod(rods, last, point, 0.17 - 0.03 * index, BARK)
		last = point
	var paint := LEAVES.lightened(0.05 * absf(sin(turn * 3.0)))
	balls.add(last + Vector3.UP * 0.1, Vector3(1.5, 0.85, 1.5), paint)
	var inner := Vector3(0.72 * storey.y * length, 0.1, 0).rotated(Vector3.UP, turn)
	balls.add(TREE + Vector3.UP * storey.x + inner, Vector3(1.0, 0.5, 1.0), paint.darkened(0.25))


## The plate of the sign is a node of the scene, with its text.
func _add_sign() -> void:
	var sign_place := ($Sign as Node3D).transform
	var boxes := BlockArt.new()
	for side: float in [-1.0, 1.0]:
		var foot := sign_place * Vector3(side * 1.1, 1.6, -0.06)
		boxes.add(foot, Vector3(0.09, 3.2, 0.09), METAL, sign_place.basis)
	var middle := sign_place * Vector3(0, 2.75, 0)
	boxes.add(middle, Vector3(3.0, 1.1, 0.05), Color.WHITE, sign_place.basis)
	boxes.add(middle, Vector3(2.92, 1.02, 0.07), PLATE, sign_place.basis)
	# The lamp on the ground that lights the tree.
	boxes.add(($Spot as Node3D).position, Vector3(0.4, 0.25, 0.3), METAL, Basis(Vector3.RIGHT, 0.7))
	boxes.build()
	add_child(boxes)
