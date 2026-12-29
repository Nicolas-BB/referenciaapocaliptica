class_name Barrier
extends Node3D
## The barrier the Infra puts on the floor (RF-80, E25-A): a road barrier that stops zombies and
## players, and lets the shots go over it (N321-A). Each player has only one, inside the
## [Builder], hidden until it goes up: a new one takes the place of the old one (N324-A).
## The server decides everything. Its Synchronizer sends where it is, its life and its last
## seconds to every PC, the ones that join later included, and each PC shows it from there.
## On the server, it is also a hole in the navigation map of the zombies, with an expensive way
## through it (the Links): so they go around it when they can, and only then hit it (N322-A).

const GROUP := &"barriers"
const HIT_SOUNDS: Array[AudioStream] = [
	preload("res://assets/sounds/board_tear_1.ogg"),
	preload("res://assets/sounds/board_tear_2.ogg"),
]
const BREAK_SOUND := preload("res://assets/sounds/board_break.ogg")
const PLACE_SOUND := preload("res://assets/sounds/board_nail.ogg")
const CLEARED := -1  # a life that means "gone, with no noise"
const WALL_MASK := 1  # walls, furniture and closed doors
const TAKEN_MASK := 2 | 4 | 8 | 16  # players, zombies and the entries in the walls
const SHAKE := 0.12  # rad, when it is hit
const SHAKE_TIME := 0.25  # s

## Where it is, on the floor. Set by the server only, like the ones below.
var spot := Vector3.ZERO:
	set(value):
		spot = value
		_apply()
## Where its front looks, in radians.
var turn := 0.0:
	set(value):
		turn = value
		_apply()
## More than 0 while it is up.
var life := 0:
	set = _set_life
## True in its last seconds, when it blinks (H71-A).
var ending := false

var _time_left := 0.0  # server only
var _blink := 0.0
var _shake: Tween

@onready var _body: StaticBody3D = $Body
@onready var _blocker: StaticBody3D = $Blocker
@onready var _model: BarrierModel = $Model
@onready var _pieces: CPUParticles3D = $Pieces
@onready var _sound: AudioStreamPlayer3D = $Sound


func _ready() -> void:
	add_to_group(GROUP)
	_sound.max_distance = WorldSoundRules.RANGE
	_sound.unit_size = WorldSoundRules.UNIT_SIZE
	for link: NavigationLink3D in $Links.get_children():
		# Per meter: Godot 4.8 does not count the cost to enter a link in the search of the way.
		link.travel_cost = BarrierRules.DETOUR / link.start_position.distance_to(link.end_position)
	_apply()
	_set_solid(is_up())


## The player who put it left the match.
func _exit_tree() -> void:
	if is_up() and multiplayer.is_server():
		WalkMap.rebuild_at.call_deferred(get_tree(), spot, BarrierRules.WIDTH)


func is_up() -> bool:
	return life > 0


## Server only.
func raise(new_spot: Vector3, new_turn: float) -> void:
	if is_up():
		_free_the_way(spot)
	_time_left = BarrierRules.TIME
	ending = false
	spot = new_spot
	turn = new_turn
	life = BarrierRules.HEALTH
	_free_the_way(spot)


## Server only.
func take_damage(amount: int) -> void:
	if is_up():
		_leave(maxi(0, life - amount))


## Server only, at a new match.
func clear() -> void:
	if is_up():
		_leave(CLEARED)


## The first one in the way of somebody who goes from [param from] to [param to], or null.
static func between(tree: SceneTree, from: Vector3, to: Vector3) -> Barrier:
	for barrier: Barrier in tree.get_nodes_in_group(GROUP):
		if barrier.is_up() and BarrierRules.crosses(barrier.to_local(from), barrier.to_local(to)):
			return barrier
	return null


## The point of it the nearest to [param point], in the world.
func nearest(point: Vector3) -> Vector3:
	return to_global(BarrierRules.nearest(to_local(point)))


## True when one fits at [param place], looking at [param new_turn]: on an even floor, on top of
## nobody, out of the bus and with no wall between it and [param feet] (N325-A). This one does not
## count: it goes away. The [Turret] asks it too, with its own [param size] and [param free], the
## width in the middle with no walls or furniture.
func fits(
	feet: Vector3,
	place: Vector3,
	new_turn: float,
	size := BarrierRules.SIZE,
	free := BarrierRules.FREE_WIDTH
) -> bool:
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	if bus != null and BusRules.is_inside(bus.to_local(place)):
		return false
	var there := Transform3D(Basis(Vector3.UP, new_turn), place)
	for side: float in [-0.45, 0.0, 0.45]:
		var across := side * free
		var floor_point: Variant = _floor_under(there * Vector3(across, 0, 0))
		if floor_point == null or absf(floor_point.y - place.y) > BarrierRules.FLOOR_STEP:
			return false
	var middle := Vector3.UP * BarrierRules.HEIGHT / 2.0
	var ray := PhysicsRayQueryParameters3D.create(feet + middle, place + middle, 1)
	ray.exclude = bodies()
	if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		return false
	var in_wall := _touches(there, Vector3(free, size.y, size.z), WALL_MASK)
	return not in_wall and not _touches(there, size, TAKEN_MASK)


## The floor under [param point], as the place of a barrier, or [param point] with none near.
func on_floor(point: Vector3) -> Vector3:
	var floor_point: Variant = _floor_under(point)
	return point if floor_point == null else floor_point


func _floor_under(point: Vector3) -> Variant:
	var query := PhysicsRayQueryParameters3D.create(
		point + Vector3.UP * 0.6, point + Vector3.DOWN * 0.6, 1
	)
	query.exclude = bodies()
	return get_world_3d().direct_space_state.intersect_ray(query).get("position")


## True when something of [param mask] is in a box of [param size] on the floor at [param there].
func _touches(there: Transform3D, size: Vector3, mask: int) -> bool:
	var box := BoxShape3D.new()
	box.size = size - Vector3(0, 0.2, 0)  # clear of the floor
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.transform = there.translated_local(Vector3.UP * (size.y / 2.0 + 0.1))
	query.collision_mask = mask
	query.exclude = bodies()
	return not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


## What is solid in it, for who looks for something else.
func bodies() -> Array[RID]:
	return [_body.get_rid(), _blocker.get_rid()]


func _physics_process(delta: float) -> void:
	if not is_up() or not multiplayer.is_server():
		return
	_time_left -= delta
	ending = _time_left <= BarrierRules.WARN_TIME
	if _time_left <= 0.0 or _is_run_over():
		_leave(0)


func _process(delta: float) -> void:
	_blink = _blink + delta if ending else 0.0
	_model.visible = is_up() and not BarrierRules.blinks_off(_blink)


## Server only: the bus goes through it.
func _is_run_over() -> bool:
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	if bus == null or not bus.trip.is_moving():
		return false
	for side: float in [-0.5, 0.0, 0.5]:
		var point := bus.to_local(to_global(Vector3(side * BarrierRules.WIDTH, 0, 0)))
		if BusRules.runs_over(point, BusRules.SPEED):
			return true
	return false


## Server only: the new life, and the way is free again when it is over.
func _leave(new_life: int) -> void:
	life = new_life
	if not is_up():
		_free_the_way(spot)


## Server only: the navigation map there is built again, after the bodies changed.
func _free_the_way(at: Vector3) -> void:
	WalkMap.rebuild_at.call_deferred(get_tree(), at, BarrierRules.WIDTH)


## On every PC, when the server changes the value.
func _set_life(value: int) -> void:
	if value == life:
		return
	var before := life
	life = value
	if not is_node_ready():
		return
	_apply()
	if is_up() != (before > 0):
		_set_solid(is_up())
	if value > before and is_up():
		_play(PLACE_SOUND)
	elif value > 0:
		_play(HIT_SOUNDS.pick_random())
		_jolt()
	elif value == 0:
		_play(BREAK_SOUND)
		_pieces.restart()


func _apply() -> void:
	if not is_node_ready():
		return
	global_transform = Transform3D(Basis(Vector3.UP, turn), spot)
	_model.show_damage(BarrierRules.damage_share(life))


func _set_solid(value: bool) -> void:
	($Body/Shape as CollisionShape3D).set_deferred("disabled", not value)
	($Blocker/Shape as CollisionShape3D).set_deferred("disabled", not value)
	if value:
		_body.add_to_group(WalkMap.SOURCE_GROUP)
	elif _body.is_in_group(WalkMap.SOURCE_GROUP):
		_body.remove_from_group(WalkMap.SOURCE_GROUP)
	for link: NavigationLink3D in $Links.get_children():
		link.enabled = value and multiplayer.is_server()


func _jolt() -> void:
	if _shake:
		_shake.kill()
	_model.rotation.x = SHAKE * (1.0 if randf() < 0.5 else -1.0)
	_shake = create_tween()
	_shake.tween_property(_model, "rotation:x", 0.0, SHAKE_TIME).set_trans(Tween.TRANS_BACK)


func _play(stream: AudioStream) -> void:
	_sound.stream = stream
	_sound.play()
