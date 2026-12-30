extends GutTest
## Tests for the shelter of the bus stop (W116-A) and for the ground under the open sky (X302-A).

const STOP := preload("res://game/world/bus_stop.tscn")
const GROUND := "res://game/world/ground.gdshader"
const PLAYER := Vector3(0.8, 1.8, 0.8)
const SHOTS := 1 | 4

var _stop: BusStop


func before_each() -> void:
	_stop = add_child_autofree(STOP.instantiate()) as BusStop


func _boxes(body: String) -> Array[AABB]:
	var boxes: Array[AABB] = []
	var node := _stop.get_node("Shelter/" + body) as Node3D
	for shape: CollisionShape3D in node.get_children():
		var size := (shape.shape as BoxShape3D).size
		var box := AABB(-size / 2.0, size)
		boxes.append(_stop.global_transform.affine_inverse() * shape.global_transform * box)
	return boxes


func test_nobody_comes_back_inside_the_shelter() -> void:
	for slot in 4:
		var place := _stop.spawn_point(slot).origin
		var player := AABB(place - Vector3(PLAYER.x, 0, PLAYER.z) / 2.0, PLAYER)
		for box in _boxes("Solid") + _boxes("Panels"):
			assert_false(box.intersects(player), "place %d" % slot)


func test_the_shelter_leaves_the_street_and_the_button_free() -> void:
	for box in _boxes("Solid") + _boxes("Panels"):
		assert_gt(box.position.x, -2.0, "over the sidewalk, away from the bus")
		assert_lt(box.end.x, 0.9, "in front of the wall of the office")
		assert_gt(box.position.z, 1.2, "beside the sign")


func test_the_shots_pass_through_the_glass_only() -> void:
	var solid := _stop.get_node("Shelter/Solid") as StaticBody3D
	var panels := _stop.get_node("Shelter/Panels") as StaticBody3D
	assert_ne(solid.collision_layer & SHOTS, 0)
	assert_eq(panels.collision_layer & SHOTS, 0)
	assert_ne(panels.collision_layer & 8, 0, "stops the players")
	assert_ne(panels.collision_layer & 16, 0, "stops the zombies")


func test_the_shelter_covers_from_the_rain() -> void:
	await wait_physics_frames(2)
	var under := _stop.global_position + Vector3(-0.8, 0, 3.0)
	assert_true(OpenArea.is_covered(_stop.get_world_3d(), under))
	assert_false(OpenArea.is_covered(_stop.get_world_3d(), under + Vector3.LEFT * 2.0))


func test_the_whole_road_has_the_same_ground() -> void:
	for path: String in ["asphalt", "concrete", "sidewalk", "earth", "dirt", "rut", "grass"]:
		var material := load("res://game/world/materials/ground_%s.tres" % path) as ShaderMaterial
		assert_eq(material.shader.resource_path, GROUND, path)
		assert_not_null(material.get_shader_parameter("picture"), path)
