extends GutTest
## Tests for the clues that each puzzle gives to the cat (N291-A, N295-A).

const GENERATOR := preload("res://game/world/fuel_generator.tscn")
const RACK := preload("res://game/world/internet_rack.tscn")
const DATA_CENTER := preload("res://game/world/data_center.tscn")
const MALL := preload("res://game/world/mall.tscn")


func test_the_cans_and_then_the_generator() -> void:
	var generator := GENERATOR.instantiate() as FuelGenerator
	generator.spots = Node3D.new()
	generator.add_child(generator.spots)
	for index in 3:
		var spot := Node3D.new()
		spot.position = Vector3(index * 3.0, 0.0, 5.0)
		generator.spots.add_child(spot)
	add_child_autofree(generator)
	assert_eq(generator.clues().size(), 3)
	var before := generator.steps()
	generator.holders = PackedInt32Array([7, FuelRules.ON_FLOOR, FuelRules.ON_FLOOR])
	assert_eq(generator.clues(), [generator.front()] as Array[Vector3], "somebody carries one")
	assert_gt(generator.steps(), before)
	generator.holders = PackedInt32Array([FuelRules.POURED, FuelRules.ON_FLOOR, FuelRules.ON_FLOOR])
	assert_eq(generator.clues().size(), 2)


func test_the_desk_and_never_the_order() -> void:
	var sequence := _find(DATA_CENTER) as LightSequence
	assert_eq(sequence.clues(), [sequence.front()] as Array[Vector3])
	sequence.phase = SequenceRules.Phase.LISTENING
	assert_eq(sequence.clues(), [sequence.front()] as Array[Vector3])
	sequence.solved = true
	assert_true(sequence.clues().is_empty())


func test_the_front_of_the_shops_and_never_the_tag() -> void:
	var safe := _find(MALL) as CodeSafe
	var clues := safe.clues()
	assert_eq(clues.size(), SafeRules.DIGITS)
	for index in clues.size():
		var shop := safe.shops.get_child(safe.spots[index * 2]) as Shop
		assert_gt(shop.to_local(clues[index]).z, 1.0, "out in the street")
	assert_lt(safe.clue_time(), INF, "it goes round the shops")
	safe.solved = true
	assert_true(safe.clues().is_empty())


func test_the_cabinet_only_when_it_works() -> void:
	var rack := RACK.instantiate() as InternetRack
	add_child_autofree(rack)
	var other := RegionPuzzle.new()
	add_child_autofree(other)
	assert_true(rack.clues().is_empty())
	other.solved = true
	assert_eq(rack.clues(), [rack.front()] as Array[Vector3])
	rack.solved = true
	assert_true(rack.clues().is_empty())


## The puzzle of the region of [param scene].
func _find(scene: PackedScene) -> RegionPuzzle:
	var region := add_child_autofree(scene.instantiate()) as Node3D
	for puzzle: RegionPuzzle in get_tree().get_nodes_in_group(RegionPuzzle.GROUP):
		if region.is_ancestor_of(puzzle):
			return puzzle
	return null
