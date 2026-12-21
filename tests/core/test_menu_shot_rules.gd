extends GutTest
## Tests for the tour behind the main menu in game/core/menu_shot_rules.gd (X135-A, X137-Ok).


func test_each_shot_lasts_its_seconds_and_the_tour_starts_again() -> void:
	assert_eq(MenuShotRules.shot(0.0, 4), 0)
	assert_eq(MenuShotRules.shot(11.9, 4), 0)
	assert_eq(MenuShotRules.shot(12.0, 4), 1)
	assert_eq(MenuShotRules.shot(47.9, 4), 3)
	assert_eq(MenuShotRules.shot(48.0, 4), 0)


func test_the_camera_moves_slowly_from_the_start_of_each_shot() -> void:
	assert_almost_eq(MenuShotRules.travel(0.0), 0.0, 0.001)
	assert_almost_eq(MenuShotRules.travel(10.0), 3.0, 0.001)
	assert_almost_eq(MenuShotRules.travel(12.0), 0.0, 0.001)
	assert_almost_eq(MenuShotRules.travel(13.0), 0.3, 0.001)


func test_the_screen_is_dark_between_shots_and_clear_in_the_middle() -> void:
	assert_almost_eq(MenuShotRules.darkness(0.0), 1.0, 0.001)
	assert_almost_eq(MenuShotRules.darkness(0.25), 0.5, 0.001)
	assert_almost_eq(MenuShotRules.darkness(0.5), 0.0, 0.001)
	assert_almost_eq(MenuShotRules.darkness(6.0), 0.0, 0.001)
	assert_almost_eq(MenuShotRules.darkness(11.75), 0.5, 0.001)
	assert_almost_eq(MenuShotRules.darkness(12.0), 1.0, 0.001)


func test_odd_input_does_not_break_the_tour() -> void:
	assert_eq(MenuShotRules.shot(-3.0, 4), 0)
	assert_eq(MenuShotRules.shot(5.0, 0), 0)
	assert_almost_eq(MenuShotRules.darkness(-1.0), 1.0, 0.001)
