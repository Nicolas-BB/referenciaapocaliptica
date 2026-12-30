extends GutTest
## Tests for the yard of the Central de Dados (W118-A): nothing new may be in the way of the bus,
## and there is always a way in and out through the fence.

const CENTER := preload("res://game/world/data_center.tscn")
const NARROWEST := 2.5  # m of the narrowest opening
const PLAYER_TOP := 1.9  # m

var _center: Node3D
var _fence: YardFence


func before_each() -> void:
	_center = add_child_autofree(CENTER.instantiate()) as Node3D
	_fence = _center.get_node("Site/Fence")


## The boxes on the ground of the things in the yard, without the fence.
func _obstacles() -> Array[Rect2]:
	var found: Array[Rect2] = []
	for thing in _center.get_node("Site").get_children():
		if thing == _fence:
			continue
		for shape: CollisionShape3D in thing.find_children("*", "CollisionShape3D", true, false):
			var box: AABB = shape.shape.get_debug_mesh().get_aabb()
			box = _center.global_transform.affine_inverse() * shape.global_transform * box
			found.append(Rect2(box.position.x, box.position.z, box.size.x, box.size.z))
	return found


## The places where the fence is open, as (from, to) along its line, going round.
func _openings() -> Array[Rect2]:
	return [
		Rect2(9.6, -3.5, 0, 7),
		Rect2(21, -19.75, 3, 0),
		Rect2(38, 19.75, 3, 0),
		Rect2(46.5, -6, 0, 3),
	]


func test_the_street_and_the_stop_are_free() -> void:
	var street := Rect2(-7.5, -20, 16.5, 40)
	for box in _obstacles():
		assert_false(box.intersects(street), str(box))
	for point in _fence.runs:
		assert_gt(point.x, street.end.x)


func test_the_openings_are_wide_and_nothing_covers_them() -> void:
	for opening in _openings():
		assert_gte(maxf(opening.size.x, opening.size.y), NARROWEST)
		for index in range(0, _fence.runs.size(), 2):
			var from := _fence.runs[index]
			var to := _fence.runs[index + 1]
			var run := Rect2(from.min(to), (to - from).abs()).grow(0.01)
			assert_false(run.has_point(opening.get_center()), "%s %s" % [opening, run])
		for box in _obstacles():
			assert_false(box.intersects(opening.grow(0.05)), "%s %s" % [opening, box])


func test_the_doors_of_the_building_are_free() -> void:
	for door: Rect2 in [Rect2(20, -1.5, 4, 3), Rect2(41, 8, 2, 3)]:
		for box in _obstacles():
			assert_false(box.intersects(door), "%s %s" % [door, box])


func test_people_walk_under_the_pipes() -> void:
	assert_gt(SiteThings.PIPE_HEIGHT - 0.1, PLAYER_TOP)


func test_the_wire_stops_the_players_and_not_the_shots() -> void:
	var bodies := _fence.find_children("*", "StaticBody3D", true, false)
	assert_eq(bodies.size(), _fence.runs.size() / 2)
	for body: StaticBody3D in bodies:
		assert_eq(body.collision_layer, WireFence.LAYER_BLOCKERS)
		assert_true(body.is_in_group(WalkMap.SOURCE_GROUP))
