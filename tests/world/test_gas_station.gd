extends GutTest
## Tests for the surroundings of the gas station (W114-A, W115-A): nothing new may be in the way
## of the bus, of the stop or of what the players look for.

const STATION := preload("res://game/world/gas_station.tscn")
const HILLS := preload("res://game/world/hill_town.tscn")
const CITY := preload("res://game/world/city.tscn")
const NEW_THINGS: Array[String] = ["Totem", "AirPump", "IceMachine", "OilDrums", "WreckedCar"]
const BUS_TOP := 3.5  # m, with the rack on the roof
const FREE := 0.7  # m around whoever stands in a place

var _station: Node3D


func before_each() -> void:
	_station = add_child_autofree(STATION.instantiate()) as Node3D


## The boxes on the ground of what stops the players, in the space of the station.
func _obstacles() -> Array[Rect2]:
	var bodies: Array[Node] = []
	for thing in NEW_THINGS:
		bodies.append(_station.get_node(thing))
	bodies.append_array(_station.get_node("Trees").get_children())
	var found: Array[Rect2] = []
	for body in bodies:
		for shape: CollisionShape3D in body.find_children("*", "CollisionShape3D", true, false):
			var box: AABB = shape.shape.get_debug_mesh().get_aabb()
			box = _station.global_transform.affine_inverse() * shape.global_transform * box
			found.append(Rect2(box.position.x, box.position.z, box.size.x, box.size.z))
	return found


func test_the_street_and_the_sidewalks_are_free() -> void:
	for box in _obstacles():
		assert_false(box.intersects(Rect2(-7.5, -20, 15, 40)), str(box))


func test_nothing_covers_the_places_of_the_fuel() -> void:
	for spot: Marker3D in _station.get_node("FuelSpots").get_children():
		var place := Vector2(spot.position.x, spot.position.z)
		for box in _obstacles():
			assert_false(box.grow(FREE).has_point(place), "%s %s" % [spot.name, box])


func test_the_bus_passes_under_the_trees() -> void:
	for kind in StreetTree.KINDS:
		assert_gt(StreetTree.crown_box(kind).position.y, BUS_TOP)


func test_the_trees_reach_the_middle_of_the_street() -> void:
	for tree: StreetTree in _station.get_node("Trees").get_children():
		if tree.name.begins_with("West"):
			var crown := tree.transform * StreetTree.crown_box(tree.kind)
			assert_gt(crown.end.x, -1.0, tree.name)


func test_the_hills_are_out_of_the_map() -> void:
	var state := CITY.get_state()
	for index in state.get_node_count():
		if state.get_node_name(index) != &"HillsNorth":
			continue
		for property in state.get_node_property_count(index):
			if state.get_node_property_name(index, property) == &"transform":
				var place: Transform3D = state.get_node_property_value(index, property)
				var fence := Field.new()
				var bank: float = FieldEdge.BANK[-1].x
				assert_lte(place.origin.z, fence.bounds.position.y - bank)
				fence.free()


func test_the_hills_go_down_at_their_ends() -> void:
	var hills := add_child_autofree(HILLS.instantiate()) as HillTown
	for side: float in [-1.0, 1.0]:
		assert_lt(hills.height_at(Vector2(side * hills.length / 2.0, -30)), 0.0)
	assert_gt(hills.height_at(Vector2(0, -60)), 10.0)
