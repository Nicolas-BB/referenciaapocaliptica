extends GutTest
## Tests for the rules of the ping mode in game/dev/ping_rules.gd (PES-45, W38-A).

const PingRules := preload("res://game/dev/ping_rules.gd")


func _ping(id: int, text := "Subir o quadro") -> Dictionary:
	return {
		"id": id,
		"text": text,
		"piece": "Geometry/WallOffices",
		"position": Vector3(1.234, -0.5, -3.0),
		"camera": Vector3(4.0, 1.0, -2.0),
		"photo": "ping_%03d.png" % id,
	}


func test_the_first_ping_is_number_1() -> void:
	assert_eq(PingRules.next_id([]), 1)


func test_a_new_ping_never_takes_the_number_of_another_one() -> void:
	var pings: Array[Dictionary] = [_ping(5), _ping(2)]
	assert_eq(PingRules.next_id(pings), 6)


func test_the_crosshair_finds_the_nearest_ping_ahead() -> void:
	var spots := PackedVector3Array([Vector3(0, 0, -8), Vector3(0.05, 0, -3), Vector3(0, 0, 2)])
	assert_eq(PingRules.aimed(Vector3.ZERO, Vector3.FORWARD, spots, 60.0), 1)


func test_the_crosshair_misses_a_ping_to_the_side_or_behind_a_wall() -> void:
	var spots := PackedVector3Array([Vector3(0.3, 0, -3), Vector3(0, 0, -8)])
	assert_eq(PingRules.aimed(Vector3.ZERO, Vector3.FORWARD, spots, 5.0), -1)


func test_a_long_text_is_cut_over_the_ping() -> void:
	assert_eq(PingRules.label(3, ""), "3")
	assert_eq(PingRules.label(3, "Subir o quadro"), "3 · Subir o quadro")
	var shown := PingRules.label(3, "a".repeat(100))
	assert_eq(shown, "3 · " + "a".repeat(PingRules.LABEL_LENGTH) + "…")


func test_the_file_gives_back_the_same_pings() -> void:
	var pings: Array[Dictionary] = [_ping(1, 'Texto com "aspas", acento é e\nlinha'), _ping(2)]
	var found: Array[Dictionary] = PingRules.from_text(PingRules.to_text(pings))
	assert_eq(found.size(), 2)
	assert_eq(found[0].text, pings[0].text)
	assert_eq(found[0].piece, "Geometry/WallOffices")
	assert_eq(found[1].id, 2)
	assert_typeof(found[1].id, TYPE_INT)
	assert_almost_eq(found[0].position, Vector3(1.23, -0.5, -3.0), Vector3.ONE * 0.001)


func test_an_empty_list_is_a_good_file() -> void:
	assert_eq(PingRules.from_text("[]").size(), 0)


func test_a_broken_file_gives_null() -> void:
	assert_null(PingRules.from_text("[{]"))
	assert_null(PingRules.from_text('{"id": 1}'))
	assert_null(PingRules.from_text('[{"id": 1, "text": "sem lugar"}]'))
