extends GutTest
## Tests for the zombies in a map with more than one floor, and more than one region, in
## game/core/zombie_rules.gd (PES-47, N204-A).


func test_prefers_a_player_on_the_same_floor() -> void:
	# One right under it, on the floor below, and one far away, on its own floor.
	var players: Array[Vector3] = [Vector3(0, -4, 0), Vector3(20, 0, 0)]
	assert_eq(ZombieRules.nearest_target(Vector3.ZERO, players), 1)


func test_goes_to_another_floor_when_nobody_is_on_its_own() -> void:
	var players: Array[Vector3] = [Vector3(0, -4, 0)]
	assert_eq(ZombieRules.nearest_target(Vector3.ZERO, players), 0)


func test_the_entries_of_another_floor_do_not_count() -> void:
	var entries: Array[Vector3] = [Vector3(5, 0, 0), Vector3(5, -4, 0), Vector3(-9, -4, 0)]
	assert_eq(ZombieRules.near_entries(entries, Vector3(0, -4, 0)), [1, 2])
	assert_eq(ZombieRules.near_entries(entries, Vector3.ZERO), [0])


func test_halfway_down_the_stairs_both_floors_count() -> void:
	var entries: Array[Vector3] = [Vector3(5, 0, 0), Vector3(5, -4, 0)]
	assert_eq(ZombieRules.near_entries(entries, Vector3(0, -2, 0)), [0, 1])


func test_the_entries_of_another_region_do_not_count() -> void:
	var entries: Array[Vector3] = [Vector3(200, 0, 0), Vector3(12, 0, 0)]
	assert_eq(ZombieRules.near_entries(entries, Vector3.ZERO), [1])


func test_every_entry_counts_when_none_is_near() -> void:
	var entries: Array[Vector3] = [Vector3(200, 0, 0), Vector3(300, 0, 0)]
	assert_eq(ZombieRules.near_entries(entries, Vector3.ZERO), [0, 1])
