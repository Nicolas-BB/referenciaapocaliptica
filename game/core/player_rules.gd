class_name PlayerRules
extends RefCounted
## Pure rules for the players of a match: names, characters and slots (O1-Ok, O2-Ok, U9-A).
## The server applies them too, because it never trusts what other PCs send.

const MAX_PLAYERS := 4
const MAX_NAME_LENGTH := 16
const DEFAULT_NAME := "Jogador"
## The 4 characters, in the order of the list of the menu (X19-B, X22-A, U9-A). The PCs send
## a character as its index in this list; two players may pick the same one (N60-A).
const CHARACTERS: Array[String] = ["Bia", "Jobis", "João", "Coronel"]
const DEFAULT_CHARACTER := 0  # Bia, for who never picked one (U10-A)
## One color per slot, in slot order: N1 purple, N2 blue, N3 green, N4 yellow. N1 is not red
## (N69-A): the name of a player who is down is red.
const SLOT_COLORS: Array[Color] = [
	Color(0.65, 0.45, 0.95),
	Color(0.2, 0.4, 0.9),
	Color(0.2, 0.7, 0.3),
	Color(0.95, 0.8, 0.2),
]


## The name shown over the head: no invisible characters, no spaces at the ends,
## at most [constant MAX_NAME_LENGTH] characters, and [constant DEFAULT_NAME] when empty.
static func clean_name(raw: String) -> String:
	var visible_only := ""
	for character in raw:
		if character.unicode_at(0) >= 32 and character.unicode_at(0) != 127:
			visible_only += character
	var player_name := visible_only.strip_edges().left(MAX_NAME_LENGTH).strip_edges()
	return DEFAULT_NAME if player_name.is_empty() else player_name


## The character a PC asked for, or [constant DEFAULT_CHARACTER] when [param raw] is not in
## [constant CHARACTERS] (L23-A).
static func clean_character(raw: int) -> int:
	return raw if raw >= 0 and raw < CHARACTERS.size() else DEFAULT_CHARACTER


## The text over the head, like "Nícolas", or "Nícolas (caída)" when down (U11-A, X12-A).
## A character with no 3D body yet ([param has_model] false) shows it too, as in
## "Nícolas · Bia": the capsule does not say who it is (N68-A).
static func name_tag(player_name: String, character: int, down: bool, has_model: bool) -> String:
	var text := player_name
	if not has_model:
		text += " · %s" % CHARACTERS[clean_character(character)]
	return text + (" (caída)" if down else "")


## The lowest slot (0 = N1) not in [param taken], or -1 when the match is full.
static func first_free_slot(taken: Array) -> int:
	for slot in MAX_PLAYERS:
		if not taken.has(slot):
			return slot
	return -1


## One line of the server panel, like "N1 · Nícolas (Bia)" (A1-Ok, U11-A).
static func player_line(slot: int, player_name: String, character: int) -> String:
	return "N%d · %s (%s)" % [slot + 1, player_name, CHARACTERS[clean_character(character)]]


## The title of the player list in the server panel, like "Jogadores (2 de 4)" (A1-Ok).
static func players_title(count: int) -> String:
	return "Jogadores (%d de %d)" % [count, MAX_PLAYERS]
