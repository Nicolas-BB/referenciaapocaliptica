extends GutTest
## Tests for the shops of the shopping street, in game/world/shop.gd (W98-A, N287-A, N289-A).

const SHOP := preload("res://game/world/shop.tscn")
const MALL := preload("res://game/world/mall.tscn")


func _shop(open: bool, number := 1) -> Shop:
	var shop := SHOP.instantiate() as Shop
	shop.is_open = open
	shop.number = number
	return add_child_autofree(shop)


func _is_solid(shop: Shop, point: Vector3) -> bool:
	for shape: CollisionShape3D in shop.find_children("*", "CollisionShape3D", false, false):
		var half := (shape.shape as BoxShape3D).size / 2.0
		if AABB(shape.position - half, half * 2.0).has_point(point):
			return true
	return false


func test_only_an_open_shop_has_a_way_in() -> void:
	var door := Vector3(1.4, 1.0, -0.1)
	assert_false(_is_solid(_shop(true), door))
	assert_true(_is_solid(_shop(false), door))
	assert_true(_is_solid(_shop(true), Vector3(-1.0, 1.0, -0.1)), "the window is closed")


func test_every_tag_place_is_in_sight() -> void:
	var open := _shop(true)
	var closed := _shop(false)
	for index in Shop.TAG_PLACES:
		for shop: Shop in [open, closed]:
			var place := shop.tag_place(index).origin
			assert_between(place.x, -Shop.WIDTH / 2.0, Shop.WIDTH / 2.0)
			assert_between(place.y, 0.4, 2.6)
			assert_between(place.z, -Shop.DEPTH + Shop.WALL, 0.0)
		assert_gt(closed.tag_place(index).origin.z, -Shop.RECESS, "in the window")


func test_the_same_number_always_makes_the_same_shop() -> void:
	var prices := func(shop: Shop) -> Array:
		return shop.find_children("*", "CodeTag", false, false).map(
			func(tag: CodeTag) -> Array:
				return [tag.position, (tag.get_node("Number") as Label3D).text]
		)
	assert_eq(prices.call(_shop(false, 7)), prices.call(_shop(false, 7)))


func test_a_tag_of_the_code_takes_the_place_of_a_price() -> void:
	var shop := _shop(false, 7)
	var all := PackedInt32Array(range(Shop.TAG_PLACES))
	shop.leave_free(all)
	for tag: CodeTag in shop.find_children("*", "CodeTag", false, false):
		assert_false(tag.visible)
	shop.leave_free(PackedInt32Array())
	for tag: CodeTag in shop.find_children("*", "CodeTag", false, false):
		assert_true(tag.visible)


func test_no_zombie_comes_out_inside_a_shop() -> void:
	for floors: int in [1, 2]:
		for open: bool in [true, false]:
			var shop := SHOP.instantiate() as Shop
			shop.is_open = open
			shop.floors = floors
			shop.position = Vector3(300.0 + 20.0 * floors, 0, 40.0 if open else 0.0)
			add_child_autofree(shop)
			await wait_physics_frames(2)
			var inside := shop.global_position + Vector3(0.5, 0, -3.0)
			assert_true(OpenArea.is_covered(shop.get_world_3d(), inside), "%d floors" % floors)


func test_the_street_has_about_20_shops_and_6_are_open() -> void:
	var mall := autofree(MALL.instantiate()) as Node3D
	var shops := mall.get_node("Shops").get_children()
	assert_between(shops.size(), 18, 24)
	assert_eq(shops.filter(func(shop: Shop) -> bool: return shop.is_open).size(), 6)
	var numbers := {}
	var kinds := {}
	for shop: Shop in shops:
		numbers[shop.number] = true
		kinds[shop.kind] = true
	assert_eq(numbers.size(), shops.size(), "no two shops alike")
	assert_eq(kinds.size(), shops.size(), "each one sells something else")


func test_every_sign_has_the_kind_and_a_name_and_fits() -> void:
	var mall := autofree(MALL.instantiate()) as Node3D
	for shop: Shop in mall.get_node("Shops").get_children():
		assert_eq(shop.title.split("\n").size(), 2, shop.title)
		var label := shop.get_node("Name") as Label3D
		var size := ThemeDB.fallback_font.get_multiline_string_size(
			shop.title, HORIZONTAL_ALIGNMENT_CENTER, -1, label.font_size
		)
		assert_lt(size.x * label.pixel_size, Shop.WIDTH - 0.4, shop.title)


func test_no_goods_hide_a_tag() -> void:
	for kind: ShopGoods.Kind in ShopGoods.Kind.values():
		for open: bool in [true, false]:
			var shop := SHOP.instantiate() as Shop
			shop.kind = kind
			shop.is_open = open
			add_child_autofree(shop)
			for index in Shop.TAG_PLACES:
				var tag := shop.tag_place(index)
				for side: float in [-0.08, 0.0, 0.08]:
					for away: float in [0.02, 0.1, 0.2, 0.35]:
						var point := tag * Vector3(side, 0.0, away)
						var name_of: String = ShopGoods.Kind.keys()[kind]
						assert_false(
							_has_goods_at(shop, point), "%s, open %s, %d" % [name_of, open, index]
						)


func _has_goods_at(shop: Shop, point: Vector3) -> bool:
	for art: BlockArt in shop.get_node(^"Goods").get_children():
		for place in art.places():
			var local := (place.affine_inverse() * point).abs()
			if maxf(local.x, maxf(local.y, local.z)) <= 0.5:
				return true
	return false
