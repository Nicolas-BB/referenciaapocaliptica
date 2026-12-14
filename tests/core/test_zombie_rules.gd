extends GutTest
## Tests for the zombie rules in game/core/zombie_rules.gd (Z7-A, Z10-A, N57-B, L21-Ok,
## X59-A).

## The 4 spawn points of the grey map (Z6-A).
var points: Array[Vector3] = [
	Vector3(0, 0, -18),
	Vector3(0, 0, 18),
	Vector3(-18, 0, 8),
	Vector3(18, 0, -8),
]


func test_no_target_without_players() -> void:
	assert_eq(ZombieRules.nearest_target(Vector3.ZERO, []), -1)


func test_picks_the_nearest_player() -> void:
	var players: Array[Vector3] = [Vector3(10, 0, 0), Vector3(0, 0, 3), Vector3(-6, 0, 0)]
	assert_eq(ZombieRules.nearest_target(Vector3.ZERO, players), 1)


func test_counts_the_height_too() -> void:
	var players: Array[Vector3] = [Vector3(0, 5, 0), Vector3(4, 0, 0)]
	assert_eq(ZombieRules.nearest_target(Vector3.ZERO, players), 1)


func test_every_point_is_a_choice_without_players() -> void:
	assert_eq(ZombieRules.spawn_choices(points, []), [0, 1, 2, 3])


func test_avoids_points_near_a_player() -> void:
	var players: Array[Vector3] = [Vector3(0, 0, -15)]  # 3 m from the north point
	assert_eq(ZombieRules.spawn_choices(points, players), [1, 2, 3])


func test_exactly_10_m_is_too_close() -> void:
	var players: Array[Vector3] = [Vector3(0, 0, -8)]  # 10 m from the north point
	assert_does_not_have(ZombieRules.spawn_choices(points, players), 0)


func test_avoids_points_near_any_player() -> void:
	var players: Array[Vector3] = [Vector3(0, 0, -15), Vector3(16, 0, -8)]
	assert_eq(ZombieRules.spawn_choices(points, players), [1, 2])


func test_uses_the_farthest_point_when_all_are_near() -> void:
	var near_points: Array[Vector3] = [Vector3(0, 0, 0), Vector3(6, 0, 0), Vector3(3, 0, 0)]
	var players: Array[Vector3] = [Vector3(-1, 0, 0)]
	assert_eq(ZombieRules.spawn_choices(near_points, players), [1])


func test_no_choice_without_points() -> void:
	var players: Array[Vector3] = [Vector3.ZERO]
	assert_eq(ZombieRules.spawn_choices([], players), [])


func test_walks_when_moving_and_stands_when_not() -> void:
	assert_eq(ZombieRules.clip(false, 0.0, ZombieRules.SPEED), ZombieRules.Clip.WALK)
	assert_eq(ZombieRules.clip(false, 0.0, 0.05), ZombieRules.Clip.IDLE)
	assert_eq(ZombieRules.clip(false, 0.0, ZombieRules.MOVING_SPEED), ZombieRules.Clip.IDLE)


func test_the_attack_plays_to_its_end_even_walking() -> void:
	assert_eq(ZombieRules.clip(false, 0.5, ZombieRules.SPEED), ZombieRules.Clip.ATTACK)
	assert_eq(ZombieRules.clip(false, 0.5, 0.0), ZombieRules.Clip.ATTACK)


func test_death_comes_before_everything() -> void:
	assert_eq(ZombieRules.clip(true, 0.5, ZombieRules.SPEED), ZombieRules.Clip.DEATH)
	assert_eq(ZombieRules.clip(true, 0.0, 0.0), ZombieRules.Clip.DEATH)


func test_the_average_speed_reaches_a_steady_walk() -> void:
	var average := 0.0
	for frame in 60:  # 1 s at 60 frames per second
		average = ZombieRules.average_speed(average, ZombieRules.SPEED, 1.0 / 60.0)
	assert_almost_eq(average, ZombieRules.SPEED, 0.01)


func test_one_small_jump_does_not_start_the_walk() -> void:
	# Standing still, one frame sees a jump of 1.7 cm, as a late update of the position.
	var average := ZombieRules.average_speed(0.0, 1.0, 1.0 / 60.0)
	assert_eq(ZombieRules.clip(false, 0.0, average), ZombieRules.Clip.IDLE)


func test_the_walk_starts_within_the_window() -> void:
	var average := 0.0
	for frame in 12:  # 0.2 s at 60 frames per second
		average = ZombieRules.average_speed(average, ZombieRules.SPEED, 1.0 / 60.0)
	assert_eq(ZombieRules.clip(false, 0.0, average), ZombieRules.Clip.WALK)


func test_no_drift_comes_off_at_the_start_of_the_walk() -> void:
	var drift := ZombieRules.walk_drift(Vector3(0.05, 0.0, 0.19), Vector3.UP, 0.23, 0.23, 1.8)
	assert_almost_eq(drift, Vector3.ZERO, Vector3.ONE * 0.0001)


func test_all_the_drift_comes_off_at_the_end_of_the_walk() -> void:
	var drift := ZombieRules.walk_drift(Vector3(0.05, 0.0, 0.19), Vector3.UP, 1.8, 0.23, 1.8)
	assert_almost_eq(drift, Vector3(0.05, 0.0, 0.19), Vector3.ONE * 0.0001)


func test_half_the_drift_comes_off_halfway() -> void:
	var drift := ZombieRules.walk_drift(Vector3(0.0, 0.0, 0.2), Vector3.UP, 1.0, 0.0, 2.0)
	assert_almost_eq(drift, Vector3(0.0, 0.0, 0.1), Vector3.ONE * 0.0001)


func test_the_walk_keeps_the_up_and_down_of_the_step() -> void:
	var drift := ZombieRules.walk_drift(Vector3(0.0, -0.004, 0.19), Vector3.UP, 1.8, 0.23, 1.8)
	assert_almost_eq(drift, Vector3(0.0, 0.0, 0.19), Vector3.ONE * 0.0001)


func test_up_may_be_any_axis_of_the_skeleton() -> void:
	# A skeleton turned on its side: its up is the Z axis.
	var drift := ZombieRules.walk_drift(Vector3(0.0, 0.19, 0.03), Vector3.BACK, 1.8, 0.23, 1.8)
	assert_almost_eq(drift, Vector3(0.0, 0.19, 0.0), Vector3.ONE * 0.0001)
