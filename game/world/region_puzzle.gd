class_name RegionPuzzle
extends Node3D
## A puzzle that repairs a part of the internet (RF-51, E20-A). It knows nothing of the map: any
## map may have it. What there is to do is in a script that extends this one, which calls
## [method _solve] on the server; the scene must have a Synchronizer that sends "solved".
## The puzzles may be solved in any order, during the waves (N275-A, N276-A). The [BusStop] with
## the same number shows if there is still something to do there (H59-A).

const GROUP := &"region_puzzles"
const PRIZE := 1500  # for each player, the same for every class (N280-A)

## The number of the stop of the bus where it is, from 0 to [constant BusRules.STOPS] - 1.
@export var stop := 0
## What it repairs, by its light on the [InternetRack] (H59-A).
@export var part := ""

## Set by the server only.
var solved := false:
	set = _set_solved


func _enter_tree() -> void:
	add_to_group(GROUP)


## The puzzle by the stop [param number] of the map of [param tree], or null.
static func at_stop(tree: SceneTree, number: int) -> RegionPuzzle:
	for puzzle: RegionPuzzle in tree.get_nodes_in_group(GROUP):
		if puzzle.stop == number:
			return puzzle
	return null


## Server only, at a new match: to be solved again, with other answers.
func clear() -> void:
	solved = false


## Server only, for the [GuideCat]: where the next clues are, on the map; none when there is nothing
## to do here now. The cat goes to the closest one.
func clues() -> Array[Vector3]:
	return []


## Server only, for the [GuideCat]: how far the puzzle is. When it goes up, the group is doing well.
func steps() -> int:
	return 0


## s with a player by a clue until the [GuideCat] goes to another one. By default, it stays until
## the clue is used.
func clue_time() -> float:
	return INF


## In front of the puzzle, on the floor.
func front() -> Vector3:
	return to_global(Vector3(0.0, 0.0, 1.0))


## Server only: it is done, and everybody earns the prize, spectators included.
func _solve() -> void:
	if solved:
		return
	solved = true
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		_reward(player)


## Server only: what each player earns.
func _reward(player: Player) -> void:
	player.wallet.money += PRIZE


## On every PC: it was solved, or a new match started.
func _show_solved() -> void:
	pass


func _set_solved(value: bool) -> void:
	if value == solved:
		return
	solved = value
	if is_node_ready():
		_show_solved()
