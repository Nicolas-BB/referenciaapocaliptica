extends GutTest
## Tests for how Fabiano looks in the fight (X277-A): the clips follow the times of the rules, the
## shots follow his head, and he gets up whole for another match.

const FIGHT := preload("res://game/world/boss_fight.tscn")

var _fight: BossFight
var _flesh: FabianoFlesh


func before_each() -> void:
	_fight = add_child_autofree(FIGHT.instantiate()) as BossFight
	_flesh = _fight.get_node("Fabiano/Flesh")


func _length(clip: StringName) -> float:
	return FabianoFlesh.CLIPS.get_animation(clip).length


func test_each_clip_lasts_as_long_as_the_rules_say() -> void:
	assert_almost_eq(_length(&"Rise"), FabianoRules.RISE_TIME, 0.001)
	assert_almost_eq(_length(&"Ready"), FabianoRules.READY_TIME, 0.001)
	assert_almost_eq(_length(&"Lift"), FabianoRules.THROW_TIME, 0.001)
	assert_almost_eq(_length(&"Lift_again"), FabianoRules.THROW_GAP, 0.001)
	assert_almost_eq(_length(&"Shock"), FabianoRules.SHOCK_TIME, 0.001)
	assert_lt(_length(&"Slap"), FabianoRules.SLAP_GAP)


func test_every_state_of_the_fight_has_its_clip() -> void:
	for state: int in FabianoRules.State.values():
		if state in [FabianoRules.State.OFF, FabianoRules.State.WALK, FabianoRules.State.DEAD]:
			continue
		assert_true(FabianoFlesh.CLIPS.has_animation(FabianoFlesh.STATE_CLIPS[state]))


func test_the_ball_of_the_head_follows_him_down() -> void:
	_fight.begin(1)
	await wait_seconds(1.8)
	var head := _fight.get_node("Fabiano/Target/Head") as Area3D
	assert_between(head.position.y, 2.0, 2.5)
	_fight.fabiano.state = FabianoRules.State.SHOCK
	await wait_seconds(0.6)
	assert_lt(head.position.y, 1.6)


func test_he_lifts_only_what_he_still_has_to_throw() -> void:
	_flesh.state = FabianoRules.State.THROW
	_flesh.throw_it(2)
	assert_eq(_flesh._clips.current_animation, "Lift_again")
	_flesh.throw_it(2)
	assert_eq(_flesh._clips.current_animation, "Thrown")


func test_he_gets_up_whole_after_a_fall() -> void:
	_fight.begin(1)
	await wait_process_frames(3)
	_fight.fabiano.fall()
	assert_not_null(_flesh._limp)
	await wait_physics_frames(5)
	_fight.stop()
	_fight.begin(1)
	await wait_seconds(1.8)
	assert_null(_flesh._limp)
	assert_between(_flesh.head().y, 2.0, 2.5)
