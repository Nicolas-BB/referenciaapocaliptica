class_name PaperBall
extends MeshInstance3D
## One crumpled paper ball of the Daily (PES-36, X94-A): flies from the gun to where its pellet
## hit, bounces off, falls, stays 3 s on the floor and fades away (N81-A, N82-Ok). After the
## first bounce only the map stops it, not the zombies. Only a picture on this PC: nothing
## collides with it.

const MAP_MASK := 1
const RADIUS := PaperBallRules.SIZE / 2.0

var _from := Vector3.ZERO
var _target := Vector3.ZERO
var _direction := Vector3.FORWARD
var _normal := Vector3.UP
var _hits := true  # false when the pellet hit nothing: it goes away at the end of the way
var _velocity := Vector3.ZERO
var _axis := Vector3.RIGHT  # it tumbles around this while it falls
var _time := 0.0  # s since the shot
var _bounced := false
var _resting := false
var _rested := 0.0  # s on the floor


## A ball from [param from] to [param target], on something turned to [param normal].
## [param direction] is the line of the pellet; [param hits] is false if it hit nothing.
func throw(from: Vector3, direction: Vector3, target: Vector3, normal: Vector3, hits: bool) -> void:
	_from = from
	_target = target + normal * RADIUS
	_direction = direction
	_normal = normal
	_hits = hits
	global_position = from


func _process(delta: float) -> void:
	_time += delta
	if _resting:
		_rested += delta
		if _rested >= PaperBallRules.FLOOR_TIME:
			queue_free()
		else:
			Papers.fade(self, PaperRules.opacity(_rested, PaperBallRules.FLOOR_TIME))
	elif _bounced:
		_fall(delta)
	else:
		_fly()


func _fly() -> void:
	var way := PaperRules.flight(_time, _from.distance_to(_target))
	global_position = _from.lerp(_target, way)
	if way < 1.0:
		return
	if not _hits:
		queue_free()
		return
	_bounced = true
	_velocity = PaperBallRules.first_bounce(_direction, _normal)
	var across := _velocity.cross(Vector3.UP)
	_axis = Vector3.RIGHT if across.is_zero_approx() else across.normalized()


func _fall(delta: float) -> void:
	if _time > PaperBallRules.MAX_TIME:
		queue_free()
		return
	_velocity += Vector3.DOWN * PaperBallRules.GRAVITY * delta
	var step := _velocity * delta
	var ahead := global_position + step + step.normalized() * RADIUS
	var query := PhysicsRayQueryParameters3D.create(global_position, ahead, MAP_MASK)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	rotate(_axis, PaperBallRules.SPIN * delta)
	if hit.is_empty():
		global_position += step
		return
	global_position = hit.position + hit.normal * RADIUS
	_velocity = PaperBallRules.next_bounce(_velocity, hit.normal)
	_resting = _velocity == Vector3.ZERO
