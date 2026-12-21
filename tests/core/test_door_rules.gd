extends GutTest
## Tests for the door rules in game/core/door_rules.gd (K7-A, X14-B, H15-A).


func test_a_door_opens_from_up_to_2_m_away() -> void:
	var door := Vector3(20.5, 0, -10)
	assert_true(DoorRules.can_open(door, Vector3(19, 0, -10)))  # 1.5 m in front
	assert_true(DoorRules.can_open(door, Vector3(18.5, 0, -10)))  # exactly 2 m
	assert_true(DoorRules.can_open(door, Vector3(19.5, 0, -11.4)))  # by the edge of the door


func test_a_door_does_not_open_from_farther_than_2_m() -> void:
	var door := Vector3(20.5, 0, -10)
	assert_false(DoorRules.can_open(door, Vector3(18.4, 0, -10)))
	assert_false(DoorRules.can_open(door, Vector3(20.5, 0, -7.9)))


func test_the_distance_counts_both_sides_of_the_door() -> void:
	var door := Vector3(29, 0, 0)
	assert_true(DoorRules.can_open(door, Vector3(29, 0, -1.5)))
	assert_true(DoorRules.can_open(door, Vector3(29, 0, 1.5)))


func test_the_height_counts_too() -> void:
	# On top of the 1.5 m box in front of a door, the feet are too high to reach it.
	assert_false(DoorRules.can_open(Vector3.ZERO, Vector3(1.5, 1.5, 0)))


func test_the_slack_of_the_server_widens_the_distance() -> void:
	var door := Vector3(29, 0, 0)
	var player := Vector3(29, 0, 2.4)
	assert_false(DoorRules.can_open(door, player))
	assert_true(DoorRules.can_open(door, player, 0.5))


func test_the_door_goes_up_in_half_a_second() -> void:
	assert_eq(DoorRules.OPEN_TIME, 0.5)


func test_the_text_shows_the_price() -> void:
	assert_eq(DoorRules.prompt("E", 750), PackedStringArray(["E", "Abrir porta · R$ 750"]))
	assert_eq(DoorRules.prompt("G", 1000), PackedStringArray(["G", "Abrir porta · R$ 1.000"]))
