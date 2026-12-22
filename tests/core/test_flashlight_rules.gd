extends GutTest
## Tests for the rules of the flashlight in game/core/flashlight_rules.gd (N93-A, N95-A).

const STANDING := DownRules.State.STANDING
const DOWN := DownRules.State.DOWN
const SPECTATOR := DownRules.State.SPECTATOR


func test_turning_it_on_or_off_clicks() -> void:
	assert_true(FlashlightRules.clicks(true, false, false, 5000))
	assert_true(FlashlightRules.clicks(false, true, false, 5000))
	assert_false(FlashlightRules.clicks(true, true, false, 5000))


func test_the_light_a_colleague_had_when_i_joined_does_not_click() -> void:
	assert_false(FlashlightRules.clicks(true, false, false, 100))
	assert_true(FlashlightRules.clicks(true, false, true, 100), "the own one always clicks")


func test_lights_standing_and_down() -> void:
	assert_true(FlashlightRules.is_lit(true, STANDING))
	assert_true(FlashlightRules.is_lit(true, DOWN))


func test_turned_off_never_lights() -> void:
	for state: int in [STANDING, DOWN, SPECTATOR]:
		assert_false(FlashlightRules.is_lit(false, state))


func test_a_spectator_has_no_flashlight() -> void:
	assert_false(FlashlightRules.is_lit(true, SPECTATOR))


func test_the_own_light_goes_farther() -> void:
	assert_eq(FlashlightRules.light_range(true), 14.0)
	assert_eq(FlashlightRules.light_range(false), 8.0)


func test_the_light_is_at_the_height_of_the_eyes() -> void:
	assert_eq(FlashlightRules.height(false, STANDING), Movement.STAND_CAMERA_HEIGHT)
	assert_eq(FlashlightRules.height(true, STANDING), Movement.CROUCH_CAMERA_HEIGHT)
	assert_eq(FlashlightRules.height(false, DOWN), DownRules.DOWN_CAMERA_HEIGHT)
	assert_eq(FlashlightRules.height(true, DOWN), DownRules.DOWN_CAMERA_HEIGHT)
