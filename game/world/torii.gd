class_name Torii
extends StaticBody3D
## The red torii by the road, like the one of the Japan square of Ivaiporã (W107-A), with a path of
## stones, two stone lanterns and a cherry tree. The players and the zombies pass under it. The
## origin is on the ground, in the middle of the place, with the front to +Z.

const GATE := 2.0  # m from the origin to the gate, along Z
const HALF := 1.9  # m from the middle of the gate to each pillar
const HEIGHT := 4.3  # m
const ROOF_HALF := 3.2  # m
const ROOF_PARTS := 9
const ROOF_RISE := 0.38  # m that its ends go up
const LANTERNS := Vector2(3.4, 0.6)  # m, to each side and along Z
const TREE := Vector3(-3.7, 0, -3.6)
const BLOSSOMS := 26
const SEED := 107

const RED := Color(0.62, 0.09, 0.06)
const BLACK := Color(0.06, 0.055, 0.06)
const STONE := Color(0.4, 0.4, 0.38)
const LIGHT := Color(1.0, 0.8, 0.45)
const WOOD := Color(0.2, 0.13, 0.1)
const PINK := Color(0.85, 0.47, 0.6)

@export var glow: Material  # of the lanterns


func _ready() -> void:
	var boxes := BlockArt.new()
	var rods := BlockArt.new()
	_add_gate(boxes, rods)
	_add_path(boxes)
	var lights := BlockArt.new()
	for side: float in [-1.0, 1.0]:
		_add_lantern(Vector3(side * LANTERNS.x, 0, LANTERNS.y), boxes, rods, lights)
	var balls := BlockArt.new()
	_add_tree(rods, balls)
	boxes.build()
	rods.build(BlockArt.rod())
	lights.build()
	lights.material_override = glow
	balls.build(BlockArt.ball())
	for art: BlockArt in [boxes, rods, lights, balls]:
		add_child(art)


func _add_gate(boxes: BlockArt, rods: BlockArt) -> void:
	for side: float in [-1.0, 1.0]:
		var lean := Basis(Vector3.BACK, side * 0.03)
		var foot := Vector3(side * HALF, 0, GATE)
		rods.add(foot + Vector3.UP * HEIGHT / 2.0, Vector3(0.4, HEIGHT, 0.4), RED, lean)
		rods.add(foot + Vector3.UP * 0.25, Vector3(0.52, 0.5, 0.52), BLACK)
	boxes.add(Vector3(0, 3.35, GATE), Vector3(5.0, 0.3, 0.24), RED)
	boxes.add(Vector3(0, 3.78, GATE), Vector3(0.36, 0.56, 0.2), RED.darkened(0.2))
	for index in ROOF_PARTS:
		var from := _roof_point(index / float(ROOF_PARTS))
		var to := _roof_point((index + 1.0) / ROOF_PARTS)
		var turn := Basis(Vector3.BACK, (to - from).angle_to(Vector3.RIGHT) * signf(to.y - from.y))
		var middle := (from + to) / 2.0
		var length := from.distance_to(to) + 0.05
		boxes.add(middle, Vector3(length, 0.26, 0.36), RED, turn)
		boxes.add(middle + Vector3.UP * 0.2, Vector3(length, 0.16, 0.56), BLACK, turn)


## The middle of the beam on the top, from one end, 0, to the other, 1.
static func _roof_point(part: float) -> Vector3:
	var side := part * 2.0 - 1.0
	return Vector3(side * ROOF_HALF, HEIGHT - 0.05 + side * side * ROOF_RISE, GATE)


func _add_path(boxes: BlockArt) -> void:
	for index in 12:
		var aside := 0.12 * (1.0 if index % 2 == 0 else -1.0)
		var turn := Basis(Vector3.UP, 0.09 * sin(index * 2.3))
		var paint := STONE.darkened(0.08 * (index % 3))
		boxes.add(Vector3(aside, 0.0, 7.4 - index * 1.05), Vector3(1.7, 0.05, 0.88), paint, turn)


func _add_lantern(foot: Vector3, boxes: BlockArt, rods: BlockArt, lights: BlockArt) -> void:
	boxes.add(foot + Vector3.UP * 0.1, Vector3(0.62, 0.2, 0.62), STONE)
	rods.add(foot + Vector3.UP * 0.6, Vector3(0.24, 0.8, 0.24), STONE)
	boxes.add(foot + Vector3.UP * 1.05, Vector3(0.56, 0.12, 0.56), STONE)
	lights.add(foot + Vector3.UP * 1.28, Vector3(0.32, 0.34, 0.32), LIGHT)
	for x: float in [-0.18, 0.18]:
		for z: float in [-0.18, 0.18]:
			boxes.add(foot + Vector3(x, 1.28, z), Vector3(0.07, 0.34, 0.07), STONE)
	boxes.add(foot + Vector3.UP * 1.5, Vector3(0.78, 0.1, 0.78), STONE.darkened(0.15))
	boxes.add(foot + Vector3.UP * 1.6, Vector3(0.44, 0.12, 0.44), STONE.darkened(0.15))


func _add_tree(rods: BlockArt, balls: BlockArt) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = SEED
	var fork := TREE + Vector3(0.2, 1.7, 0)
	add_rod(rods, TREE, fork, 0.34, WOOD)
	for index in 5:
		var out := Vector3(1.2, 1.35 + 0.25 * (index % 2), 0).rotated(Vector3.UP, index * TAU / 5.0)
		add_rod(rods, fork, fork + out, 0.16, WOOD)
	for index in BLOSSOMS:
		var angle := index * 2.4  # goes round with no gaps
		var away := 1.9 * sqrt((index + 0.5) / BLOSSOMS)
		var height := 1.7 - 0.28 * away * away + random.randf_range(-0.2, 0.25)
		var size := Vector3(1.0, 0.7, 1.0) * random.randf_range(0.8, 1.25)
		var place := fork + Vector3(cos(angle) * away, height, sin(angle) * away)
		balls.add(place, size, PINK.darkened(random.randf() * 0.3))


## A rod from one point to the other, [param width] m wide.
static func add_rod(rods: BlockArt, from: Vector3, to: Vector3, width: float, color: Color) -> void:
	var turn := Basis(Quaternion(Vector3.UP, from.direction_to(to)))
	rods.add((from + to) / 2.0, Vector3(width, from.distance_to(to), width), color, turn)
