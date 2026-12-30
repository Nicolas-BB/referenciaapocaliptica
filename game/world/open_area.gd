class_name OpenArea
extends Node3D
## A place under the open sky, where the zombies come out of the ground near the players instead
## of through entries with boards (N208-A). Any map may have some: the horde finds them by their
## group. The origin of the node is on the floor, in the middle of the area.

const GROUP := &"open_areas"
const MAP_SLACK := 0.3  # m: a place farther than this from the navigation map is inside something
const ROOF_HEIGHT := 7.0  # m: anything of the map up to here is a roof

## The size of the area on the floor, along X and Z.
@export var size := Vector2(15, 40)


func _enter_tree() -> void:
	add_to_group(GROUP)


func has(point: Vector3) -> bool:
	return RiseRules.inside(to_local(point), size)


## Server only: a free place near [param player] for a zombie to come out, or [constant
## Vector3.INF] when none of the ones tried is good. The navigation map tells the free ground from
## the cars and the walls. A place under a roof, or inside the bus, does not count (W59-A). With a
## [param den], the place is beside it, for the pack to come out together (N345-A). During a
## [param siege], it is always inside the fence (N355-A).
func rise_point(
	player: Vector3,
	players: Array[Vector3],
	zombies: Array[Vector3],
	den := Vector3.INF,
	siege: Siege = null
) -> Vector3:
	var map := get_world_3d().navigation_map
	var points: Array[Vector3] = []
	for attempt in RiseRules.TRIES:
		var point := (
			RiseRules.candidate(player, randf(), randf())
			if den == Vector3.INF
			else RiseRules.beside(den, randf(), randf())
		)
		point.y = global_position.y
		if not has(point) or (siege != null and not siege.has(point, SiegeRules.RISE_EDGE)):
			continue
		var ground := NavigationServer3D.map_get_closest_point(map, point)
		var free := Vector2(ground.x - point.x, ground.z - point.z).length() <= MAP_SLACK
		if free and not is_covered(get_world_3d(), point):
			points.append(point)
	var picked := RiseRules.pick(points, players, zombies)
	return points[picked] if picked != -1 else Vector3.INF


## Looks both ways: from below, a ray does not see the outside of what is solid, such as the earth
## over the tunnel.
static func is_covered(world: World3D, point: Vector3) -> bool:
	var low := point + Vector3.UP * 0.1
	var high := point + Vector3.UP * ROOF_HEIGHT
	return _is_blocked(world, low, high) or _is_blocked(world, high, low)


static func _is_blocked(world: World3D, from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	return not world.direct_space_state.intersect_ray(query).is_empty()
