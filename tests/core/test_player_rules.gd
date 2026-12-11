extends GutTest
## Tests for the player rules in game/core/player_rules.gd (O1-Ok, O2-Ok).


func test_keeps_a_normal_name() -> void:
	assert_eq(PlayerRules.clean_name("Bia"), "Bia")


func test_removes_spaces_at_the_ends() -> void:
	assert_eq(PlayerRules.clean_name("  Bia Souza  "), "Bia Souza")


func test_cuts_names_longer_than_16_characters() -> void:
	assert_eq(PlayerRules.clean_name("Abcdefghijklmnopqrstu"), "Abcdefghijklmnop")


func test_does_not_end_with_a_space_after_cutting() -> void:
	assert_eq(PlayerRules.clean_name("Abcdefghijklmno pq"), "Abcdefghijklmno")


func test_empty_name_becomes_jogador() -> void:
	assert_eq(PlayerRules.clean_name(""), "Jogador")
	assert_eq(PlayerRules.clean_name("    "), "Jogador")


func test_removes_invisible_characters() -> void:
	assert_eq(PlayerRules.clean_name("Bi\na\t"), "Bia")


func test_keeps_accents() -> void:
	assert_eq(PlayerRules.clean_name("Nícolas"), "Nícolas")


func test_first_player_gets_slot_n1() -> void:
	assert_eq(PlayerRules.first_free_slot([]), 0)


func test_next_player_gets_the_next_slot() -> void:
	assert_eq(PlayerRules.first_free_slot([0, 1]), 2)


func test_reuses_the_slot_of_who_left() -> void:
	assert_eq(PlayerRules.first_free_slot([0, 2, 3]), 1)


func test_full_match_has_no_slot() -> void:
	assert_eq(PlayerRules.first_free_slot([0, 1, 2, 3]), -1)


func test_one_color_per_slot() -> void:
	assert_eq(PlayerRules.SLOT_COLORS.size(), PlayerRules.MAX_PLAYERS)


# The server panel (A1-Ok)


func test_panel_line_shows_the_slot_from_n1() -> void:
	assert_eq(PlayerRules.player_line(0, "Bia"), "N1 · Bia")
	assert_eq(PlayerRules.player_line(3, "Carlos"), "N4 · Carlos")


func test_panel_title_counts_the_players() -> void:
	assert_eq(PlayerRules.players_title(0), "Jogadores (0 de 4)")
	assert_eq(PlayerRules.players_title(2), "Jogadores (2 de 4)")
