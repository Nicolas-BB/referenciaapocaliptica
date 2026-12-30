extends GutTest
## Tests for the places of Ivaiporã by the road (W107-A): the torii, the lake, the araucaria and
## the church.

const TORII := preload("res://game/world/torii.tscn")
const LAKE := preload("res://game/world/lake.tscn")
const ARAUCARIA := preload("res://game/world/araucaria.tscn")
const CHURCH := preload("res://game/world/church.tscn")
const SCENES: Array[PackedScene] = [TORII, LAKE, ARAUCARIA, CHURCH]


func test_the_city_has_them_in_the_order_of_the_rules() -> void:
	var state := (load("res://game/world/city.tscn") as PackedScene).get_state()
	var found: Array[String] = []
	for index in state.get_node_count():
		if state.get_node_path(index, true) == ^"./Land/Roadside":
			found.append(state.get_node_instance(index).resource_path)
	assert_eq(found, SCENES.map(func(scene: PackedScene) -> String: return scene.resource_path))


func test_what_is_solid_fits_in_the_clearing() -> void:
	for place in SCENES.size():
		var scene := add_child_autofree(SCENES[place].instantiate()) as Node3D
		for shape: CollisionShape3D in scene.find_children("*", "CollisionShape3D", true, false):
			var at := scene.global_transform.affine_inverse() * shape.global_transform
			for corner in _corners(shape.shape):
				var point := at * corner
				var away := Vector2(point.x, point.z).length()
				assert_lt(away, RoadsideRules.REACHES[place], "%s %s" % [scene.name, shape.name])


func test_the_players_pass_under_the_torii() -> void:
	var torii := add_child_autofree(TORII.instantiate()) as Node3D
	var way := AABB(Vector3(-1.2, 0.1, -7), Vector3(2.4, 2.6, 14))
	for shape: CollisionShape3D in torii.find_children("*", "CollisionShape3D", false, false):
		var size := (shape.shape as BoxShape3D).size
		assert_false(AABB(shape.position - size / 2.0, size).intersects(way), shape.name)


func test_the_water_stops_the_players_and_not_the_shots() -> void:
	var lake := add_child_autofree(LAKE.instantiate()) as Node3D
	var blocker := lake.get_node("Blocker") as StaticBody3D
	assert_eq(blocker.collision_layer, Lake.LAYER_BLOCKERS)


func test_no_zombie_comes_out_inside_the_church_or_in_the_water() -> void:
	assert_lt(Church.SOLID, OpenArea.ROOF_HEIGHT, "the church counts as a roof")
	var lake := add_child_autofree(LAKE.instantiate()) as Node3D
	var hole := lake.get_node("Hole") as NavigationObstacle3D
	assert_true(hole.affect_navigation_mesh)
	assert_true(hole.is_in_group(WalkMap.SOURCE_GROUP))
	assert_eq(hole.vertices.size(), Lake.outline().size())


func test_the_swan_boats_never_leave_the_water() -> void:
	var lake := add_child_autofree(LAKE.instantiate()) as Node3D
	var water := Lake.outline()
	var boats := lake.find_children("Swan*", "Node3D", false, false)
	assert_eq(boats.size(), 3)
	for boat: SwanBoat in boats:
		for side in 12:
			var out := Vector2.from_angle(side * TAU / 12.0) * (1.7 + SwanBoat.DRIFT)
			var point := Vector2(boat.position.x, boat.position.z) + out
			assert_true(Geometry2D.is_point_in_polygon(point, water), boat.name)


func _corners(shape: Shape3D) -> PackedVector3Array:
	if shape is ConvexPolygonShape3D:
		return (shape as ConvexPolygonShape3D).points
	var corners := PackedVector3Array()
	var half := (shape as BoxShape3D).size / 2.0
	for x: float in [-half.x, half.x]:
		for z: float in [-half.z, half.z]:
			corners.append(Vector3(x, 0, z))
	return corners
