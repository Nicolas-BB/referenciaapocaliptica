class_name Tally
extends RefCounted
## What one player did in the match, for the victory screen (RF-36, E24-A). Only the server counts,
## and sends it all at the end.

const TITLES: Array[String] = [
	"Jogador", "Abates", "Na cabeça", "Quedas", "Reanimações", "Dinheiro ganho"
]

var kills := 0
var headshots := 0  # kills with a shot on the head
var falls := 0
var revives := 0
var earned := 0  # R$, the one of the start not included


func clear() -> void:
	kills = 0
	headshots = 0
	falls = 0
	revives = 0
	earned = 0


func add_kill(on_the_head: bool) -> void:
	kills += 1
	if on_the_head:
		headshots += 1


## The line of [param player_name], in the order of [constant TITLES].
func line(player_name: String) -> PackedStringArray:
	return [
		player_name,
		str(kills),
		str(headshots),
		str(falls),
		str(revives),
		MoneyRules.format(earned),
	]


## The lines of the match, the ones with more kills first: [param tallies] has one for each of
## [param names].
static func table(names: PackedStringArray, tallies: Array[Tally]) -> Array[PackedStringArray]:
	var order := range(names.size())
	order.sort_custom(
		func(a: int, b: int) -> bool:
			if tallies[a].kills != tallies[b].kills:
				return tallies[a].kills > tallies[b].kills
			return a < b
	)
	var lines: Array[PackedStringArray] = []
	for index: int in order:
		lines.append(tallies[index].line(names[index]))
	return lines


## [param seconds] of match, as "48:05" or "1:02:09".
static func duration(seconds: float) -> String:
	var whole := int(seconds)
	var minutes := floori(whole / 60.0)
	var hours := floori(minutes / 60.0)
	if hours > 0:
		return "%d:%02d:%02d" % [hours, minutes % 60, whole % 60]
	return "%d:%02d" % [minutes, whole % 60]
