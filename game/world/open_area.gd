class_name OpenArea
extends Node3D
## A place under the open sky, where the zombies come out of the ground near the players instead
## of through entries with boards (N208-A). Any map may have some: the horde finds them by their
## group. The origin of the node is on the floor, in the middle of the area.

const GROUP := &"open_areas"
const MAP_SLACK := 0.3  # m: a place farther than this from the navigation map is inside something

## The size of the area on the floor, along X and Z.
@export var size := Vector2(15, 40)


func _enter_tree() -> void:
	add_to_group(GROUP)


func has(point: Vector3) -> bool:
	return RiseRules.inside(to_local(point), size)


## Server only: a free place near [param player] for a zombie to come out, or [constant
## Vector3.INF] when none of the ones tried is good. The navigation map tells the free ground from
## the cars and the walls.
func rise_point(player: Vector3, players: Array[Vector3], zombies: Array[Vector3]) -> Vector3:
	var map := get_world_3d().navigation_map
	var points: Array[Vector3] = []
	for attempt in RiseRules.TRIES:
		var point := RiseRules.candidate(player, randf(), randf())
		point.y = global_position.y
		if not has(point):
			continue
		var ground := NavigationServer3D.map_get_closest_point(map, point)
		if Vector2(ground.x - point.x, ground.z - point.z).length() <= MAP_SLACK:
			points.append(point)
	var picked := RiseRules.pick(points, players, zombies)
	return points[picked] if picked != -1 else Vector3.INF
