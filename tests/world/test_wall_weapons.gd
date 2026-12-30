extends GutTest
## Tests for the guns on the walls of each place (G52-Ok): every one shows its gun, has a price and
## has no other thing of the E key in its spot.

const PLACES: Array[String] = ["reception", "gas_station", "data_center", "mall"]
const OTHERS: Array[StringName] = [&"coffee_machines", &"medkit_cabinets", &"upgrade_machines"]
const APART := 1.3  # m between two of them: the board is 1.2 m wide


func _place(place: String) -> Node3D:
	var scene := load("res://game/world/%s.tscn" % place) as PackedScene
	return add_child_autofree(scene.instantiate()) as Node3D


func _walls(place: Node3D) -> Array[Node]:
	return place.find_children("*", "WallWeapon", true, false)


func test_every_wall_shows_the_gun_it_sells() -> void:
	for place in PLACES:
		for wall: WallWeapon in _walls(_place(place)):
			var shown := wall.get_children().filter(
				func(part: Node3D) -> bool: return part.visible and part.name != "Board"
			)
			assert_eq(shown.size(), 1, "%s: %s" % [place, wall.name])
			assert_gt(WeaponRules.price(wall.weapon, []), 0, "%s: %s" % [place, wall.name])


func test_every_place_has_more_than_one_gun_and_none_twice() -> void:
	for place in PLACES:
		var guns := _walls(_place(place)).map(func(wall: WallWeapon) -> int: return wall.weapon)
		assert_gt(guns.size(), 1, place)
		for gun: int in guns:
			assert_eq(guns.count(gun), 1, place)


func test_nothing_else_is_in_the_spot_of_a_wall() -> void:
	for place in PLACES:
		var root := _place(place)
		var walls := _walls(root)
		var things := walls.duplicate()
		for group in OTHERS + ([MysteryBox.SPOTS] as Array[StringName]):
			for thing in get_tree().get_nodes_in_group(group):
				if root.is_ancestor_of(thing):
					things.append(thing)
		for wall: WallWeapon in walls:
			for thing: Node3D in things:
				if thing != wall:
					var distance := thing.global_position.distance_to(wall.global_position)
					assert_gt(distance, APART, "%s: %s, %s" % [place, wall.name, thing.name])


func test_the_five_guns_of_the_walls_are_on_the_map() -> void:
	var sold: Array[int] = []
	for place in PLACES:
		for wall: WallWeapon in _walls(_place(place)):
			sold.append(wall.weapon)
	for weapon: int in WeaponRules.STATS:
		if WeaponRules.price(weapon, []) > 0:
			assert_has(sold, weapon, WeaponRules.weapon_name(weapon))
