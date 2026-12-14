extends GutTest
## Tests for the player rules in game/core/player_rules.gd (O1-Ok, O2-Ok, U9-A, U11-A, L23-A).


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
	assert_eq(PlayerRules.player_line(0, "Nícolas", 0), "N1 · Nícolas (Bia)")
	assert_eq(PlayerRules.player_line(3, "Carlos", 3), "N4 · Carlos (Coronel)")


func test_panel_title_counts_the_players() -> void:
	assert_eq(PlayerRules.players_title(0), "Jogadores (0 de 4)")
	assert_eq(PlayerRules.players_title(2), "Jogadores (2 de 4)")


# The characters (U9-A, U11-A, L23-A)


func test_four_characters_with_bia_first() -> void:
	assert_eq(PlayerRules.CHARACTERS.size(), PlayerRules.MAX_PLAYERS)
	assert_eq(PlayerRules.CHARACTERS[PlayerRules.DEFAULT_CHARACTER], "Bia")


func test_keeps_a_character_of_the_list() -> void:
	assert_eq(PlayerRules.clean_character(0), 0)
	assert_eq(PlayerRules.clean_character(3), 3)


func test_a_character_out_of_the_list_becomes_bia() -> void:
	assert_eq(PlayerRules.clean_character(4), PlayerRules.DEFAULT_CHARACTER)
	assert_eq(PlayerRules.clean_character(99), PlayerRules.DEFAULT_CHARACTER)
	assert_eq(PlayerRules.clean_character(-1), PlayerRules.DEFAULT_CHARACTER)


func test_name_tag_shows_the_character() -> void:
	assert_eq(PlayerRules.name_tag("Nícolas", 1, false), "Nícolas · Jobis")


func test_name_tag_of_a_player_who_is_down() -> void:
	assert_eq(PlayerRules.name_tag("Nícolas", 2, true), "Nícolas · João (caída)")
