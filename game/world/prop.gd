class_name Prop
extends RigidBody3D
## An object that moves when somebody bumps into it or shoots it (PES-37, W29-A, N86-B):
## a chair, the fern, the fire extinguisher. The origin of the node is on the floor.
## It is on physics layer 6 (props), which no player, zombie or shot collides with, so it
## never blocks anybody. Only the server moves it (N85-B): the bodies that touch it push it
## away, and the Gun of each player pushes it on a shot. The Synchronizer node sends its place
## to every PC only while it moves, the ones that join later included, and each PC follows it
## smoothly. The horde puts it back in its place at a new match (N87-A).

const GROUP := &"props"
const MASK := 32  # physics layer 6 (props): who the shots look for, besides their own mask
const BODY_MASK := 2 | 4  # physics layers 2 (players) and 3 (zombies): who pushes it
const MAX_BODIES := 8  # the bodies that push it at once

## The size that touches the bodies: a standing cylinder around the middle.
@export var push_radius := 0.3
## The height of the push, from the floor: above the center of mass, the object tips over.
@export var push_height := 0.45

## The last place and turn the server sent. Set by the server only.
var place := Vector3.ZERO:
	set = _set_place
var turn := Quaternion.IDENTITY

var _home := Transform3D.IDENTITY
var _query := PhysicsShapeQueryParameters3D.new()


func _ready() -> void:
	_home = global_transform
	place = _home.origin
	turn = _home.basis.get_rotation_quaternion()
	var around := CylinderShape3D.new()
	around.radius = push_radius
	around.height = push_height
	_query.shape = around
	_query.collision_mask = BODY_MASK


## Server only, at a new match: back in its place, still (N87-A).
func restore() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = _home
	_tell()


## Server only: where it is now becomes its place. The build mode uses it (PES-42).
func settle() -> void:
	_home = global_transform
	_tell()


## Server only: a pellet went through it at [param point], with [param push] in N·s (N86-B).
func shove(point: Vector3, push: Vector3) -> void:
	apply_impulse(push, point - global_position)


## Server only: every object on the line of a shot, from [param from] to [param to], takes the
## push, because the shot goes through all of them (N86-B).
static func shove_line(
	space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, push: float
) -> void:
	var query := PhysicsRayQueryParameters3D.create(from, to, MASK)
	var direction := from.direction_to(to)
	var passed: Array[RID] = []
	while true:
		query.exclude = passed
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			return
		passed.append(hit.rid)
		if hit.collider is Prop:
			(hit.collider as Prop).shove(hit.position, direction * push)


func _physics_process(_delta: float) -> void:
	var decides := multiplayer.is_server()
	if freeze == decides:
		freeze = not decides  # the other PCs only show what the server sends
	if not decides:
		return
	if global_position.y < PropRules.LOWEST:
		restore()
		return
	# Before the push: the velocity read here does not know the push of this step yet, so
	# writing it afterwards would erase the push.
	if linear_velocity.length() > PropRules.MAX_SPEED:
		linear_velocity = linear_velocity.limit_length(PropRules.MAX_SPEED)
	if angular_velocity.length() > PropRules.MAX_SPIN:
		angular_velocity = angular_velocity.limit_length(PropRules.MAX_SPIN)
	_get_pushed()
	_tell()


func _process(delta: float) -> void:
	if multiplayer.is_server():
		return
	var share := PropRules.follow(delta)
	global_position = global_position.lerp(place, share)
	quaternion = quaternion.slerp(turn, share)


## Each body that touches it moves it out of the way, at the height of the push (N88-A).
func _get_pushed() -> void:
	var middle := global_transform * center_of_mass
	_query.transform = Transform3D(Basis.IDENTITY, middle)
	var speed := linear_velocity
	for hit in get_world_3d().direct_space_state.intersect_shape(_query, MAX_BODIES):
		var away: Vector3 = middle - (hit.collider as Node3D).global_position
		away.y = 0.0
		var wanted := PropRules.push_speed(away.length(), push_radius)
		away = away.normalized() if away.length() > 0.01 else global_basis.x
		var missing := wanted - speed.dot(away)
		if wanted <= 0.0 or missing <= 0.0:
			continue
		speed += away * missing
		var point := Vector3(middle.x, global_position.y + push_height, middle.z)
		apply_impulse(away * missing * mass, point - global_position)


## Server only: the place goes to the others only when it changed (N85-B).
func _tell() -> void:
	var now := global_basis.get_rotation_quaternion()
	if PropRules.moved(place, turn, global_position, now):
		turn = now
		place = global_position


## On the other PCs: a long way at once is the object back in its place, or the state of the
## match for who just joined, and it does not slide there.
func _set_place(value: Vector3) -> void:
	place = value
	if not is_node_ready() or multiplayer.is_server():
		return
	if global_position.distance_to(value) > PropRules.JUMP_DISTANCE:
		global_position = value
