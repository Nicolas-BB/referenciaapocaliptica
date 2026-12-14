extends GutTest
## Tests for the text over the head, in game/core/player_rules.gd (U11-A, X12-A, N68-A).


func test_name_tag_shows_the_character_of_a_capsule() -> void:
	assert_eq(PlayerRules.name_tag("Nícolas", 1, false, false), "Nícolas · Jobis")


func test_name_tag_of_a_capsule_who_is_down() -> void:
	assert_eq(PlayerRules.name_tag("Nícolas", 2, true, false), "Nícolas · João (caída)")


func test_name_tag_of_a_3d_body_is_only_the_name() -> void:
	assert_eq(PlayerRules.name_tag("Nícolas", 1, false, true), "Nícolas")


func test_name_tag_of_a_3d_body_who_is_down() -> void:
	assert_eq(PlayerRules.name_tag("Nícolas", 1, true, true), "Nícolas (caída)")
