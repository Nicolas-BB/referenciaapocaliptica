class_name Horde
extends Node
## The director of the test zombies of M2, working on the server only (W2-A, F7-A).
## Keeps [constant ZombieRules.ALIVE_COUNT] zombies alive while there is at least one player
## in the match (A5-A), picks the spawn point (Z7-A) and the target of each zombie (Z10-A).
## The spawner creates each zombie on every PC, the ones that join later included.

const ZOMBIE_SCENE := preload("res://game/zombie/zombie.tscn")

@export var players: Node3D
@export var zombies: Node3D
@export var spawner: MultiplayerSpawner
@export var spawn_points: Node3D
@export var navigation: NavigationRegion3D

var _active := false  # true while there are players and zombies
var _halted := false  # true during the end screen (N17-A)
var _waiting: Array[float] = []  # seconds until each zombie still to come appears
var _time_to_retarget := 0.0


func _ready() -> void:
	spawner.spawn_function = _create_zombie
	set_physics_process(false)


## Server only, when the match opens: builds the navigation map from the map (Z4-A).
## The zombies come with the first player.
func open() -> void:
	navigation.bake_navigation_mesh(false)
	set_physics_process(true)


## Server only, when everybody is down: all the zombies go away at once, and none comes
## until [method resume] (N17-A).
func halt() -> void:
	_halted = true
	_clear()


## Server only, when the new match starts: the zombies start again from zero (N17-A).
func resume() -> void:
	_halted = false


func _physics_process(delta: float) -> void:
	if _halted:
		return
	var has_players := players.get_child_count() > 0
	if has_players and not _active:
		_start()
	elif not has_players and _active:
		_clear()
	if not _active:
		return
	_spawn_due(delta)
	_time_to_retarget -= delta
	if _time_to_retarget <= 0.0:
		_time_to_retarget = ZombieRules.TARGET_INTERVAL
		_retarget()


func _start() -> void:
	_active = true
	_waiting = ZombieRules.start_delays()
	_time_to_retarget = 0.0


## The last player left: all the zombies go away, and the next one starts from zero (A5-A).
func _clear() -> void:
	_active = false
	_waiting.clear()
	for zombie in zombies.get_children():
		zombie.queue_free()


func _spawn_due(delta: float) -> void:
	for index in range(_waiting.size() - 1, -1, -1):
		_waiting[index] -= delta
		if _waiting[index] <= 0.0:
			_waiting.remove_at(index)
			_spawn_zombie()


func _spawn_zombie() -> void:
	var points: Array[Vector3] = []
	for point: Node3D in spawn_points.get_children():
		points.append(point.global_position)
	var choices := ZombieRules.spawn_choices(points, _player_positions())
	if not choices.is_empty():
		spawner.spawn({"position": points[choices.pick_random()]})


## Runs on every PC: builds a zombie from the package the server sent.
func _create_zombie(data: Dictionary) -> Node:
	var zombie := ZOMBIE_SCENE.instantiate() as Zombie
	zombie.position = data.position
	if multiplayer.is_server():
		zombie.tree_exiting.connect(_on_zombie_gone)
	return zombie


## A zombie died: another one comes after a while (Z8-B). Not when the horde is cleared.
func _on_zombie_gone() -> void:
	if _active:
		_waiting.append(ZombieRules.RESPAWN_DELAY)


## Only the players standing are targets: the ones down are left alone (Z18-A).
func _retarget() -> void:
	var standing: Array[Player] = []
	var positions: Array[Vector3] = []
	for player: Player in players.get_children():
		if player.health.is_standing():
			standing.append(player)
			positions.append(player.global_position)
	for zombie: Zombie in zombies.get_children():
		var index := ZombieRules.nearest_target(zombie.global_position, positions)
		zombie.target = standing[index] if index != -1 else null


func _player_positions() -> Array[Vector3]:
	var positions: Array[Vector3] = []
	for player: Node3D in players.get_children():
		positions.append(player.global_position)
	return positions
