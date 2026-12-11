class_name Zombie
extends CharacterBody3D
## A test zombie of M2: chases its target along the navigation map of the server (Z4-A).
## Only the server moves it (L10-A); the Synchronizer node sends its position and rotation
## to the others every frame, without smoothing (L11-A). The horde picks the target.
## It collides with the walls, the players and the other zombies (Z11-A), and it neither
## jumps nor climbs. It is on physics layer 3 (zombies), the one the shots see (N8-A).

## The player this zombie chases, or null. Set by the horde (Z10-A), on the server only.
var target: Node3D = null
## Server only (G3-B). The others never need it.
var health := WeaponRules.ZOMBIE_HEALTH

@onready var _agent: NavigationAgent3D = $NavigationAgent3D


func _ready() -> void:
	set_physics_process(multiplayer.is_server())


## Server only. With no health left, the zombie goes away at once, on every PC, and the
## horde brings another one (Z15-A, Z8-B).
func take_damage(amount: int) -> void:
	if health <= 0:
		return  # already dead, waiting to be removed
	health -= amount
	if health <= 0:
		queue_free()


func _physics_process(delta: float) -> void:
	var walk := Vector3.ZERO
	if is_instance_valid(target):
		walk = _walk_towards(target.global_position)
	velocity.x = walk.x
	velocity.z = walk.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= Movement.GRAVITY * delta
	move_and_slide()


## Until it is [constant ZombieRules.STOP_DISTANCE] away from the target, returns the
## velocity towards the next corner of the path, facing where it walks; once there, stops
## facing the target (Z12-A, Z14-A). The facing picks the drawing of each side in M4 (X5-A).
func _walk_towards(goal: Vector3) -> Vector3:
	var to_goal := goal - global_position
	to_goal.y = 0.0
	if to_goal.length() <= ZombieRules.STOP_DISTANCE:
		_face(to_goal)
		return Vector3.ZERO
	_agent.target_position = goal
	var to_corner := _agent.get_next_path_position() - global_position
	to_corner.y = 0.0
	_face(to_corner)
	if to_corner.is_zero_approx():
		return Vector3.ZERO
	return to_corner.normalized() * ZombieRules.SPEED


func _face(direction: Vector3) -> void:
	if not direction.is_zero_approx():
		rotation.y = atan2(-direction.x, -direction.z)  # the front of a node is -Z
