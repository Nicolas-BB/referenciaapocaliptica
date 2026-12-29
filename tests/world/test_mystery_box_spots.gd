extends GutTest
## Tests for the mystery box that changes places, in game/world/mystery_box.gd (N315-A, W112-A).

const BOX := preload("res://game/world/mystery_box.tscn")
const PIECES: Array[String] = [
	"res://game/world/office_map.tscn",
	"res://game/world/reception.tscn",
	"res://game/world/gas_station.tscn",
	"res://game/world/data_center.tscn",
	"res://game/world/mall.tscn",
]
const SHOTGUN := WeaponRules.Weapon.DAILY

var box: MysteryBox
var wallet: Wallet


func before_each() -> void:
	box = add_child_autofree(BOX.instantiate())
	wallet = autofree(Wallet.new())
	wallet.money = 0


func _add_spots(count: int) -> void:
	for index in count:
		var spot := Marker3D.new()
		spot.position = Vector3(10.0 * (index + 1), 0.0, 0.0)
		spot.add_to_group(MysteryBox.SPOTS)
		add_child_autofree(spot)


func _let_run(seconds: float) -> void:
	for step in ceili(seconds * 60.0) + 1:
		box._physics_process(1.0 / 60.0)


## Draws until the box is empty, taking every gun at once.
func _draw_until_empty() -> int:
	for draw in 500:
		box.start(1, SHOTGUN, wallet, 950)
		if box.prize == BoxRules.NOTHING:
			return draw
		box.clear()
	return -1


func test_each_piece_of_the_map_has_its_spot() -> void:
	for path in PIECES:
		var state := (load(path) as PackedScene).get_state()
		var spots := 0
		for index in state.get_node_count():
			if state.get_node_groups(index).has(MysteryBox.SPOTS):
				spots += 1
		assert_eq(spots, 1, path)


func test_a_new_match_puts_it_in_one_of_the_spots() -> void:
	_add_spots(3)
	box.restart()
	_let_run(BoxRules.SINK_TIME)
	assert_has([10.0, 20.0, 30.0], box.global_position.x)
	assert_almost_eq(box.global_position.y, 0.0, 0.001)


func test_with_no_spots_it_stays_where_the_map_put_it() -> void:
	box.restart()
	_let_run(BoxRules.SINK_TIME)
	assert_eq(box.global_position, Vector3(0.0, 0.0, MysteryBox.LID_ROOM))
	assert_eq(_draw_until_empty(), -1)


func test_empty_the_money_comes_back_and_it_changes_places() -> void:
	_add_spots(3)
	box.restart()
	var before := box.home.origin
	assert_gte(_draw_until_empty(), BoxRules.SURE_DRAWS)
	assert_eq(wallet.money, 0)
	_let_run(BoxRules.ROLL_TIME)
	assert_eq(box.state, BoxRules.State.EMPTY)
	assert_eq(wallet.money, 950)
	assert_eq(box.home.origin, before)
	_let_run(BoxRules.EMPTY_TIME)
	assert_eq(box.state, BoxRules.State.IDLE)
	assert_ne(box.home.origin, before)
	assert_eq(wallet.money, 950)


func test_a_new_match_never_leaves_it_under_the_floor() -> void:
	_add_spots(3)
	for time in 20:  # some of them draw the spot where it is sinking
		box.restart()
		_draw_until_empty()
		_let_run(BoxRules.ROLL_TIME)
		_let_run(BoxRules.EMPTY_TIME - 0.2)
		assert_lt(box.global_position.y, -0.5)
		box.restart()
		_let_run(BoxRules.SINK_TIME)
		assert_almost_eq(box.global_position.y, 0.0, 0.001)


func test_in_the_new_spot_the_first_draws_give_a_gun_again() -> void:
	_add_spots(3)
	box.restart()
	for time in 20:
		assert_gte(_draw_until_empty(), BoxRules.SURE_DRAWS)
		_let_run(BoxRules.ROLL_TIME)
		_let_run(BoxRules.EMPTY_TIME)
