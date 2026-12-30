extends GutTest
## Tests for the siege in a map (RF-34, N298-A): the wall, the end with nobody inside and the ghost
## it calls.

const SIEGE := preload("res://game/world/siege.tscn")
const GHOST := preload("res://game/world/fabiano_ghost.tscn")


func test_the_wall_is_only_there_while_it_is_closed() -> void:
	var siege := add_child_autofree(SIEGE.instantiate()) as Siege
	var wall := siege.get_node("Wall") as StaticBody3D
	await wait_physics_frames(2)
	assert_eq(wall.collision_layer, 0)
	assert_eq(wall.get_child_count(), ElectricRing.SIDES)
	assert_null(Siege.running(get_tree()))
	siege.phase = SiegeRules.Phase.ENDING
	await wait_physics_frames(1)
	assert_eq(wall.collision_layer, Siege.WALL_LAYERS)
	assert_eq(Siege.running(get_tree()), siege)
	siege.clear()
	await wait_physics_frames(1)
	assert_eq(wall.collision_layer, 0)


func test_with_nobody_inside_the_fence_opens_and_it_may_be_done_again() -> void:
	var siege := add_child_autofree(SIEGE.instantiate()) as Siege
	watch_signals(siege)
	siege.phase = SiegeRules.Phase.FIGHT
	await wait_physics_frames(3)
	assert_eq(siege.phase, SiegeRules.Phase.OFF)
	assert_signal_emit_count(siege, "ended", 1)
	assert_signal_not_emitted(siege, "won")


func test_the_ending_calls_the_ghost_to_the_middle_and_opens() -> void:
	var siege := add_child_autofree(SIEGE.instantiate()) as Siege
	siege.position = Vector3(4, 0, 2)
	var ghost := add_child_autofree(GHOST.instantiate()) as FabianoGhost
	watch_signals(siege)
	siege.phase = SiegeRules.Phase.ENDING
	siege._ending = SiegeRules.GHOST_AT
	await wait_physics_frames(5)
	assert_true(ghost.here)
	assert_eq(ghost.place, siege.position)
	siege._ending = SiegeRules.ENDING_TIME
	ghost._staged = 0.01
	await wait_physics_frames(3)
	assert_eq(siege.phase, SiegeRules.Phase.DONE)
	assert_signal_emit_count(siege, "ended", 1)
	assert_false(ghost.here)


func test_the_ghost_stays_away_during_the_fight() -> void:
	var siege := add_child_autofree(SIEGE.instantiate()) as Siege
	siege.set_physics_process(false)
	var ghost := add_child_autofree(GHOST.instantiate()) as FabianoGhost
	siege.phase = SiegeRules.Phase.FIGHT
	ghost.here = true
	await wait_physics_frames(2)
	assert_false(ghost.here)


func test_the_one_of_the_city_is_around_the_tower() -> void:
	var city := (load("res://game/world/city.tscn") as PackedScene).instantiate()
	autofree(city)
	var siege := city.get_node("Siege") as Siege
	assert_eq(siege.box, city.get_node("KeepsakeBox"))
	assert_eq(Vector2(siege.position.x, siege.position.z), TowerRules.PLACE)
	assert_eq(siege.radius, TowerRules.FENCE)
	assert_true(SiegeRules.is_inside(siege.box.position - siege.position, siege.radius))
