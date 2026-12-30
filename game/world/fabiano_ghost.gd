class_name FabianoGhost
extends Node3D
## The ghost of Fabiano (RF-33, E22-A): now and then it shows up far away, looks at the group, and
## vanishes when somebody gets close. There is one for the whole match, and it knows nothing of
## the map: any floor where a zombie walks will do. The origin of this node stays at the origin of
## the map, and nothing hits it.
## On the server: when and where, by the [HauntRules]. The Synchronizer sends the place and if it
## is there. On every PC: the fade, the sound and the look at the closest player.

const GROUP := &"fabiano_ghosts"
const WORLD_MASK := 1  # physics layer 1 (world)
const FADE_IN := 1.2  # s
const FADE_OUT := 0.45  # s
const TURN_SPEED := 2.5
const SOUND_RANGE := 45.0  # m
const SOUND_UNIT := 12.0  # m with the full volume

## Set by the server only. It comes before "here", so that it appears in the right place.
var place := Vector3.ZERO
var here := false:
	set = _set_here

var _waited := 0.0  # s since it left; server only, like the ones below
var _try_wait := 0.0
var _stayed := 0.0
var _staged := 0.0  # s left of the time it was called to a place

var _alpha := 0.0

@onready var _body: FabianoBody = $Body
@onready var _sound: AudioStreamPlayer3D = $Body/Sound


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	_sound.max_distance = SOUND_RANGE
	_sound.unit_size = SOUND_UNIT
	_body.visible = false


## Server only, at a new match.
func clear() -> void:
	here = false
	_waited = 0.0
	_try_wait = 0.0
	_staged = 0.0


## Server only: it shows up at [param at], on the map, for [param seconds], however close the
## players are (N357-A).
func appear(at: Vector3, seconds: float) -> void:
	here = false
	place = at
	_staged = seconds
	here = true


func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		return
	if _staged > 0.0:
		_staged -= delta
		here = _staged > 0.0
		_waited = 0.0
		return
	if Siege.running(get_tree()) != null:  # only who calls it sees it now
		here = false
		return
	var watchers := _watchers()
	if watchers.is_empty():  # no match, or everybody fell
		here = false
		return
	var people: Array[Vector3] = []
	for player in watchers:
		people.append(player.global_position)
	if here:
		_stayed += delta
		if HauntRules.must_go(place, people, _stayed):
			here = false
			_waited = 0.0
		return
	_waited += delta
	_try_wait -= delta
	if _waited >= HauntRules.gap(_solved()) and _try_wait <= 0.0:
		_try_wait = HauntRules.TRY_AGAIN
		_try_to_come(watchers, people)


## Who may see it: standing, and not in the bus, which leaves it behind too soon.
func _watchers() -> Array[Player]:
	var found: Array[Player] = []
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if player.health.is_standing() and not player.riding:
			found.append(player)
	return found


func _solved() -> int:
	var count := 0
	for puzzle: RegionPuzzle in get_tree().get_nodes_in_group(RegionPuzzle.GROUP):
		count += int(puzzle.solved)
	return count


## Only where one of the players, drawn, sees it.
func _try_to_come(watchers: Array[Player], people: Array[Vector3]) -> void:
	var player: Player = watchers.pick_random()
	var from := player.global_position
	for _index in HauntRules.TRIES:
		var wanted := HauntRules.spot(from, player.global_rotation.y, randf(), randf())
		var floor_at := _floor(wanted)
		if (
			floor_at != Vector3.INF
			and HauntRules.is_there(wanted, floor_at)
			and HauntRules.is_far(floor_at, people)
			and not _is_by_bus(floor_at)
			and _sees(from, floor_at)
		):
			place = floor_at
			_stayed = 0.0
			here = true
			return


## The floor near [param at] where a zombie could stand, or INF.
func _floor(at: Vector3) -> Vector3:
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) == 0:
		return Vector3.INF
	var near := NavigationServer3D.map_get_closest_point(map, at)
	var hit := _ray(near + Vector3.UP * 0.5, near + Vector3.DOWN * 0.5)
	return hit.get("position", Vector3.INF)


func _is_by_bus(at: Vector3) -> bool:
	for bus: Bus in get_tree().get_nodes_in_group(Bus.GROUP):
		if bus.global_position.distance_to(at) < HauntRules.FROM_BUS:
			return true
	return false


## True with no wall and no corn between the eyes of a player at [param from] and the ghost.
func _sees(from: Vector3, at: Vector3) -> bool:
	var eyes := from + Vector3.UP * HauntRules.EYES
	var chest := at + Vector3.UP * HauntRules.CHEST
	if not _ray(eyes, chest).is_empty():
		return false
	for corn: Corn in get_tree().get_nodes_in_group(Corn.GROUP):
		if corn.hides(eyes, chest):
			return false
	return true


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to, WORLD_MASK)
	return get_world_3d().direct_space_state.intersect_ray(query)


func _set_here(value: bool) -> void:
	if value == here:
		return
	here = value
	if not here or not is_node_ready() or Network.dedicated:
		return
	_body.position = place
	_body.rotation.y = _way_to_closest()
	_sound.play()


## Where it turns to, in radians around Y: to the closest player.
func _way_to_closest() -> float:
	var best := INF
	var turn := _body.rotation.y
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		var way := player.global_position - place
		if player.health.is_standing() and way.length() < best:
			best = way.length()
			turn = atan2(way.x, way.z)
	return turn


func _process(delta: float) -> void:
	_alpha = move_toward(_alpha, 1.0 if here else 0.0, delta / (FADE_IN if here else FADE_OUT))
	_body.visible = _alpha > 0.0 and not Network.dedicated
	if not _body.visible:
		return
	_body.fade(_alpha, not here)
	if here:
		var turned := 1.0 - exp(-TURN_SPEED * delta)
		_body.rotation.y = lerp_angle(_body.rotation.y, _way_to_closest(), turned)
