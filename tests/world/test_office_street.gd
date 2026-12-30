extends GutTest
## Tests for the street of the office (W119-A, W120-A, X305-A): nothing new may be in the way of
## the bus, the vacant lot has ways in and out, and nobody climbs where the zombies do not reach.

const STREET := preload("res://game/world/office_street.tscn")
const CAR := preload("res://game/world/parked_car.tscn")
const BUS_LANE := Rect2(1.2, -20, 3.4, 40)  # with a little more on each side
const LOWEST_CLIMB := 0.3  # m: whatever is lower is a step
const NARROWEST := 2.5  # m
const WALKER := 0.5  # m from the middle of a zombie to its side

var _street: Node3D


func before_each() -> void:
	_street = add_child_autofree(STREET.instantiate()) as Node3D


## The box of [param shape] in the space of the street.
func _box(shape: CollisionShape3D) -> AABB:
	var place := _street.global_transform.affine_inverse() * shape.global_transform
	return place * shape.shape.get_debug_mesh().get_aabb()


func _shapes(path: String) -> Array[CollisionShape3D]:
	var found: Array[CollisionShape3D] = []
	found.assign(_street.get_node(path).find_children("*", "CollisionShape3D", true, false))
	return found


func test_the_lane_of_the_bus_is_free() -> void:
	for path: String in ["Cars", "Things", "Lot", "Edges"]:
		for shape in _shapes(path):
			var box := _box(shape)
			var flat := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
			assert_false(flat.intersects(BUS_LANE), "%s %s" % [shape.get_path(), flat])


func test_the_way_out_of_the_office_is_free() -> void:
	var way := Rect2(4.6, -12, 2.9, 10)
	for shape in _shapes("Things"):
		var box := _box(shape)
		var flat := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
		assert_false(flat.intersects(way), str(shape.get_path()))


func test_the_openings_of_the_lot_are_wide_and_free() -> void:
	var wall: LotWall = _street.get_node("Lot/Wall")
	for index in wall.runs.size() - 1:
		var from := wall.runs[index].y
		var to := wall.runs[index + 1].x
		assert_gte(to - from, NARROWEST)
		var opening := Rect2(wall.position.x - 0.8, from, 1.6, to - from)
		for path: String in ["Things", "Edges", "Lot/Rubble", "Lot/Sofa"]:
			for shape in _shapes(path):
				var box := _box(shape)
				var flat := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
				assert_lt(flat.intersection(opening).size.y, 1.0, str(shape.get_path()))


func test_the_corn_leaves_the_lot() -> void:
	var lot := _street.get_node("Lot/Ground") as MeshInstance3D
	var edge := lot.position.x - (lot.mesh as PlaneMesh).size.x / 2.0
	assert_almost_eq(CornRules.clearing(0).position.x + Road.LANE, edge, 1.0)


func test_the_players_do_not_climb_the_cars_nor_the_wall() -> void:
	for path: String in ["Cars", "Lot/Wall", "Lot/Sofa", "Lot/Rubble", "Things/Trestle1"]:
		var high := 0.0
		for shape in _shapes(path):
			var body := shape.get_parent() as StaticBody3D
			if body.collision_layer & 8:
				high = maxf(high, _box(shape).end.y)
		assert_gt(high, 5.0, path)


func test_each_kind_of_car_is_as_big_as_what_stops_people() -> void:
	for kind: ParkedCar.Kind in ParkedCar.Kind.values():
		var car := CAR.instantiate() as ParkedCar
		car.kind = kind
		add_child_autofree(car)
		var picture: MeshInstance3D = car.find_children("*", "MeshInstance3D", true, false)[0]
		var size := picture.mesh.get_aabb().size
		assert_almost_eq(size.z, ParkedCar.LENGTHS[kind], 0.25)
		assert_almost_eq(size.x, ParkedCar.WIDTH, 0.3)
		assert_almost_eq(size.y, float(ParkedCar.CABINS[kind][4]), 0.1)


func test_equal_cars_share_one_mesh() -> void:
	var meshes: Array[Mesh] = []
	for index in 2:
		var car := add_child_autofree(CAR.instantiate()) as ParkedCar
		meshes.append((car.find_children("*", "MeshInstance3D", true, false)[0]).mesh)
	assert_eq(meshes[0], meshes[1])


func test_the_words_on_the_walls_only_use_letters_that_exist() -> void:
	var wall: LotWall = _street.get_node("Lot/Wall")
	for index in wall.words.size():
		for letter in wall.words[index].replace(" ", ""):
			assert_true(Spray.LETTERS.has(letter), letter)
	# The longest words are the ones that would not fit: nothing goes over the ends of the wall.
	for picture: MeshInstance3D in wall.find_children("*", "MeshInstance3D", true, false):
		var box := picture.mesh.get_aabb()
		var fits := false
		for run in wall.runs:
			fits = fits or (box.position.z > run.x - 0.05 and box.end.z < run.y + 0.05)
		assert_true(fits, str(box))
