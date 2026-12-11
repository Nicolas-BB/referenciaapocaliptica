extends GutTest
## Tests for the version rules in game/core/version_rules.gd (L4-Ok, L7-Ok).


func test_same_version_plays_together() -> void:
	assert_true(VersionRules.versions_match("0.1.0", "0.1.0"))


func test_different_versions_do_not_play_together() -> void:
	assert_false(VersionRules.versions_match("0.1.0", "0.2.0"))
	assert_false(VersionRules.versions_match("0.1.0", ""), "a release and a development game")


func test_two_development_games_play_together() -> void:
	assert_true(VersionRules.versions_match("", ""))


func test_game_without_version_is_the_development_version() -> void:
	assert_eq(VersionRules.version_name(""), "versão de desenvolvimento")
	assert_eq(VersionRules.version_name("0.1.0"), "0.1.0")


func test_label_for_the_panel_and_the_terminal() -> void:
	assert_eq(VersionRules.version_label("0.1.0"), "versão 0.1.0")
	assert_eq(VersionRules.version_label(""), "versão de desenvolvimento")


func test_mismatch_message_names_both_versions() -> void:
	assert_eq(
		VersionRules.mismatch_message("0.1.0", "0.2.0"),
		"Versão diferente: o servidor está na 0.1.0 e você na 0.2.0."
	)


func test_mismatch_message_with_a_development_game() -> void:
	assert_eq(
		VersionRules.mismatch_message("0.1.0", ""),
		"Versão diferente: o servidor está na 0.1.0 e você na versão de desenvolvimento."
	)
