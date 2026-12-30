extends GutTest
## Tests for the limits of the options in game/core/options_rules.gd (RF-44, K20-A).


func test_the_defaults_are_within_the_limits() -> void:
	var sensitivity := OptionsRules.DEFAULT_SENSITIVITY
	assert_eq(OptionsRules.clean_sensitivity(sensitivity), sensitivity)
	assert_eq(OptionsRules.clean_fov(OptionsRules.DEFAULT_FOV), OptionsRules.DEFAULT_FOV)


func test_a_value_out_of_the_limits_goes_to_the_nearest_one() -> void:
	assert_eq(OptionsRules.clean_sensitivity(0.0), OptionsRules.MIN_SENSITIVITY)
	assert_eq(OptionsRules.clean_sensitivity(50.0), OptionsRules.MAX_SENSITIVITY)
	assert_eq(OptionsRules.clean_fov(10), OptionsRules.MIN_FOV)
	assert_eq(OptionsRules.clean_fov(170), OptionsRules.MAX_FOV)


func test_a_broken_value_goes_back_to_the_default() -> void:
	assert_eq(OptionsRules.clean_sensitivity("fast"), OptionsRules.DEFAULT_SENSITIVITY)
	assert_eq(OptionsRules.clean_sensitivity(NAN), OptionsRules.DEFAULT_SENSITIVITY)
	assert_eq(OptionsRules.clean_fov(null), OptionsRules.DEFAULT_FOV)
	assert_true(OptionsRules.clean_switch("no", true))
	assert_false(OptionsRules.clean_switch(false, true))


func test_the_texts_of_the_screen() -> void:
	assert_eq(OptionsRules.sensitivity_text(1.0), "1,0×")
	assert_eq(OptionsRules.sensitivity_text(2.5), "2,5×")
	assert_eq(OptionsRules.fov_text(75.0), "75°")


func test_the_volumes_go_from_0_to_100_in_steps_of_5() -> void:
	var effects := OptionsRules.DEFAULT_EFFECTS
	assert_eq(OptionsRules.clean_volume(effects, effects), 100)  # F30-A
	assert_eq(OptionsRules.clean_volume(OptionsRules.DEFAULT_MUSIC, effects), 50)
	assert_eq(OptionsRules.clean_volume(42, effects), 40)
	assert_eq(OptionsRules.clean_volume(43.0, effects), 45)
	assert_eq(OptionsRules.clean_volume(-10, effects), 0)
	assert_eq(OptionsRules.clean_volume(250, effects), 100)
	assert_eq(OptionsRules.clean_volume("loud", 50), 50)
	assert_eq(OptionsRules.volume_text(75), "75%")


func test_the_volume_turns_into_decibels() -> void:
	assert_almost_eq(OptionsRules.volume_db(100), 0.0, 0.001)
	assert_almost_eq(OptionsRules.volume_db(50), -6.02, 0.01)
	assert_eq(OptionsRules.volume_db(0), OptionsRules.SILENT_DB)


func test_the_resolution_of_the_3d_goes_from_50_to_100_in_steps_of_10() -> void:
	assert_eq(OptionsRules.clean_render_scale(70), 70)
	assert_eq(OptionsRules.clean_render_scale(74.0), 70)
	assert_eq(OptionsRules.clean_render_scale(1), 50)
	assert_eq(OptionsRules.clean_render_scale(400), 100)
	assert_eq(OptionsRules.clean_render_scale("half"), 100)


func test_the_fps_limit_is_one_of_the_list() -> void:
	for limit in OptionsRules.FPS_LIMITS:
		assert_eq(OptionsRules.clean_fps_limit(limit), limit)
	assert_eq(OptionsRules.clean_fps_limit(1), OptionsRules.NO_FPS_LIMIT)
	assert_eq(OptionsRules.clean_fps_limit(null), OptionsRules.NO_FPS_LIMIT)
	assert_eq(OptionsRules.fps_limit_text(60), "60 FPS")
	assert_eq(OptionsRules.fps_limit_text(OptionsRules.NO_FPS_LIMIT), "Sem limite")


func test_aiming_zooms_in_with_any_field_of_view() -> void:
	for fov: float in [OptionsRules.MIN_FOV, OptionsRules.DEFAULT_FOV, OptionsRules.MAX_FOV]:
		assert_lt(WeaponRules.aim_fov(fov), fov)
	assert_almost_eq(WeaponRules.aim_fov(OptionsRules.DEFAULT_FOV), 60.0, 0.001)  # G8-A
