extends GutTest
## Tests for the sound rules in game/core/world_sound_rules.gd (PES-60, rounds 96 and 97).

const BOARD := WorldSoundRules.Board


func test_the_suspense_starts_with_8_s_of_pause_to_go() -> void:
	assert_true(WorldSoundRules.suspense_starts(9, 8))
	assert_false(WorldSoundRules.suspense_starts(10, 9))
	assert_false(WorldSoundRules.suspense_starts(8, 7))
	assert_false(WorldSoundRules.suspense_starts(0, 8), "joining in the middle of the pause")
	assert_lt(float(WorldSoundRules.SUSPENSE_LEAD), WaveRules.PAUSE_TIME)


func test_the_wave_starts_when_the_pause_ends() -> void:
	assert_true(WorldSoundRules.wave_starts(1, 0, 3))
	assert_false(WorldSoundRules.wave_starts(2, 1, 3))
	assert_false(WorldSoundRules.wave_starts(0, 0, 3), "in the middle of the wave")
	assert_false(WorldSoundRules.wave_starts(4, 0, 0), "the match is over")


func test_only_the_next_wave_is_the_end_of_one() -> void:
	assert_true(WorldSoundRules.wave_ended(1, 2))
	assert_true(WorldSoundRules.wave_ended(7, 8))
	assert_false(WorldSoundRules.wave_ended(0, 1), "a new match")
	assert_false(WorldSoundRules.wave_ended(9, 1), "back to wave 1")
	assert_false(WorldSoundRules.wave_ended(0, 4), "joining in wave 4")


func test_the_roulette_slows_down_in_the_last_second() -> void:
	assert_eq(WorldSoundRules.roll_pitch(0.0), 1.0)
	assert_eq(WorldSoundRules.roll_pitch(BoxRules.ROLL_TIME - 1.0), 1.0)
	assert_almost_eq(WorldSoundRules.roll_pitch(BoxRules.ROLL_TIME - 0.5), 0.85, 0.001)
	assert_almost_eq(WorldSoundRules.roll_pitch(BoxRules.ROLL_TIME), 0.7, 0.001)
	assert_almost_eq(WorldSoundRules.roll_pitch(BoxRules.ROLL_TIME + 2.0), 0.7, 0.001)


func test_one_board_less_tears_and_the_last_one_breaks() -> void:
	assert_eq(WorldSoundRules.board_sound(5, 4), BOARD.TEAR)
	assert_eq(WorldSoundRules.board_sound(2, 1), BOARD.TEAR)
	assert_eq(WorldSoundRules.board_sound(1, 0), BOARD.BREAK)


func test_one_board_more_is_nailed() -> void:
	assert_eq(WorldSoundRules.board_sound(0, 1), BOARD.NAIL)
	assert_eq(WorldSoundRules.board_sound(4, 5), BOARD.NAIL)


func test_other_jumps_of_the_boards_are_silent() -> void:
	assert_eq(WorldSoundRules.board_sound(0, 5), BOARD.NONE, "a new match")
	assert_eq(WorldSoundRules.board_sound(5, 2), BOARD.NONE, "joining")
	assert_eq(WorldSoundRules.board_sound(3, 3), BOARD.NONE)
