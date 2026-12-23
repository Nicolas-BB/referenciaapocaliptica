class_name Stalker
extends RefCounted
## What makes the 404 come and go in the fog (N220-A): the server asks it where the zombie goes
## now. The values are in [StalkerRules]. The [FogPack] gives it its player, and it keeps the same
## one until she leaves the fog or falls; then it goes away (N222-A).

var _zombie: Zombie
var _fog: Fog
var _state := StalkerRules.State.CHARGE
var _way := Vector3.FORWARD  # from the player to where it goes, around her
var _turn_left := 0.0  # rad still to go around her, with the side
var _time := 0.0  # s in this state


func _init(zombie: Zombie, fog: Fog) -> void:
	_zombie = zombie
	_fog = fog


## True while it may hit.
func is_charging() -> bool:
	return _state == StalkerRules.State.CHARGE


## It hit: now it goes back, by the way it came.
func withdraw() -> void:
	_way = StalkerRules.way(_player().global_position, _zombie.global_position)
	_change(StalkerRules.State.BACK)


## Where it goes now, after [param delta] s more.
func goal(delta: float) -> Vector3:
	_time += delta
	var player := _player()
	if _state != StalkerRules.State.LEAVE and not FogPack.is_prey(player, _fog):
		if player != null:
			_way = StalkerRules.way(player.global_position, _zombie.global_position)
		_change(StalkerRules.State.LEAVE)
	match _state:
		StalkerRules.State.BACK:
			_go_back(player)
		StalkerRules.State.CIRCLE:
			_go_around(player, delta)
		StalkerRules.State.LEAVE:
			return _leave()
	if _state == StalkerRules.State.CHARGE:
		return player.global_position
	return player.global_position + _way * StalkerRules.RADIUS


func _go_back(player: Player) -> void:
	var away := _zombie.global_position.distance_to(player.global_position)
	if away >= StalkerRules.OUT_OF_SIGHT or _time >= StalkerRules.BACK_TIME:
		_turn_left = StalkerRules.turn(randf())
		_change(StalkerRules.State.CIRCLE)


## It never goes around by a place with no fog: from there, it comes at once.
func _go_around(player: Player, delta: float) -> void:
	var step := signf(_turn_left) * minf(absf(_turn_left), StalkerRules.PACE * delta)
	_turn_left -= step
	var here := StalkerRules.way(player.global_position, _zombie.global_position)
	_way = here.rotated(Vector3.UP, signf(_turn_left) * StalkerRules.AHEAD)
	var next := player.global_position + _way * StalkerRules.RADIUS
	if is_zero_approx(_turn_left) or not _fog.is_thick(next):
		_change(StalkerRules.State.CHARGE)


func _leave() -> Vector3:
	var gone := true
	for player: Player in _zombie.get_tree().get_nodes_in_group(Player.GROUP):
		var away := player.global_position.distance_to(_zombie.global_position)
		gone = gone and away >= StalkerRules.OUT_OF_SIGHT
	if gone or _time >= StalkerRules.LEAVE_TIME:
		_zombie.queue_free()
	return _zombie.global_position + _way * StalkerRules.RADIUS


func _change(state: StalkerRules.State) -> void:
	_state = state
	_time = 0.0


func _player() -> Player:
	return _zombie.target as Player if is_instance_valid(_zombie.target) else null
