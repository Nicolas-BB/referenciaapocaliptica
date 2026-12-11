class_name PlayerRules
extends RefCounted
## Pure rules for the players of a match: names and slots (O1-Ok, O2-Ok).
## The server applies them too, because it never trusts what other PCs send.

const MAX_PLAYERS := 4
const MAX_NAME_LENGTH := 16
const DEFAULT_NAME := "Jogador"
## One color per slot, in slot order: N1 red, N2 blue, N3 green, N4 yellow.
const SLOT_COLORS: Array[Color] = [
	Color(0.85, 0.2, 0.2),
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


## The lowest slot (0 = N1) not in [param taken], or -1 when the match is full.
static func first_free_slot(taken: Array) -> int:
	for slot in MAX_PLAYERS:
		if not taken.has(slot):
			return slot
	return -1


## One line of the server panel, like "N1 · Bia" (A1-Ok).
static func player_line(slot: int, player_name: String) -> String:
	return "N%d · %s" % [slot + 1, player_name]


## The title of the player list in the server panel, like "Jogadores (2 de 4)" (A1-Ok).
static func players_title(count: int) -> String:
	return "Jogadores (%d de %d)" % [count, MAX_PLAYERS]
