extends GutTest
## Tests for the numbers of the victory screen in game/core/tally.gd (RF-36, E24-A).


func test_a_line_has_one_text_for_each_title() -> void:
	var tally := Tally.new()
	tally.add_kill(true)
	tally.add_kill(false)
	tally.falls = 3
	tally.revives = 4
	tally.earned = 12500
	var line := tally.line("Bia")
	assert_eq(line, PackedStringArray(["Bia", "2", "1", "3", "4", "R$ 12.500"]))
	assert_eq(line.size(), Tally.TITLES.size())


func test_the_ones_with_more_kills_come_first() -> void:
	var tallies: Array[Tally] = [Tally.new(), Tally.new(), Tally.new()]
	tallies[1].kills = 9
	var lines := Tally.table(["A", "B", "C"], tallies)
	assert_eq([lines[0][0], lines[1][0], lines[2][0]], ["B", "A", "C"])


func test_a_new_match_starts_from_zero() -> void:
	var tally := Tally.new()
	tally.add_kill(true)
	tally.earned = 10
	tally.clear()
	assert_eq(tally.line("Bia"), Tally.new().line("Bia"))


func test_the_time_of_the_match() -> void:
	assert_eq(Tally.duration(5.9), "0:05")
	assert_eq(Tally.duration(48 * 60 + 5), "48:05")
	assert_eq(Tally.duration(3600 + 2 * 60 + 9), "1:02:09")
