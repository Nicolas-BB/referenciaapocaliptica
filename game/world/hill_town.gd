class_name HillTown
extends Node3D
## Hills far away with a small town on them (W114-A): houses with orange tiled roofs, some with a
## light in the window, trees and street lamps. They are smaller than real ones, to look farther.
## Only for the looks, and out of the map: nobody gets there. All of it is one mesh. The origin is
## on the ground, in the middle of its front, which looks at +Z, and the hills go to -Z.

const STEP := 6.0  # m between two points of the ground
const DEEP := 66.0  # m, from the front to the back
const SINK := 3.0  # m under the ground at its ends, behind the bank of the field
const TILES: Array[Color] = [
	Color(0.85, 0.5, 0.27), Color(0.78, 0.43, 0.23), Color(0.9, 0.56, 0.32), Color(0.68, 0.4, 0.26)
]
const WALLS: Array[Color] = [
	Color(0.7, 0.67, 0.6), Color(0.66, 0.59, 0.46), Color(0.56, 0.6, 0.58), Color(0.67, 0.54, 0.46)
]
const TILE_SHINE := 0.16  # the blue moon would turn the orange into brown
const WINDOW := Color(1.0, 0.72, 0.34, 0.9)
const LAMP := Color(1.0, 0.66, 0.3, 1.0)
const GRASS := Color(0.2, 0.27, 0.15, 0.0)
const WOODS := Color(0.12, 0.19, 0.1, 0.0)

@export var length := 190.0  # m along X
@export var houses := 80
@export var trees := 150
@export var lamps := 16
@export var random_seed := 114
@export var material: ShaderMaterial

var _random := RandomNumberGenerator.new()
var _hills := FastNoiseLite.new()


func _ready() -> void:
	_random.seed = random_seed
	_hills.seed = random_seed
	_hills.frequency = 0.014
	var tool := SolidTool.new()
	_add_ground(tool)
	var places: Array[Vector2] = []
	for index in houses * 6:
		if places.size() == houses:
			break
		var place := _draw_place(0.75)
		if places.all(func(other: Vector2) -> bool: return other.distance_to(place) > 7.5):
			places.append(place)
			_add_house(tool, place)
	for index in trees:
		_add_tree(tool, _draw_place(1.0))
	for index in lamps:
		var place := _draw_place(0.7)
		var top := Vector3(place.x, height_at(place) + 3.6, place.y)
		tool.add_ball(top, Vector3.ONE * 0.6, LAMP, 5)
	var picture := MeshInstance3D.new()
	picture.mesh = tool.commit(material)
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)


## m over the ground of the hills at [param place], as (x, z). They go down at both ends.
func height_at(place: Vector2) -> float:
	var back := clampf(-place.y / DEEP, 0.0, 1.0)
	var side := clampf((length / 2.0 - absf(place.x)) / 45.0, 0.0, 1.0)
	var rough := 0.75 + 0.6 * _hills.get_noise_2d(place.x, place.y * 0.6)
	return lerpf(-SINK, (6.0 + 24.0 * pow(back, 0.8)) * rough, smoothstep(0.0, 1.0, side))


func _draw_place(back: float) -> Vector2:
	var half := length / 2.0 - 16.0
	return Vector2(_random.randf_range(-half, half), -_random.randf_range(0.06, back) * DEEP)


func _add_ground(tool: SolidTool) -> void:
	for row in int(DEEP / STEP):
		for column in int(length / STEP):
			var from := Vector2(column * STEP - length / 2.0, -row * STEP)
			var corners: Array[Vector3] = []
			for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, -1), Vector2(0, -1)]:
				var place := from + corner * STEP
				corners.append(Vector3(place.x, height_at(place), place.y))
			var under := corners[0] + Vector3.DOWN * 50.0
			var color := GRASS.lerp(WOODS, _random.randf())
			tool.add_face([corners[0], corners[1], corners[2]], under, color)
			tool.add_face([corners[0], corners[2], corners[3]], under, color)


## A house with a roof of two sides, looking more or less at the front of the hill.
func _add_house(tool: SolidTool, place: Vector2) -> void:
	var size := Vector3(
		_random.randf_range(4.6, 7.0), _random.randf_range(1.9, 2.4), _random.randf_range(4.0, 5.2)
	)
	if _random.randf() < 0.12:
		size.y += 1.9  # two floors
	var turn := Basis(Vector3.UP, _random.randf_range(-0.5, 0.5))
	var foot := Vector3(place.x, height_at(place) - 0.4, place.y)
	var wall := Color(WALLS[_random.randi() % WALLS.size()], 0.0)
	tool.add_box(foot + Vector3.UP * (size.y / 2.0 - 1.0), size + Vector3.UP * 2.0, wall, turn)
	var tile := Color(TILES[_random.randi() % TILES.size()], TILE_SHINE)
	var half := Vector3(size.x / 2.0 + 0.4, 0, size.z / 2.0 + 0.5)
	var top := foot + Vector3.UP * size.y
	var ridge := top + Vector3.UP * size.z * 0.27
	var inside := top + Vector3.UP * 0.3
	var left := turn * Vector3(half.x, 0, 0)
	for side: float in [-1.0, 1.0]:
		var edge := top + turn * Vector3(0, 0, side * half.z)
		tool.add_face([edge - left, edge + left, ridge + left, ridge - left], inside, tile)
		var gable := side * left
		var deep := turn * Vector3(0, 0, half.z - 0.5)
		tool.add_face([top + gable + deep, top + gable - deep, ridge + gable], inside, wall)
	for index in 3:
		if _random.randf() < 0.65:
			continue
		var at := Vector3((index - 1) * size.x * 0.3, size.y * 0.6, size.z / 2.0 + 0.05)
		tool.add_box(foot + turn * at, Vector3(0.8, 0.75, 0.06), WINDOW, turn)


func _add_tree(tool: SolidTool, place: Vector2) -> void:
	var size := _random.randf_range(2.8, 5.0)
	var middle := Vector3(place.x, height_at(place) + size * 0.45, place.y)
	var color := WOODS.lerp(GRASS, _random.randf() * 0.6)
	tool.add_ball(middle, Vector3(size, size * _random.randf_range(0.9, 1.3), size), color, 6)
