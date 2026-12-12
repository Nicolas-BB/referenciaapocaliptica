class_name Zombie
extends CharacterBody3D
## A zombie: chases its target along the navigation map of the server (Z4-A).
## Only the server moves it (L10-A); the Synchronizer node sends its position and rotation
## to the others every frame, without smoothing (L11-A). The horde picks the target.
## It collides with the walls, the players and the other zombies (Z11-A), and it neither
## jumps nor climbs. It is on physics layer 3 (zombies), the one the shots see (N8-A).
## Within reach of its target, it hits it (Z16-A, Z17-A) and leans its body forward (X11-A).
## It appears outside, in the yard of an entry, and first walks in through it in a straight
## line, with no target (Z30-A); once inside, the horde gives it the nearest player. While
## the entry has boards, it stops in front of it and tears them off, one at a time, at its own
## pace (Z30-A, Z31-A); it never hits from outside.

const LUNGE_TIME := 0.2  # s of the lean of a hit (X11-A)
const LUNGE_DEGREES := 25.0

## The player this zombie chases, or null. Set by the horde (Z10-A), on the server only.
var target: Node3D = null
## Server only (G3-B). The horde sets it by the wave (Z26-A); the others never need it.
var health := WeaponRules.ZOMBIE_HEALTH
## How many hits it gave. The server counts them, the Synchronizer node sends each change,
## and every PC leans the body when it changes (X11-A).
var attacks := 0:
	set = _set_attacks
## Server only: the entry it comes in through, while it is still outside (Z30-A); null once
## inside. Set by the horde.
var entry: Barricade = null

var _at_opening := false  # server only: reached the front of its entry, outside
var _tear_wait := BarricadeRules.TEAR_TIME  # server only: s until it tears off the next board
var _was_in_reach := false  # server only
var _attack_wait := 0.0  # server only: s until the next hit
var _lunge_left := 0.0

@onready var _agent: NavigationAgent3D = $NavigationAgent3D
@onready var _pivot: Node3D = $Pivot


func _ready() -> void:
	set_physics_process(multiplayer.is_server())


func _process(delta: float) -> void:
	if _lunge_left <= 0.0:
		return
	_lunge_left = maxf(0.0, _lunge_left - delta)
	var progress := 1.0 - _lunge_left / LUNGE_TIME
	# A negative angle on X leans the top towards -Z, the front of the zombie.
	_pivot.rotation.x = -deg_to_rad(LUNGE_DEGREES) * sin(PI * progress)


## Server only. With no health left, the zombie goes away at once, on every PC (Z15-A).
## The horde brings the next one of the wave, if there is one (Z25-A).
## Returns true when this hit killed it, for the money of the shot (G10-A).
func take_damage(amount: int) -> bool:
	if not is_alive():
		return false  # already dead, waiting to be removed
	health -= amount
	if health <= 0:
		queue_free()
		return true
	return false


## Server only: false once its health is over, while it waits to be removed.
func is_alive() -> bool:
	return health > 0


func _physics_process(delta: float) -> void:
	var walk := Vector3.ZERO
	if entry != null:
		walk = _come_in(delta)
	elif is_instance_valid(target):
		walk = _walk_towards(target.global_position)
	velocity.x = walk.x
	velocity.z = walk.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= Movement.GRAVITY * delta
	move_and_slide()
	_attack(delta)


## Server only. Hits only its target: the first hit comes
## [constant HealthRules.FIRST_ATTACK_DELAY] after it gets within reach, then one every
## [constant HealthRules.ATTACK_INTERVAL] while it stays there (Z16-A, Z17-A).
func _attack(delta: float) -> void:
	var target_health: Health = null
	if is_instance_valid(target):
		target_health = target.get_node_or_null("Health") as Health
	# A player who is down is left alone (Z18-A); the horde picks another target soon.
	var in_reach := (
		target_health != null
		and target_health.is_standing()
		and HealthRules.can_reach(global_position, target.global_position)
	)
	if not in_reach:
		_was_in_reach = false
		return
	if not _was_in_reach:
		_was_in_reach = true
		_attack_wait = HealthRules.FIRST_ATTACK_DELAY
	_attack_wait -= delta
	if _attack_wait > 0.0:
		return
	_attack_wait += HealthRules.ATTACK_INTERVAL
	target_health.take_damage(HealthRules.ZOMBIE_DAMAGE)
	attacks += 1


## The first sync of a new zombie may send the same value: that is not a hit.
func _set_attacks(value: int) -> void:
	if value == attacks:
		return
	attacks = value
	_lunge_left = LUNGE_TIME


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


## Server only, outside: straight to the front of the entry, then through the opening to the
## inside, where it starts to chase (Z30-A). While the entry has boards, it keeps going to the
## front and, within [constant BarricadeRules.TEAR_REACH] of it, tears one off every
## [constant BarricadeRules.TEAR_TIME]; a zombie stuck behind another one tears too (Z31-A).
## Returns the velocity, facing where it walks.
func _come_in(delta: float) -> Vector3:
	if entry.boards > 0:
		_at_opening = false
		_tear(delta)
		if BarricadeRules.arrived(global_position, entry.outside_position()):
			_face(entry.inside_position() - global_position)
			return Vector3.ZERO
		return _walk_straight(entry.outside_position())
	var point := entry.inside_position() if _at_opening else entry.outside_position()
	if BarricadeRules.arrived(global_position, point):
		if _at_opening:
			entry = null  # inside: from the next choice on, the horde gives it a target
			return Vector3.ZERO
		_at_opening = true
		point = entry.inside_position()
	return _walk_straight(point)


## Server only: the time to the next board runs only within reach of the front of the entry.
func _tear(delta: float) -> void:
	if not BarricadeRules.can_tear(global_position, entry.outside_position()):
		_tear_wait = BarricadeRules.TEAR_TIME
		return
	_tear_wait -= delta
	if _tear_wait <= 0.0:
		_tear_wait += BarricadeRules.TEAR_TIME
		entry.tear_off()


## The velocity straight to [param point], on the floor, facing it.
func _walk_straight(point: Vector3) -> Vector3:
	var to_point := point - global_position
	to_point.y = 0.0
	_face(to_point)
	return to_point.normalized() * ZombieRules.SPEED


func _face(direction: Vector3) -> void:
	if not direction.is_zero_approx():
		rotation.y = atan2(-direction.x, -direction.z)  # the front of a node is -Z
