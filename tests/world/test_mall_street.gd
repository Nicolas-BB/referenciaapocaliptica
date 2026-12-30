extends GutTest
## Tests for what covers the walls and the pavement of the shopping street (W121-A): it must not be
## in the way of anybody, nor give the players a place where the zombies do not reach.

const MALL := preload("res://game/world/mall.tscn")
const LAYER_BLOCKERS := 8
const MAIN_WALK := Rect2(10, -2.4, 22, 3.4)  # x and z, always free
const HEAD_ROOM := 3.0  # m under the little flags
const DOOR := Rect2(0.35, 0.0, 2.2, 1.4)  # in front of an open shop, in its space

var _mall: Node3D


func before_each() -> void:
	_mall = add_child_autofree(MALL.instantiate()) as Node3D


## Where each thing left on the pavement stands: x and z, in the space of the street.
func _places() -> Dictionary[String, Rect2]:
	var found: Dictionary[String, Rect2] = {}
	for thing in _mall.get_node("Party").get_children():
		for shape: CollisionShape3D in thing.find_children("*", "CollisionShape3D", false, false):
			var place := _mall.global_transform.affine_inverse() * shape.global_transform
			var box := place * shape.shape.get_debug_mesh().get_aabb()
			found[thing.name] = Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
	return found


func test_the_way_from_the_stop_to_the_square_is_free() -> void:
	assert_gt(_places().size(), 3)
	for thing in _places():
		assert_false(_places()[thing].intersects(MAIN_WALK), thing)


func test_nothing_closes_the_door_of_a_shop() -> void:
	for shop: Shop in _mall.get_node("Shops").get_children():
		if not shop.is_open:
			continue
		var from := shop.transform * Vector3(DOOR.position.x, 0, DOOR.position.y)
		var to := shop.transform * Vector3(DOOR.end.x, 0, DOOR.end.y)
		var way := Rect2(from.x, from.z, to.x - from.x, to.z - from.z).abs()
		for thing in _places():
			assert_false(_places()[thing].intersects(way), "%s, %s" % [thing, shop.name])


func test_the_players_do_not_climb_the_tables_nor_the_cart() -> void:
	for path: String in ["Party/Table1", "Party/Table2", "Party/PopcornCart"]:
		var blocker := _mall.get_node(path + "/Blocker") as StaticBody3D
		assert_eq(blocker.collision_layer, LAYER_BLOCKERS)
		var shape := blocker.get_node("Shape") as CollisionShape3D
		var top := shape.position.y + shape.shape.get_debug_mesh().get_aabb().end.y
		assert_gt(top, 5.0, path)


func test_every_poster_has_a_place_on_its_wall() -> void:
	for side: ShopSide in _mall.get_node("Sides").get_children():
		assert_eq(side.posters.size(), side.poster_places.size(), side.name)
		for place in side.poster_places:
			assert_lt(absf(place) + ShopSide.POSTER.x / 2.0, side.length / 2.0 + 0.01, side.name)
			if side.shutter > 0.0:
				var away := absf(place - side.shutter_at) - ShopSide.POSTER.x / 2.0
				assert_gt(away, side.shutter / 2.0, "%s: beside the shutter" % side.name)


func test_the_words_fit_on_the_walls_and_use_letters_that_exist() -> void:
	for side: ShopSide in _mall.get_node("Sides").get_children():
		for letter in side.words.replace(" ", ""):
			assert_true(Spray.LETTERS.has(letter), letter)
		var half := Spray.width(side.words, side.words_height) / 2.0
		assert_lt(absf(side.words_at.x) + half, side.length / 2.0, side.name)


func test_nobody_hits_the_head_on_the_little_flags() -> void:
	var bunting: Bunting = _mall.get_node("Party/Bunting")
	assert_eq(bunting.ends.size() % 2, 0)
	for index in range(0, bunting.ends.size(), 2):
		var lowest := bunting.point(bunting.ends[index], bunting.ends[index + 1], 0.5).y
		assert_gt(lowest - Bunting.FLAG.y, HEAD_ROOM)
