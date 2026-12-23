class_name Drops
extends Node3D
## The guns on the floor of the match (PES-39, F18-Ok, L17-Ok). On the server: it throws the gun
## that leaves a hand (N39, W14) and clears the floor at a new match (N42-A). The factory of the
## drops (the spawner) creates each gun on every PC, the ones that join later included, and
## removes it from every PC when the server frees it.

const GROUP := &"drops"
const DROP_SCENE := preload("res://game/world/dropped_weapon.tscn")
## Physics layers 1 (the map, the doors, the mystery box) and 4 (the barriers of the entries):
## a thrown gun stops before them (W16-Ok).
const WALL_MASK := 1 | 8
const FLOOR_MASK := 1  # the map, where the gun lands
const LOW_HEIGHT := 0.5  # m over the feet of the second look for walls: low boxes stop it too
const FLOOR_DEPTH := 5.0  # m under the feet where the gun still finds the floor

@export var spawner: MultiplayerSpawner


func _ready() -> void:
	spawner.spawn_function = _create


## Server only: [param weapon], with its [param ammo] and [param reserve], leaves the hand of
## [param player], thrown 1 m ahead of where she looks, or less, before a wall (W15-A, W16-Ok).
func drop(weapon: int, ammo: int, reserve: int, player: Node3D) -> void:
	var feet := player.global_position
	var chest := feet + Vector3.UP * DropRules.THROW_HEIGHT
	var direction := DropRules.throw_direction(-player.global_basis.z)
	var wall_distance := minf(
		_wall_distance(chest, direction), _wall_distance(feet + Vector3.UP * LOW_HEIGHT, direction)
	)
	var ahead := feet + direction * DropRules.throw_length(wall_distance)
	var over := ahead + Vector3.UP * DropRules.THROW_HEIGHT
	var ground := _cast(over, ahead + Vector3.DOWN * FLOOR_DEPTH, FLOOR_MASK)
	var landing: Vector3 = ahead if ground.is_empty() else ground.position
	var to := Bus.landing(get_tree(), landing)
	var from := chest - landing
	var bus := Bus.around(get_tree(), landing)
	if bus != null:
		from = bus.global_basis.inverse() * from  # the gun lies turned as the bus is
	var data := {"weapon": weapon, "ammo": ammo, "reserve": reserve, "from": from, "to": to}
	spawner.spawn(data)


## Server only, at a new match: no gun on the floor (N42-A).
func clear() -> void:
	for child in get_children():
		child.queue_free()


## The distance to the first wall ahead of [param from], or [constant INF] within the throw.
func _wall_distance(from: Vector3, direction: Vector3) -> float:
	var reach := DropRules.THROW_DISTANCE + DropRules.WALL_GAP
	var hit := _cast(from, from + direction * reach, WALL_MASK)
	return INF if hit.is_empty() else from.distance_to(hit.position)


func _cast(from: Vector3, to: Vector3, mask: int) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to, mask)
	return get_world_3d().direct_space_state.intersect_ray(query)


## On every PC: the gun on the floor from the data of the server.
func _create(data: Dictionary) -> Node:
	var dropped := DROP_SCENE.instantiate() as DroppedWeapon
	dropped.weapon = data.weapon
	dropped.ammo = data.ammo
	dropped.reserve = data.reserve
	dropped.thrown_from = data.from
	Bus.put_down(get_tree(), dropped, data.to)
	return dropped
