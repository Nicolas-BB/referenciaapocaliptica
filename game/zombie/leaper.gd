class_name Leaper
extends Node3D
## What makes the werewolf leap (RF-78): it has one of these, on every PC. The server decides when
## it crouches, where it jumps to and who it hurts (N339-A, N340-A); the values are in [LeapRules].
## The place goes to the others as always, and one message at each step tells them what to show. It
## leaps over the barrier of a player (N341-A), but never through a wall, a closed door or the
## boards of an entry. When it appears, its howl is heard all over the map (X297-A).

const CLIP_NAMES := {
	ZombieRules.Clip.HOWL: "Howl",
	ZombieRules.Clip.CROUCH: "Crouch",
	ZombieRules.Clip.LEAP: "Leap",
}
const HOWL := preload("res://assets/sounds/werewolf_howl.ogg")
const LANDING := preload("res://assets/sounds/player_fall.ogg")
const LANDING_PITCH := 0.7
const WALL_MASK := 17  # the world, with the closed doors, and the boards of the entries
const FLOOR_MASK := 1
const STEPS := 6  # pieces of the way in the air, to look for walls
const BODY_RADIUS := 0.4  # m, of the ball that looks for them
const BODY_HEIGHT := 0.95  # m over the feet, its middle
const FLOOR_ABOVE := 0.5  # m over the feet of the target, from where the floor is looked for
const FLOOR_BELOW := 2.0  # m under them

var _zombie: Zombie
var _state := LeapRules.State.NONE  # server only, like the ones below
var _left := 0.0  # s until the next state, or until it may leap again
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _shown := LeapRules.State.NONE  # on every PC
var _landing := AudioStreamPlayer3D.new()


func build(zombie: Zombie) -> void:
	_zombie = zombie
	_landing.stream = LANDING
	_landing.pitch_scale = LANDING_PITCH
	_landing.bus = &"Effects"
	_landing.max_distance = SoundRules.ZOMBIE_RANGE
	_landing.unit_size = Zombie.SOUND_UNIT_SIZE
	add_child(_landing)
	var howl := AudioStreamPlayer3D.new()  # in 3D only for the side it comes from
	howl.stream = HOWL
	howl.bus = &"Effects"
	howl.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	add_child(howl)
	howl.position.y = BODY_HEIGHT
	howl.play()


## On every PC: what it shows now, or -1 to show what any other zombie would.
func clip() -> int:
	if _zombie.dead:
		return -1
	if _zombie.rise_left > 0.0:
		return ZombieRules.Clip.HOWL
	match _shown:
		LeapRules.State.CROUCH, LeapRules.State.LAND:
			return ZombieRules.Clip.CROUCH
		LeapRules.State.AIR:
			return ZombieRules.Clip.LEAP
	return -1


## Server only, at every physics frame. True while it is busy with the leap, and does nothing else.
func work(delta: float) -> bool:
	_left -= delta
	match _state:
		LeapRules.State.NONE:
			if _left > 0.0:
				return false
			_left = LeapRules.RETRY
			if not _may_leap():
				return false
			_change(LeapRules.State.CROUCH)
		LeapRules.State.CROUCH:
			if is_instance_valid(_zombie.target):
				_zombie.look_to(_zombie.target.global_position)
			if _left <= 0.0:
				_jump()
		LeapRules.State.AIR:
			var time: float = LeapRules.TIMES[LeapRules.State.AIR] - _left
			_zombie.global_position = LeapRules.place(_from, _to, time)
			if _left <= 0.0:
				_land()
		LeapRules.State.LAND:
			if _left <= 0.0:
				_change(LeapRules.State.NONE)
				_left = LeapRules.WAIT
	return true


## Server only: the floor under it, also in the air.
func floor_place() -> Vector3:
	if _state != LeapRules.State.AIR:
		return _zombie.global_position
	return _to.lerp(_from, clampf(_left / LeapRules.TIMES[LeapRules.State.AIR], 0.0, 1.0))


## Server only: it has a target standing at the right distance, out of the bus, and a free way.
func _may_leap() -> bool:
	var target := _zombie.target as Player if is_instance_valid(_zombie.target) else null
	if target == null or not target.health.is_standing() or target.riding:
		return false
	if _zombie.entry != null or _zombie.riding or not _zombie.is_on_floor():
		return false
	var feet := _zombie.global_position
	if not LeapRules.in_range(feet, target.global_position):
		return false
	return _goal(target.global_position) != Vector3.INF


## Server only: it goes to where the target is at this moment, and no longer follows her.
func _jump() -> void:
	var target := _zombie.target as Player if is_instance_valid(_zombie.target) else null
	var goal := Vector3.INF
	if target != null and not target.riding:
		goal = _goal(LeapRules.limited(_zombie.global_position, target.global_position))
	if goal == Vector3.INF:  # she got behind a wall: it runs after her
		_change(LeapRules.State.NONE)
		_left = LeapRules.WAIT / 2.0
		return
	_from = _zombie.global_position
	_to = goal
	_change(LeapRules.State.AIR)


func _land() -> void:
	_zombie.global_position = _to
	_zombie.velocity = Vector3.ZERO
	_change(LeapRules.State.LAND)
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if not player.health.is_standing():
			continue
		if HealthRules.can_reach(_to, player.global_position) and _sees(player.global_position):
			player.health.take_damage(LeapRules.DAMAGE)


func _change(state: LeapRules.State) -> void:
	_state = state
	_left = LeapRules.TIMES[state]
	_show.rpc(state)


@rpc("authority", "call_local", "reliable")
func _show(state: LeapRules.State) -> void:
	_shown = state
	if state == LeapRules.State.CROUCH:
		_zombie.growl()
	elif state == LeapRules.State.LAND:
		_landing.play()


## Where it lands to get somebody at [param point]: on the floor, in a free place, with nothing in
## the way there; or INF, with no such place.
func _goal(point: Vector3) -> Vector3:
	var feet := _zombie.global_position
	for short in LeapRules.SHORT:
		var spot: Variant = _floor_at(LeapRules.before(feet, point, short))
		if spot == null or absf(spot.y - feet.y) > LeapRules.MAX_RISE:
			continue
		if _is_free(spot) and _is_way_clear(feet, spot):
			return spot
	return Vector3.INF


func _floor_at(point: Vector3) -> Variant:
	var query := PhysicsRayQueryParameters3D.create(
		point + Vector3.UP * FLOOR_ABOVE, point + Vector3.DOWN * FLOOR_BELOW, FLOOR_MASK
	)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return null if hit.is_empty() else hit.position


func _is_free(spot: Vector3) -> bool:
	var query := _ball(spot)
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


## The barriers are low enough to go over (N341-A); everything else stops it.
func _is_way_clear(from: Vector3, to: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var low: Array[RID] = []
	for barrier: Barrier in get_tree().get_nodes_in_group(Barrier.GROUP):
		low.append_array(barrier.bodies())
	for step in STEPS:
		var time: float = LeapRules.TIMES[LeapRules.State.AIR] / STEPS
		var here := LeapRules.place(from, to, time * step)
		var query := _ball(here)
		query.motion = LeapRules.place(from, to, time * (step + 1)) - here
		query.exclude = low
		if space.cast_motion(query)[0] < 1.0:
			return false
	return true


func _ball(feet: Vector3) -> PhysicsShapeQueryParameters3D:
	var ball := SphereShape3D.new()
	ball.radius = BODY_RADIUS
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = ball
	query.transform = Transform3D(Basis.IDENTITY, feet + Vector3.UP * BODY_HEIGHT)
	query.collision_mask = WALL_MASK
	return query


## True with no wall between where it landed and somebody at [param point].
func _sees(point: Vector3) -> bool:
	var lift := Vector3.UP * BODY_HEIGHT
	var query := PhysicsRayQueryParameters3D.create(_to + lift, point + lift, FLOOR_MASK)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()
