extends GutTest
## Tests for the rules of going down and the end of the match in game/core/down_rules.gd
## (N13-B, N14-A, N15-A, N6-A, H6-A).

const STANDING := DownRules.State.STANDING
const DOWN := DownRules.State.DOWN
const SPECTATOR := DownRules.State.SPECTATOR


func test_revives_within_2_m() -> void:
	assert_true(DownRules.can_revive(Vector3.ZERO, Vector3(1.5, 0, 0)))
	assert_true(DownRules.can_revive(Vector3.ZERO, Vector3(1.2, 0, 1.6)))  # 2 m


func test_does_not_revive_farther_than_2_m() -> void:
	assert_false(DownRules.can_revive(Vector3.ZERO, Vector3(2.1, 0, 0)))


func test_the_time_on_the_floor_runs_out() -> void:
	assert_almost_eq(DownRules.bleed_left(30.0, false, 0.5), 29.5, 0.001)
	assert_eq(DownRules.bleed_left(0.2, false, 0.5), 0.0)


func test_the_time_on_the_floor_stops_while_reviving() -> void:
	assert_eq(DownRules.bleed_left(1.0, true, 0.5), 1.0)


func test_the_revive_takes_3_s() -> void:
	var progress := 0.0
	for i in 29:
		progress = DownRules.revive_progress(progress, true, 0.1)
	assert_lt(progress, DownRules.REVIVE_TIME)
	progress = DownRules.revive_progress(progress, true, 0.1)
	assert_almost_eq(progress, DownRules.REVIVE_TIME, 0.001)


func test_the_revive_never_passes_3_s() -> void:
	assert_eq(DownRules.revive_progress(2.9, true, 0.5), DownRules.REVIVE_TIME)


func test_letting_go_of_e_resets_the_revive() -> void:
	assert_eq(DownRules.revive_progress(2.5, false, 0.1), 0.0)


func test_no_game_over_while_someone_stands() -> void:
	var states: Array[int] = [DOWN, STANDING, SPECTATOR]
	assert_false(DownRules.is_game_over(states))


func test_game_over_when_nobody_stands() -> void:
	var states: Array[int] = [DOWN, SPECTATOR]
	assert_true(DownRules.is_game_over(states))


func test_alone_going_down_is_game_over() -> void:
	var states: Array[int] = [DOWN]
	assert_true(DownRules.is_game_over(states))


func test_no_game_over_without_players() -> void:
	var states: Array[int] = []
	assert_false(DownRules.is_game_over(states))


func test_the_spectator_follows_the_next_colleague() -> void:
	var standing: Array[int] = [500, 1, 300]
	assert_eq(DownRules.next_followed(1, standing), 300)
	assert_eq(DownRules.next_followed(300, standing), 500)


func test_the_spectator_goes_back_to_the_first_after_the_last() -> void:
	var standing: Array[int] = [500, 1, 300]
	assert_eq(DownRules.next_followed(500, standing), 1)
	assert_eq(DownRules.next_followed(-1, standing), 1)


func test_the_spectator_follows_nobody_with_nobody_standing() -> void:
	var standing: Array[int] = []
	assert_eq(DownRules.next_followed(1, standing), -1)


func test_the_spectator_stays_behind_the_colleague_with_no_wall() -> void:
	assert_eq(DownRules.spectator_back(INF), DownRules.SPECTATOR_BACK)
	assert_eq(DownRules.spectator_back(10.0), DownRules.SPECTATOR_BACK)


func test_the_spectator_stays_before_a_wall_behind_the_colleague() -> void:
	assert_almost_eq(DownRules.spectator_back(1.5), 1.3, 0.001)
	assert_eq(DownRules.spectator_back(0.1), 0.0)


func test_the_clock_shows_minutes_and_seconds() -> void:
	assert_eq(DownRules.clock(30.0), "0:30")
	assert_eq(DownRules.clock(29.2), "0:30")
	assert_eq(DownRules.clock(5.0), "0:05")
	assert_eq(DownRules.clock(0.0), "0:00")
	assert_eq(DownRules.clock(75.0), "1:15")
