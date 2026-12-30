class_name Road
extends Node3D
## The road between the stops, with its lamps, built by code along the [BusRoute] (W72-A). Near a
## stop there is none: each region, and the street of the first stop, brings its own piece. It is
## only a picture, on the ground of the [Field]. The origin of the node is on the ground, in the
## middle of the city.

const WIDTH := 15.0  # m
const LANE := 2.9  # m from the middle of the road to the middle of the bus, on its right
const STOP_HALF := 20.0  # m of road each stop brings, before and after the bus
const PIECE := 24.0  # m of each mesh: it only gets the light of 8 lamps
const STEP := 3.0  # m between two rows of points: the curves look round
const LINE_WIDTH := 0.15  # m
const DASH := 3.0  # m of line, and as much with none
const LINE_HEIGHT := 0.01  # m
const LAMP_SPACE := 34.0  # m between two lamps, more or less
const LAMP_SIDE := 6.1  # m from the middle of the road, on the left of the bus
const LAMP := preload("res://game/world/street_lamp.tscn")
## m: the pieces of broken asphalt, along the road and across it.
const TILE := Vector2(0.75, 0.75)
const TILE_HEIGHT := 0.02  # m
const TILE_ROUGH := 0.35  # m their corners move
const PATCH := 4.0  # m: about the size of the holes in the asphalt
const RUTS: Array[float] = [-4.4, -1.4, 1.4, 4.4]  # m from the middle: where the wheels go
const RUT_WIDTH := 0.5  # m

@export var asphalt: Material
@export var paint: Material
@export var earth: Material
@export var rut: Material

var _lamps := 0
var _patches := FastNoiseLite.new()


func _ready() -> void:
	_patches.frequency = 1.0 / PATCH
	for stop in BusRoute.STOPS.size():
		var start := BusRoute.stop_way(stop) + STOP_HALF
		var length := BusRoute.between(stop, 1) - 2.0 * STOP_HALF
		_build_leg(start, length)
		_add_lamps(stop)


## The point of the road [param side] m to the right of its middle, [param along] m after the first
## stop.
static func point(along: float, side: float, height := 0.0) -> Vector3:
	return BusRoute.pose(along) * Vector3(side - LANE, height, 0.0)


func _build_leg(start: float, length: float) -> void:
	var count := ceili(length / PIECE)
	var size := length / count
	for index in count:
		var from := start + index * size
		var mesh := ArrayMesh.new()
		if RoadRules.asphalt(from) >= 1.0 and RoadRules.asphalt(from + size) >= 1.0:
			_add_strip(mesh, from, size, WIDTH, 0.0, asphalt)
		else:
			_add_dirt(mesh, from, size)
		var dash := from + fposmod(start - from, 2.0 * DASH)
		while dash < from + size:
			if RoadRules.asphalt(dash) >= 1.0 and RoadRules.asphalt(dash + DASH) >= 1.0:
				_add_strip(mesh, dash, DASH, LINE_WIDTH, LINE_HEIGHT, paint)
			dash += 2.0 * DASH
		var picture := MeshInstance3D.new()
		picture.mesh = mesh
		add_child(picture)


## The dirt road (W80-A): earth with the marks of the wheels, under what is left of the asphalt.
func _add_dirt(mesh: ArrayMesh, from: float, length: float) -> void:
	_add_strip(mesh, from, length, WIDTH, 0.0, earth)
	for side in RUTS:
		_add_strip(mesh, from, length, RUT_WIDTH, LINE_HEIGHT, rut, side)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(asphalt)
	tool.set_normal(Vector3.UP)
	var any := false
	var across := roundi(WIDTH / TILE.y)
	for row in range(floori(from / TILE.x), floori((from + length) / TILE.x)):
		for column in across:
			if _hole(row, column) < RoadRules.asphalt((row + 0.5) * TILE.x):
				_add_tile(tool, row, column)
				any = true
	if any:
		tool.commit(mesh)


func _add_tile(tool: SurfaceTool, row: int, column: int) -> void:
	for corner: Vector2i in [
		Vector2i(0, 0),
		Vector2i(1, 0),
		Vector2i(0, 1),
		Vector2i(0, 1),
		Vector2i(1, 0),
		Vector2i(1, 1)
	]:
		var at := Vector2i(row, column) + corner
		# The corners are shared by the tiles around them: with all of them, there is no gap.
		var along := at.x * TILE.x + (_roll(at.x, at.y + 50) - 0.5) * TILE_ROUGH
		var side := at.y * TILE.y - WIDTH / 2.0 + (_roll(at.x, at.y + 90) - 0.5) * TILE_ROUGH
		tool.set_uv(Vector2(side, along))
		tool.add_vertex(point(along, side, TILE_HEIGHT))


## How soon the asphalt breaks there, from 0 (the last one to break) to 1: close places break
## together, so the holes are bigger than the tiles.
func _hole(row: int, column: int) -> float:
	var noise := _patches.get_noise_2d(row * TILE.x, column * TILE.y)
	return clampf(0.5 + noise * 0.8 + (_roll(row, column) - 0.5) * 0.2, 0.01, 0.99)


## A number from 0 to 1, always the same for each place.
func _roll(row: int, column: int) -> float:
	return fposmod(sin(row * 12.9898 + column * 78.233) * 43758.5453, 1.0)


## A strip of the road, with its middle [param middle] m to the right of the middle of the road.
func _add_strip(
	mesh: ArrayMesh,
	from: float,
	length: float,
	width: float,
	height: float,
	material: Material,
	middle := 0.0
) -> void:
	var rows := ceili(length / STEP)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(material)
	tool.set_normal(Vector3.UP)
	for row in rows + 1:
		var along := from + length * row / rows
		for side: float in [-width / 2.0, width / 2.0]:
			tool.set_uv(Vector2(side, along))
			tool.add_vertex(point(along, middle + side, height))
	for row in rows:
		var first := row * 2
		for corner: int in [0, 2, 1, 1, 2, 3]:
			tool.add_index(first + corner)
	tool.commit(mesh)


## Where the lamps after the stop [param stop] are, in m after the first stop.
static func lamp_places(stop: int) -> PackedFloat32Array:
	var start := BusRoute.stop_way(stop) + STOP_HALF
	var length := BusRoute.between(stop, 1) - 2.0 * STOP_HALF
	var count := roundi(length / LAMP_SPACE)
	var places := PackedFloat32Array()
	for index in count:
		var along := start + length * (index + 0.5) / count
		if RoadRules.has_lamp(along):
			places.append(along)
	return places


func _add_lamps(stop: int) -> void:
	for along in lamp_places(stop):
		var lamp := LAMP.instantiate() as Node3D
		(lamp.get_node("Failure") as LampFailure).state = RoadRules.lamp_state(_lamps)
		_lamps += 1
		var turn := BusRoute.pose(along).basis
		lamp.transform = Transform3D(turn, point(along, -LAMP_SIDE))
		add_child(lamp)
