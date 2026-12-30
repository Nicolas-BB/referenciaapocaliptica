class_name RoadEdges
extends Node3D
## What stands by the road between the stops (W117-A), where [RoadEdgeRules] says: loose trees,
## wooden poles with their wires, traffic signs and weeds. Only the trunks and the poles stop
## somebody. All of it is the same on every PC. The origin is on the ground, in the middle of the
## city.

const TREE := preload("res://game/world/street_tree.tscn")

const POLE_HEIGHT := 8.6  # m
const POLE_WIDTH := Vector2(0.32, 0.2)  # m, on the ground and at the top
const POLE_FAR := 90.0  # m from the camera
const ARM := 8.0  # m over the ground
const WIRES: Array[float] = [-0.8, 0.0, 0.8]  # m from the pole, across the road
const WIRE_WIDTH := 0.035  # m
const WIRE_PARTS := 6
const SAG := 0.7  # m the wire goes down in the middle
const BOX_EACH := 3  # one pole in this many has a transformer

const WEED_KINDS := 4
const WEED_BUNCHES := 3  # in each weed
const WEED_WIDE := 0.028  # m of each blade, for each m of height
const WEED_PIECE := 24.0  # m of road in each patch
const WEEDS := 200  # in each patch
const WEED_SIDE := Vector2(7.4, 11.3)  # m from the middle of the road
const WEED_TALL := Vector2(0.25, 0.85)  # m
const WEED_FAR := 42.0  # m from the camera

# The alpha of a color is how much the part rusts.
const STEEL := Color(0.36, 0.37, 0.38, 0.7)
const GLASS := Color(0.3, 0.36, 0.33, 0.0)
const WIRE := Color(0.03, 0.03, 0.035, 0.0)
const WOOD := Color(0.3, 0.24, 0.18)

@export var wood: Material

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = RoadEdgeRules.SEED
	var weeds := _grow_weeds()
	for stop in BusRoute.STOPS.size():
		_add_trees(stop)
		_add_poles(stop)
		_add_signs(stop)
		_add_weeds(stop, weeds)


## One weed alone, drawn like the ones by the road, for the menu to draw before the match (see
## [MenuBackdrop]).
static func sample() -> MultiMeshInstance3D:
	var tool := SolidTool.new()
	tool.add_triangle(Vector3.ZERO, Vector3.RIGHT, Vector3.UP, Vector3.UP, Kerb.GREEN)
	var picture := MultiMeshInstance3D.new()
	picture.multimesh = MultiMesh.new()
	picture.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	picture.multimesh.mesh = tool.commit(StreetTree.paint())
	picture.multimesh.instance_count = 1
	picture.multimesh.set_instance_transform(0, Transform3D.IDENTITY)
	return picture


## The ground at a place of the road, with -Z to where the bus goes.
static func _pose(place: Vector2) -> Transform3D:
	return Transform3D(BusRoute.pose(place.x).basis, Road.point(place.x, place.y))


func _add_trees(stop: int) -> void:
	for place in RoadEdgeRules.trees(stop):
		var tree := TREE.instantiate() as StreetTree
		tree.kind = _random.randi() % StreetTree.KINDS
		# Its crown leans to +X. On the left it is over the road, and on the right it goes the
		# other way, out of the wires.
		var turn := _random.randf_range(-0.7, 0.7)
		tree.transform = _pose(place).rotated_local(Vector3.UP, turn)
		add_child(tree)


func _add_poles(stop: int) -> void:
	var places := RoadEdgeRules.poles(stop)
	for index in places.size():
		var pose := _pose(places[index])
		var tool := SolidTool.new()
		tool.add_rod(Vector3.DOWN * 0.3, Vector3.UP * POLE_HEIGHT, POLE_WIDTH, WOOD, 9)
		tool.add_box(Vector3(0, ARM, 0.14), Vector3(2.0, 0.13, 0.1), WOOD)
		var mesh := tool.commit(wood)
		tool = SolidTool.new()
		_add_metal(tool, index % BOX_EACH == 1)
		if index + 1 < places.size() and RoadEdgeRules.are_wired(places[index], places[index + 1]):
			_add_wires(tool, pose.affine_inverse() * _pose(places[index + 1]))
		var picture := MeshInstance3D.new()
		picture.mesh = tool.commit(BusLook.paint(), mesh)
		picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		picture.visibility_range_end = POLE_FAR
		picture.transform = pose
		add_child(picture)
		_add_post(pose)


## The insulators, the braces of the arm and, in some of them, a transformer.
func _add_metal(tool: SolidTool, with_box: bool) -> void:
	for side in WIRES:
		var foot := Vector3(side, ARM + 0.06, 0.14)
		tool.add_rod(foot, foot + Vector3.UP * 0.16, Vector2(0.1, 0.06), GLASS, 6)
	for side: float in [-1.0, 1.0]:
		var low := Vector3(side * 0.1, ARM - 0.6, 0.12)
		tool.add_rod(low, Vector3(side * 0.65, ARM - 0.04, 0.14), Vector2.ONE * 0.04, STEEL, 4)
	if with_box:
		var foot := Vector3(0, ARM - 1.75, 0.42)
		tool.add_rod(foot, foot + Vector3.UP * 0.85, Vector2(0.5, 0.5), STEEL, 10)
		tool.add_box(foot + Vector3(0, 0.45, -0.25), Vector3(0.16, 0.5, 0.2), STEEL)
		for side: float in [-0.13, 0.13]:
			var top := foot + Vector3(side, 0.85, 0)
			tool.add_rod(top, top + Vector3.UP * 0.2, Vector2(0.08, 0.05), GLASS, 5)


## The wires to the [param next] pole, in the space of this one: they sag in the middle.
func _add_wires(tool: SolidTool, next: Transform3D) -> void:
	for side in WIRES:
		var end := Vector3(side, ARM + 0.2, 0.14)
		var last := end
		for part in range(1, WIRE_PARTS + 1):
			var way := part / float(WIRE_PARTS)
			var point := end.lerp(next * end, way) + Vector3.DOWN * SAG * 4.0 * way * (1.0 - way)
			tool.add_rod(last, point, Vector2.ONE * WIRE_WIDTH, WIRE, 3, false)
			last = point


func _add_post(pose: Transform3D) -> void:
	var post := CylinderShape3D.new()
	post.radius = POLE_WIDTH.x / 2.0
	post.height = 5.0
	var shape := CollisionShape3D.new()
	shape.shape = post
	shape.position.y = post.height / 2.0
	var body := StaticBody3D.new()
	body.collision_layer = Field.LAYER_WORLD
	body.collision_mask = 0
	body.add_to_group(WalkMap.SOURCE_GROUP)
	body.transform = pose
	body.add_child(shape)
	add_child(body)


func _add_signs(stop: int) -> void:
	for mark in RoadEdgeRules.signs(stop):
		var board := RoadSign.new()
		board.build(mark, RoadEdgeRules.distance_to(mark.stop, mark.place.x))
		board.transform = _pose(mark.place)
		var tilt := _random.randf_range(-RoadSign.TILT, RoadSign.TILT)
		board.rotate_object_local(Vector3.BACK, tilt)
		add_child(board)


## A few weeds 1 m tall, for the patches to repeat.
func _grow_weeds() -> Array[ArrayMesh]:
	var kinds: Array[ArrayMesh] = []
	for index in WEED_KINDS:
		var tool := SolidTool.new()
		var color := Kerb.GREEN.lerp(Kerb.DRY, index / float(WEED_KINDS - 1))
		for bunch in WEED_BUNCHES:
			var foot := Vector3(_random.randf_range(-0.3, 0.3), 0, _random.randf_range(-0.3, 0.3))
			var height := _random.randf_range(0.6, 1.0)
			Kerb.add_weed(tool, _random, foot, height, color, WEED_WIDE)
		kinds.append(tool.commit(StreetTree.paint()))
	return kinds


func _add_weeds(stop: int, kinds: Array[ArrayMesh]) -> void:
	var start := BusRoute.stop_way(stop) + Road.STOP_HALF
	var length := BusRoute.between(stop, 1) - 2.0 * Road.STOP_HALF
	var count := ceili(length / WEED_PIECE)
	for index in count:
		var from := start + length * index / count
		var middle := Road.point(from + length / count / 2.0, 0.0)
		for kind in kinds:
			var places: Array[Transform3D] = []
			for weed in roundi(WEEDS / float(kinds.size())):
				var along := from + _random.randf() * length / count
				var side := _random.randf_range(WEED_SIDE.x, WEED_SIDE.y)
				side *= 1.0 if _random.randf() < 0.5 else -1.0
				if RoadRules.in_tunnel(along, 2.0):
					continue
				var tall := _random.randf_range(WEED_TALL.x, WEED_TALL.y)
				var turn := Basis(Vector3.UP, _random.randf() * TAU).scaled(Vector3.ONE * tall)
				places.append(Transform3D(turn, Road.point(along, side) - middle))
			if not places.is_empty():
				_add_patch(kind, places, middle)


func _add_patch(kind: ArrayMesh, places: Array[Transform3D], middle: Vector3) -> void:
	var patch := MultiMesh.new()
	patch.transform_format = MultiMesh.TRANSFORM_3D
	patch.mesh = kind
	patch.instance_count = places.size()
	for index in places.size():
		patch.set_instance_transform(index, places[index])
	var picture := MultiMeshInstance3D.new()
	picture.multimesh = patch
	picture.position = middle
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	picture.visibility_range_end = WEED_FAR
	add_child(picture)
