class_name LotWall
extends Node3D
## The low wall between a sidewalk and a vacant lot (W120-A), with words painted on it. It goes
## along Z, with the street at the side +X, and the origin is on the ground, in the middle of its
## front. It is open between one run and the next. The shots and the zombies meet a wall, and the
## players do not climb it: the zombies could not reach them there.

const HEIGHT := 1.35  # m
const THICK := 0.18  # m
const BLOCKER_HEIGHT := 6.0  # m
const LAYER_BLOCKERS := 8
## m of each step of an end that fell down, from the opening on: its length and its height.
const BROKEN: Array[Vector2] = [Vector2(0.55, 0.45), Vector2(0.5, 0.95)]
const CLEAR := 0.004  # m from the wall to the paint

const PAINT := Color(0.62, 0.6, 0.54)
const STAIN := Color(0.36, 0.35, 0.31)
const CAP := Color(0.5, 0.48, 0.44)
const BRICK := Color(0.52, 0.27, 0.18)
const SPRAYS: Array[Color] = [
	Color(0.62, 0.06, 0.05, 0.0), Color(0.06, 0.06, 0.08, 0.0), Color(0.1, 0.25, 0.6, 0.0)
]

## The pieces that stand: from and to, in m along Z.
@export var runs: Array[Vector2] = []
## Which ends fell down: 2 times the run, plus 1 for its far end.
@export var broken: Array[int] = []
## What is written on each run; "" is nothing.
@export var words: Array[String] = []
@export var letters := 0.6  # m
@export var plaster: Material


func _ready() -> void:
	for index in runs.size():
		_add_run(index)


func _add_run(index: int) -> void:
	var tool := SolidTool.new()
	var random := RandomNumberGenerator.new()
	random.seed = index + 7
	var from := runs[index].x
	var to := runs[index].y
	var body := StaticBody3D.new()
	body.collision_mask = 0
	body.add_to_group(WalkMap.SOURCE_GROUP)
	if index * 2 in broken:
		for step in BROKEN:
			_add_piece(tool, body, from, from + step.x, step.y)
			from += step.x
	if index * 2 + 1 in broken:
		for step in BROKEN:
			_add_piece(tool, body, to - step.x, to, step.y)
			to -= step.x
	_add_piece(tool, body, from, to, HEIGHT)
	var middle := Vector3(-THICK / 2.0, 0, (from + to) / 2.0)
	tool.add_box(middle + Vector3.UP * (HEIGHT + 0.03), Vector3(THICK + 0.08, 0.06, to - from), CAP)
	for patch in 3:  # where the plaster fell
		var at := Vector3(
			0.002, random.randf_range(0.2, 1.1), random.randf_range(from + 0.6, to - 0.6)
		)
		for brick in 5:
			var aside := Vector3(
				0, (brick % 3) * 0.085, floorf(brick / 3.0) * 0.23 + (brick % 2) * 0.11
			)
			tool.add_box(
				at + aside, Vector3(0.008, 0.075, 0.21), BRICK.darkened(random.randf() * 0.3)
			)
	var mesh := tool.commit(plaster)
	if index < words.size() and words[index] != "":
		var spray := SolidTool.new()
		var turn := (
			Basis(Vector3.UP, PI / 2.0) * Basis(Vector3.BACK, random.randf_range(-0.03, 0.03))
		)
		var place := Transform3D(turn, Vector3(CLEAR + 0.006, HEIGHT * 0.52, middle.z))
		var color := SPRAYS[index % SPRAYS.size()]
		Spray.write(spray, words[index], place, _fit(words[index], to - from), color, index + 3)
		mesh = spray.commit(BusLook.paint(), mesh)
	var picture := MeshInstance3D.new()
	picture.mesh = mesh
	add_child(picture)
	add_child(body)
	add_child(_blocker(runs[index]))


## m of the letters of [param text], smaller when it does not fit in [param room] m.
func _fit(text: String, room: float) -> float:
	return minf(letters, (room - 0.4) / Spray.width(text, 1.0))


## One piece with the same height all along, with the dirt of the rain at its foot.
func _add_piece(tool: SolidTool, body: StaticBody3D, from: float, to: float, height: float) -> void:
	var middle := Vector3(-THICK / 2.0, height / 2.0, (from + to) / 2.0)
	var size := Vector3(THICK, height, to - from)
	tool.add_box(middle, size, PAINT if height == HEIGHT else BRICK)
	if height == HEIGHT:
		tool.add_box(
			Vector3(middle.x, 0.11, middle.z), size * Vector3(1.03, 0, 1) + Vector3.UP * 0.22, STAIN
		)
	body.add_child(_shape(middle, size))


static func _shape(middle: Vector3, size: Vector3) -> CollisionShape3D:
	var box := BoxShape3D.new()
	box.size = size
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position = middle
	return shape


static func _blocker(run: Vector2) -> StaticBody3D:
	var blocker := StaticBody3D.new()
	blocker.collision_layer = LAYER_BLOCKERS
	blocker.collision_mask = 0
	var middle := Vector3(-THICK / 2.0, BLOCKER_HEIGHT / 2.0, (run.x + run.y) / 2.0)
	blocker.add_child(_shape(middle, Vector3(THICK, BLOCKER_HEIGHT, run.y - run.x)))
	return blocker
