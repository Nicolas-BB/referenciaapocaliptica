class_name Litter
extends Node3D
## What people left along the road and at the stops (W83-A): papers, tires, trash bags, boxes,
## cones and crooked signs, only for the looks, and cans that roll when somebody kicks them. All of
## it falls in the same places on every PC, which the cans need to be the same ones through the
## network. The origin of the node is on the ground, in the middle of the city.

const CAN := preload("res://game/world/can.tscn")
const SEED := 503
const PIECE := 30.0  # m of road in each mesh
const PAPERS := 5  # in each piece
const THINGS := 2
const PLAZA_THINGS := 6
const PLAZA_PAPERS := 10
## m from the bus where the sides of each open area end: the shopping street has shops after that.
const PLAZA_ENDS: Array[float] = [40.0, 40.0, 40.0, 21.0]
const CANS := 5  # at each stop
const TUNNEL_CANS := 4
## m from the middle of the road: at its edge, out of the way of the bus.
const EDGE := Vector2(5.9, 7.2)
const SIGN_SIDE := 6.8  # m

const PAPER := Color(0.6, 0.59, 0.55)
const RUBBER := Color(0.05, 0.05, 0.055)
const BAG := Color(0.07, 0.07, 0.09)
const CARDBOARD := Color(0.4, 0.29, 0.18)
const ORANGE := Color(0.8, 0.25, 0.05)
const WHITE := Color(0.7, 0.7, 0.7)
const YELLOW := Color(0.75, 0.55, 0.05)
const POST := Color(0.25, 0.25, 0.27)

var _random := RandomNumberGenerator.new()
var _material := StandardMaterial3D.new()
var _tool: SurfaceTool
var _cans := 0


func _ready() -> void:
	_random.seed = SEED
	_material.vertex_color_use_as_albedo = true
	_material.vertex_color_is_srgb = true
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var count := ceili(BusRoute.length() / PIECE)
	for index in count:
		_litter_road(index * BusRoute.length() / count, BusRoute.length() / count)
	for stop in BusRoute.STOPS.size():
		if stop > 0:
			_litter_plaza(BusRoute.stop_pose(stop), PLAZA_ENDS[stop])
		for can in CANS:
			var side := _random.randf_range(-6.5, 0.0)  # the other side is of the bus
			_add_can(BusRoute.stop_way(stop) + _random.randf_range(-16.0, 16.0), side)
	for can in TUNNEL_CANS:
		_add_can(RoadRules.tunnel_middle() + _random.randf_range(-16.0, 16.0), _edge())
	_add_dirt_sign()


func _litter_road(from: float, length: float) -> void:
	_begin()
	for index in PAPERS:
		var side := _random.randf_range(-EDGE.y, EDGE.y)
		_add_paper(_on_road(from + _random.randf() * length, side))
	for index in THINGS:
		_add_thing(_on_road(from + _random.randf() * length, _edge()))
	_finish()


## Along the two sides of the open area of a region, where nothing is built.
func _litter_plaza(bus: Transform3D, end: float) -> void:
	_begin()
	for index in PLAZA_THINGS + PLAZA_PAPERS:
		var away := _random.randf_range(16.0, 19.5) * (1.0 if index % 2 == 0 else -1.0)
		var place := bus * Vector3(_random.randf_range(8.0, end), 0.0, away)
		var at := Transform3D(Basis(Vector3.UP, _random.randf() * TAU), place)
		if index < PLAZA_THINGS:
			_add_thing(at)
		else:
			_add_paper(at)
	_finish()


## One of the two edges of the road.
func _edge() -> float:
	return _random.randf_range(EDGE.x, EDGE.y) * (1.0 if _random.randf() < 0.5 else -1.0)


func _on_road(along: float, side: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, _random.randf() * TAU), Road.point(along, side))


func _add_can(along: float, side: float) -> void:
	var can := CAN.instantiate() as Node3D
	can.name = "Can%d" % _cans  # the same name on every PC, for the network
	_cans += 1
	can.transform = _on_road(along, side)
	add_child(can)


func _add_paper(at: Transform3D) -> void:
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(0.21, 0.3)
	_add(sheet, at.translated(Vector3.UP * 0.03), PAPER.darkened(_random.randf() * 0.4))


func _add_thing(at: Transform3D) -> void:
	match _random.randi() % 5:
		0:
			_add_tires(at)
		1:
			_add_bags(at)
		2:
			_add_cone(at)
		3:
			_add_box(at)
		4:
			_add_crooked_sign(at)


func _add_tires(at: Transform3D) -> void:
	var tire := TorusMesh.new()
	tire.inner_radius = 0.17
	tire.outer_radius = 0.34
	tire.rings = 12
	tire.ring_segments = 6
	for index in _random.randi_range(1, 3):
		var aside := Vector3(_random.randf_range(-0.06, 0.06), 0.09 + 0.17 * index, 0.0)
		_add(tire, at.translated_local(aside), RUBBER)


func _add_bags(at: Transform3D) -> void:
	var bag := SphereMesh.new()
	bag.radius = 0.34
	bag.height = 0.56
	bag.radial_segments = 7
	bag.rings = 4
	var knot := CylinderMesh.new()
	knot.top_radius = 0.07
	knot.bottom_radius = 0.02
	knot.height = 0.14
	knot.radial_segments = 5
	knot.rings = 1
	for index in _random.randi_range(1, 3):
		var aside := Vector3(index * 0.5, 0.22, _random.randf_range(-0.2, 0.2))
		var place := at.translated_local(aside)
		place.basis = place.basis.scaled(Vector3.ONE * _random.randf_range(0.8, 1.15))
		_add(bag, place, BAG)
		_add(knot, place.translated_local(Vector3.UP * 0.32), BAG)


func _add_cone(at: Transform3D) -> void:
	var fallen := _random.randf() < 0.5
	if fallen:
		at = at.translated_local(Vector3.UP * 0.15).rotated_local(Vector3.RIGHT, 1.35)
	var foot := BoxMesh.new()
	foot.size = Vector3(0.36, 0.04, 0.36)
	_add(foot, at.translated_local(Vector3.UP * 0.02), ORANGE)
	_add(_cone_part(0.14, 0.09, 0.22), at.translated_local(Vector3.UP * 0.15), ORANGE)
	_add(_cone_part(0.09, 0.06, 0.12), at.translated_local(Vector3.UP * 0.32), WHITE)
	_add(_cone_part(0.06, 0.02, 0.16), at.translated_local(Vector3.UP * 0.46), ORANGE)


func _cone_part(bottom: float, top: float, height: float) -> CylinderMesh:
	var part := CylinderMesh.new()
	part.bottom_radius = bottom
	part.top_radius = top
	part.height = height
	part.radial_segments = 8
	part.rings = 1
	return part


func _add_box(at: Transform3D) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(0.55, 0.38, 0.42) * _random.randf_range(0.8, 1.2)
	_add(box, at.translated_local(Vector3.UP * box.size.y / 2.0), CARDBOARD)


func _add_crooked_sign(at: Transform3D) -> void:
	var tilt := _random.randf_range(0.12, 0.35)
	at = at.rotated_local(Vector3.RIGHT, tilt)
	_add_post(at, 2.1)
	var plate := BoxMesh.new()
	plate.size = Vector3(0.6, 0.6, 0.02)
	var top := at.translated_local(Vector3(0.0, 1.8, 0.05))
	_add(plate, top.rotated_local(Vector3.BACK, PI / 4.0), YELLOW)


## Tells the ones on the bus, and the ones on foot, that the asphalt ends.
func _add_dirt_sign() -> void:
	var along := BusRoute.stop_way(RoadRules.DIRT_STOP) + RoadRules.DIRT_AWAY
	var at := Transform3D(BusRoute.pose(along).basis, Road.point(along, SIGN_SIDE))
	at = at.rotated_local(Vector3.BACK, 0.1)
	_begin()
	_add_post(at, 2.2)
	var plate := BoxMesh.new()
	plate.size = Vector3(1.5, 0.75, 0.03)
	_add(plate, at.translated_local(Vector3(0.0, 1.95, 0.05)), YELLOW)
	_finish()
	var text := Label3D.new()
	text.text = "FIM DO\nASFALTO"
	text.font_size = 64
	text.pixel_size = 0.004
	text.outline_size = 0
	text.modulate = Color.BLACK
	text.shaded = true
	text.transform = at.translated_local(Vector3(0.0, 1.95, 0.075))
	add_child(text)


func _add_post(at: Transform3D, height: float) -> void:
	var post := BoxMesh.new()
	post.size = Vector3(0.06, height, 0.06)
	_add(post, at.translated_local(Vector3.UP * height / 2.0), POST)


func _begin() -> void:
	_tool = SurfaceTool.new()
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tool.set_material(_material)


func _finish() -> void:
	var picture := MeshInstance3D.new()
	picture.mesh = _tool.commit()
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	picture.visibility_range_end = 70.0
	add_child(picture)


## Everything of a piece goes in one mesh, with the color in the points: it is drawn at once.
func _add(mesh: PrimitiveMesh, at: Transform3D, color: Color) -> void:
	var arrays := mesh.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	_tool.set_color(color)
	for index: int in arrays[Mesh.ARRAY_INDEX]:
		_tool.set_normal((at.basis * normals[index]).normalized())
		_tool.add_vertex(at * points[index])
