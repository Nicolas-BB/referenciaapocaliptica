class_name SwanBoat
extends Node3D
## A pedal boat with the shape of a swan, like the ones of the lake of Ivaiporã (W107-A). It moves a
## little with the water, only for the looks, on each PC. The origin is on the water, and the front
## is -Z.

const DRIFT := 0.35  # m
const TURN := 0.18  # radians to each side
const BOB := 0.03  # m
const ROCK := 0.035  # radians
const MOVED_WITHIN := 45.0  # m from the camera
const BEAK := Color(0.85, 0.4, 0.06)
const SEAT := Color(0.12, 0.12, 0.13)
## The neck, from the hull to the head, (m over the water, m to the front).
const NECK: Array[Vector2] = [
	Vector2(0.45, 0.95), Vector2(0.85, 1.28), Vector2(1.25, 1.24), Vector2(1.6, 1.02)
]

@export var paint := Color(0.85, 0.85, 0.82)
@export var phase := 0.0  # radians: for them not to move together

var _time := 0.0

@onready var _start := position
@onready var _turn := rotation.y


func _ready() -> void:
	var balls := BlockArt.new()
	balls.add(Vector3(0, 0.2, 0.05), Vector3(1.3, 0.85, 2.6), paint)
	balls.add(Vector3(0, 0.62, 1.1), Vector3(0.6, 0.45, 0.9), paint, Basis(Vector3.RIGHT, -0.7))
	for side: float in [-1.0, 1.0]:
		var wing := Vector3(side * 0.58, 0.52, 0.15)
		balls.add(wing, Vector3(0.24, 0.6, 1.5), paint.darkened(0.12), Basis(Vector3.RIGHT, 0.15))
	balls.add(Vector3(0, 1.68, -1.14), Vector3(0.3, 0.28, 0.44), paint)
	for side: float in [-1.0, 1.0]:
		balls.add(Vector3(side * 0.13, 1.73, -1.24), Vector3.ONE * 0.06, Color.BLACK)
	var rods := BlockArt.new()
	for index in NECK.size() - 1:
		var from := Vector3(0, NECK[index].x, -NECK[index].y)
		var to := Vector3(0, NECK[index + 1].x, -NECK[index + 1].y)
		var width := 0.36 - 0.06 * index
		Torii.add_rod(rods, from, to, width, paint)
		balls.add(to, Vector3.ONE * width, paint)
	var boxes := BlockArt.new()
	boxes.add(Vector3(0, 1.63, -1.42), Vector3(0.11, 0.07, 0.24), BEAK)
	boxes.add(Vector3(0, 0.62, 0.1), Vector3(0.84, 0.12, 0.6), SEAT)
	boxes.add(Vector3(0, 0.85, 0.42), Vector3(0.84, 0.5, 0.1), SEAT, Basis(Vector3.RIGHT, 0.2))
	for art: BlockArt in [balls, rods, boxes]:
		art.grainy = false  # it moves
		add_child(art)
	balls.build(BlockArt.ball())
	rods.build(BlockArt.rod())
	boxes.build()


func _process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_3d()
	if camera == null or camera.global_position.distance_to(global_position) > MOVED_WITHIN:
		return
	position = _start + Vector3(sin(_time * 0.23 + phase), 0, sin(_time * 0.17 + phase)) * DRIFT
	position.y += sin(_time * 1.1 + phase) * BOB
	rotation.y = _turn + sin(_time * 0.13 + phase) * TURN
	rotation.z = sin(_time * 0.9 + phase) * ROCK
