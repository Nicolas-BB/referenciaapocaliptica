extends GutTest
## Tests for the sound rules in game/core/sound_rules.gd (PES-60, rounds 91 and 92).

const STANDING := DownRules.State.STANDING
const DOWN := DownRules.State.DOWN
const SPECTATOR := DownRules.State.SPECTATOR


func test_a_zombie_moans_every_4_to_10_s() -> void:
	assert_eq(SoundRules.moan_wait(0.0), 4.0)
	assert_eq(SoundRules.moan_wait(1.0), 10.0)
	assert_eq(SoundRules.moan_wait(0.5), 7.0)


func test_at_most_6_zombies_moan_at_once() -> void:
	assert_true(SoundRules.can_moan(0))
	assert_true(SoundRules.can_moan(5))
	assert_false(SoundRules.can_moan(6))


func test_only_less_health_is_a_hit() -> void:
	assert_true(SoundRules.is_hit(100, 75))
	assert_false(SoundRules.is_hit(50, 51), "the regen")
	assert_false(SoundRules.is_hit(0, 100), "a new match")


func test_standing_to_down_is_a_fall() -> void:
	assert_true(SoundRules.fell(STANDING, DOWN))
	assert_false(SoundRules.fell(DOWN, SPECTATOR))
	assert_false(SoundRules.fell(DOWN, STANDING))


func test_down_to_standing_is_a_revive() -> void:
	assert_true(SoundRules.revived(DOWN, STANDING))
	assert_false(SoundRules.revived(SPECTATOR, STANDING), "back from spectator")
	assert_false(SoundRules.revived(STANDING, DOWN))


func test_the_heart_beats_below_30_standing_or_down() -> void:
	assert_true(SoundRules.heart_beats(29, STANDING))
	assert_false(SoundRules.heart_beats(30, STANDING))
	assert_true(SoundRules.heart_beats(0, DOWN))
	assert_false(SoundRules.heart_beats(0, SPECTATOR))


func test_no_steps_in_the_air_or_sliding() -> void:
	assert_true(SoundRules.takes_steps(false, false, Movement.RUN_SPEED))
	assert_true(SoundRules.takes_steps(false, true, Movement.CROUCH_SPEED), "crouched walk")
	assert_false(SoundRules.takes_steps(true, false, Movement.WALK_SPEED), "in the air")
	assert_false(SoundRules.takes_steps(false, true, Movement.SLIDE_END_SPEED + 1.0), "slide")


func test_a_jump_of_place_is_not_walked() -> void:
	assert_almost_eq(SoundRules.walked(0.5, 0.1), 0.6, 0.001)
	assert_eq(SoundRules.walked(0.5, 5.0), 0.5)


func test_a_crouched_step_is_8_db_softer() -> void:
	assert_eq(SoundRules.step_db(false), 0.0)
	assert_eq(SoundRules.step_db(true), -8.0)
