extends GutTest
## Tests for the fight against Fabiano in a map (RF-35): the shield, the boxes, the phases and what
## the siege does with it.

const FIGHT := preload("res://game/world/boss_fight.tscn")
const SIEGE := preload("res://game/world/siege.tscn")

var _fight: BossFight


func before_each() -> void:
	_fight = add_child_autofree(FIGHT.instantiate()) as BossFight
	watch_signals(_fight)


func _break_boxes() -> void:
	for box: PowerBox in _fight.get_node("Boxes").get_children():
		box.take(FabianoRules.BOX_HEALTH, false)


func test_out_of_the_fight_there_is_nothing_there() -> void:
	await wait_physics_frames(2)
	assert_false(_fight.fabiano.visible)
	assert_eq(ShotTarget.all_open(get_tree()).size(), 0)
	for box: PowerBox in _fight.get_node("Boxes").get_children():
		assert_false(box.visible)
		assert_eq((box.get_node("Body") as CollisionObject3D).collision_layer, 0)


func test_the_shield_holds_until_the_three_boxes_are_broken() -> void:
	_fight.begin(1)
	await wait_physics_frames(2)
	_fight.fabiano.target.take(500, false)
	assert_eq(_fight.health, _fight.full)
	assert_eq(ShotTarget.all_open(get_tree()).size(), FabianoRules.BOXES)
	_break_boxes()
	assert_false(_fight.shielded)
	assert_eq(ShotTarget.all_open(get_tree()), [_fight.fabiano.target] as Array[ShotTarget])
	_fight.fabiano.target.take(500, false)
	assert_eq(_fight.health, _fight.full - 500)


func test_the_shield_comes_back_after_a_while_with_new_boxes() -> void:
	_fight.begin(1)
	_break_boxes()
	_fight.fabiano.target.take(500, false)
	_fight._shield_left = 0.01
	await wait_physics_frames(2)
	assert_true(_fight.shielded)
	assert_eq(_fight.box_health.count(FabianoRules.BOX_HEALTH), FabianoRules.BOXES)
	assert_eq(_fight.health, _fight.full - 500, "what he lost does not come back")


func test_the_one_shot_kills_only_double_the_hit() -> void:
	_fight.begin(1)
	_break_boxes()
	_fight.fabiano.target.take(100, true)
	assert_eq(_fight.health, _fight.full - 200)


func test_he_falls_after_three_phases() -> void:
	_fight.begin(1)
	for phase in FabianoRules.PHASES:
		assert_eq(_fight.phase, phase)
		assert_true(_fight.shielded)
		_break_boxes()
		_fight.fabiano.target.take(99999, false)
	assert_eq(_fight.health, 0)
	assert_signal_emit_count(_fight, "passed", 2)
	assert_signal_emit_count(_fight, "fell", 1)
	assert_eq(_fight.fabiano.state, FabianoRules.State.DEAD)
	_fight._lies = 0.01
	await wait_physics_frames(2)
	assert_eq(_fight.fabiano.state, FabianoRules.State.OFF)


func test_he_does_every_state_with_nobody_there() -> void:
	_fight.begin(1)
	_fight.phase = 2
	for state: int in FabianoRules.State.values():
		_fight.fabiano.state = state as FabianoRules.State
		_fight.fabiano._left = 0.0
		await wait_physics_frames(2)
	assert_eq(_fight.fabiano.state, FabianoRules.State.DEAD)


## Two circles in the same place took twice the health.
func test_the_circles_of_one_shock_hurt_each_player_once() -> void:
	_fight.begin(1)
	_fight.fabiano._light_the_ground()
	var coming := _fight.fabiano._coming
	assert_eq(coming.size(), FabianoRules.SHOCK_MORE)
	for danger in coming:
		assert_true(is_same(danger.hurt, coming[0].hurt))
	_fight.fabiano._light_the_ground()
	assert_false(is_same(coming[0].hurt, coming[-1].hurt), "the next shock hurts again")


func test_the_siege_waits_for_him_to_fall() -> void:
	var siege := SIEGE.instantiate() as Siege
	siege.fight = _fight
	add_child_autofree(siege)
	watch_signals(siege)
	siege.phase = SiegeRules.Phase.ENDING
	siege._ending = SiegeRules.ENDING_TIME
	siege._struck = SiegeRules.STRIKES.size()
	siege._end(0.0)
	assert_eq(siege.phase, SiegeRules.Phase.BOSS)
	assert_true(siege.is_closed())
	assert_true(_fight.fabiano.is_fighting())
	_fight.fell.emit()
	assert_eq(siege.phase, SiegeRules.Phase.DONE)
	assert_signal_emit_count(siege, "won", 1)
	assert_signal_emit_count(siege, "ended", 1)


func test_with_nobody_left_inside_he_goes_away() -> void:
	var siege := SIEGE.instantiate() as Siege
	siege.fight = _fight
	add_child_autofree(siege)
	_fight.begin(1)
	siege.phase = SiegeRules.Phase.BOSS
	await wait_physics_frames(2)
	assert_eq(siege.phase, SiegeRules.Phase.OFF)
	assert_eq(_fight.fabiano.state, FabianoRules.State.OFF)


func test_the_one_of_the_city_is_in_the_siege() -> void:
	var city := (load("res://game/world/city.tscn") as PackedScene).instantiate()
	autofree(city)
	var siege := city.get_node("Siege") as Siege
	assert_eq(siege.fight, city.get_node("BossFight"))
	assert_eq(siege.fight.position, siege.position)
	assert_eq(siege.fight.radius, siege.radius)
