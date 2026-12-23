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

@export var asphalt: Material
@export var paint: Material


func _ready() -> void:
	for stop in BusRoute.STOPS.size():
		var start := BusRoute.stop_way(stop) + STOP_HALF
		var length := BusRoute.between(stop, 1) - 2.0 * STOP_HALF
		_build_leg(start, length)
		_add_lamps(start, length)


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
		_add_strip(mesh, from, size, WIDTH, 0.0, asphalt)
		var dash := from + fposmod(start - from, 2.0 * DASH)
		while dash < from + size:
			_add_strip(mesh, dash, DASH, LINE_WIDTH, LINE_HEIGHT, paint)
			dash += 2.0 * DASH
		var picture := MeshInstance3D.new()
		picture.mesh = mesh
		add_child(picture)


func _add_strip(
	mesh: ArrayMesh, from: float, length: float, width: float, height: float, material: Material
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
			tool.add_vertex(point(along, side, height))
	for row in rows:
		var first := row * 2
		for corner: int in [0, 2, 1, 1, 2, 3]:
			tool.add_index(first + corner)
	tool.commit(mesh)


func _add_lamps(start: float, length: float) -> void:
	var count := roundi(length / LAMP_SPACE)
	for index in count:
		var along := start + length * (index + 0.5) / count
		var lamp := LAMP.instantiate() as Node3D
		var turn := BusRoute.pose(along).basis
		lamp.transform = Transform3D(turn, point(along, -LAMP_SIDE))
		add_child(lamp)
