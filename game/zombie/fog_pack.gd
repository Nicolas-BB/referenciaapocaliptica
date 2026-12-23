class_name FogPack
extends RefCounted
## Server only: sends the 404 after each player on foot in the fog, in the waves and in the pauses
## (N221-A, N240-A). They are extra: they do not count for the wave nor pay. The [Horde] has one
## of these, and the zombies are born by its spawner. On a map with no [Fog], it does nothing.

var _waits := {}  # Player -> s until the next one comes for her


## Asks [param spawn] for each new 404, with its place; it answers with the zombie.
func work(delta: float, players: Array[Node], zombies: Array[Node], spawn: Callable) -> void:
	if players.is_empty():
		return
	var tree := players[0].get_tree()
	var fog := tree.get_first_node_in_group(Fog.GROUP) as Fog
	if fog == null or PowerUps.photo_on(tree):
		return
	for player: Player in players:
		if not is_prey(player, fog):
			_waits.erase(player)
			continue
		_waits[player] = _waits.get(player, StalkerRules.SPAWN_EVERY) - delta
		if _waits[player] > 0.0 or _hunters(player, zombies) >= StalkerRules.MAX_PER_PLAYER:
			continue
		var place := _place(player, players, fog)
		if place != Vector3.INF:
			_waits[player] = StalkerRules.SPAWN_EVERY
			(spawn.call(place) as Zombie).target = player


## A new match: everybody has the first seconds again.
func clear() -> void:
	_waits.clear()


## True when the 404 may hunt [param player]: standing, on foot and in the thick of the fog.
static func is_prey(player: Player, fog: Fog) -> bool:
	return (
		player != null
		and fog != null
		and player.health.is_standing()
		and not player.riding
		and fog.is_thick(player.global_position)
	)


func _hunters(player: Player, zombies: Array[Node]) -> int:
	var count := 0
	for zombie: Zombie in zombies:
		if ZombieKinds.is_extra(zombie.kind) and zombie.is_alive() and zombie.target == player:
			count += 1
	return count


## A free place in the fog that nobody sees, or [constant Vector3.INF]: it tries again soon.
func _place(player: Player, players: Array[Node], fog: Fog) -> Vector3:
	var others: Array[Vector3] = []
	for other: Player in players:
		others.append(other.global_position)
	var map := player.get_world_3d().navigation_map
	for attempt in StalkerRules.TRIES:
		var point := StalkerRules.candidate(player.global_position, randf(), randf())
		point.y = fog.global_position.y
		var ground := NavigationServer3D.map_get_closest_point(map, point)
		var free := Vector2(ground.x - point.x, ground.z - point.z).length() <= OpenArea.MAP_SLACK
		if free and fog.is_thick(point) and StalkerRules.is_hidden(point, others):
			if not OpenArea.is_covered(player.get_world_3d(), point):
				return point
	return Vector3.INF
