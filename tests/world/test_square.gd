extends GutTest
## Tests for the pieces of Ivaiporã: the tower and the square (W103-A to W105-A) and the gate over
## the road (W106-A).

const TOWER := preload("res://game/world/eiffel_tower.tscn")
const GATE := preload("res://game/world/city_gate.tscn")
const BUS_HEIGHT := 4.0  # m, with room to spare


func _box(shape: CollisionShape3D) -> AABB:
	var size := (shape.shape as BoxShape3D).size
	return AABB(shape.position - size / 2.0, size)


func test_the_players_pass_under_the_tower() -> void:
	var tower := add_child_autofree(TOWER.instantiate()) as Node3D
	for shape: CollisionShape3D in tower.find_children("*", "CollisionShape3D", false, false):
		var foot := _box(shape)
		assert_false(foot.intersects(AABB(Vector3(-2, 0, -4), Vector3(4, 3, 8))), "along Z")
		assert_false(foot.intersects(AABB(Vector3(-4, 0, -2), Vector3(8, 3, 4))), "along X")


func test_the_tower_has_the_size_that_was_decided() -> void:
	var tower := add_child_autofree(TOWER.instantiate()) as Node3D
	var top := 0.0
	for picture: MeshInstance3D in tower.get_node("Picture").get_children():
		if picture.mesh is ArrayMesh:
			top = maxf(top, picture.mesh.get_aabb().end.y)
	assert_almost_eq(top, EiffelTower.HEIGHT, 0.1)


func test_the_bus_passes_under_the_gate() -> void:
	var gate := add_child_autofree(GATE.instantiate()) as Node3D
	var way := AABB(Vector3(-Road.WIDTH / 2.0, 0, -5), Vector3(Road.WIDTH, BUS_HEIGHT, 10))
	for shape: CollisionShape3D in gate.find_children("*", "CollisionShape3D", false, false):
		assert_false(_box(shape).intersects(way))
	for art: BlockArt in gate.find_children("*", "MultiMeshInstance3D", false, false):
		for place in art.places():
			assert_false((place * AABB(-Vector3.ONE / 2.0, Vector3.ONE)).intersects(way))
