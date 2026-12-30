class_name KeepsakePlace
extends Node3D
## A place of the map where one of the things of Fabiano may be (E23-A). Its children are the points
## on the floor, one drawn in each match (N352-A), and the picture is the clue that the screens
## show (N351-A). Any map may have as many as it wants, three or more.

const GROUP := &"keepsake_places"

## Different in each place of the map: every PC finds it by this.
@export var number := 0
@export var picture: Texture2D


func _enter_tree() -> void:
	add_to_group(GROUP)


## Every place of the map of [param tree], in the order of their numbers.
static func all(tree: SceneTree) -> Array[KeepsakePlace]:
	var found: Array[KeepsakePlace] = []
	for place: KeepsakePlace in tree.get_nodes_in_group(GROUP):
		found.append(place)
	found.sort_custom(func(a: KeepsakePlace, b: KeepsakePlace) -> bool: return a.number < b.number)
	return found


## The place [param wanted] of the map of [param tree], or null.
static func numbered(tree: SceneTree, wanted: int) -> KeepsakePlace:
	for place: KeepsakePlace in tree.get_nodes_in_group(GROUP):
		if place.number == wanted:
			return place
	return null
