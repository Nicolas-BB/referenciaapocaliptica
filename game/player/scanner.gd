class_name Scanner
extends Node
## The laser of the Deadline (PES-30): while the button is held, it sticks to the zombie the
## closest to the crosshair and follows it (N166-A). The bar over the zombie, and its blast, are
## in the [Overload] of each zombie.
## On the PC of the owner: the choice of the zombie, the ammo, the laser and the beeps. Only when
## something changes it says "my laser is on, and stuck to this one" to the server, which checks
## it and tells the others: every PC then knows who is stuck to whom, and fills the bars alike.
## The others see her laser and hear its beeps from the gun in the hand of her body (HeldGun).

## On every PC: a beep of the laser on a zombie, faster and faster (X218-A).
signal beeped

const BEEP := preload("res://assets/sounds/deadline_beep.ogg")

## On every PC: the laser is on, stuck or not.
var on := false
## On every PC: the zombie the laser is stuck to, or null.
var target: Zombie = null

var _told_on := false  # owner: the last thing told to the server
var _told_target := ""
var _used := 0.0  # owner: s stuck since the last unit of ammo
var _beep_left := 0.0  # s
var _burning := 0.0  # server only: s on a ShotTarget since its last damage

@onready var gun: Gun = get_parent()

@onready var _camera: Camera3D = gun.get_parent()
@onready var _beam: LaserBeam = $"../Model/Deadline/Beam"
@onready var _sound: AudioStreamPlayer = $Beep


func _ready() -> void:
	_sound.stream = BEEP


func _exit_tree() -> void:
	_set_laser(false, null)


## On every PC: the beeps, and the laser on the screen of the owner.
func _process(delta: float) -> void:
	if target != null:
		_beep_left -= delta
		if _beep_left <= 0.0:
			_beep_left = DeadlineRules.beep_wait(target.overload.fill)
			beeped.emit()
			if is_multiplayer_authority():
				_sound.play()
	if not is_multiplayer_authority():
		return
	if on:
		_beam.point_at(end(_camera.global_position, -_camera.global_basis.z))
	else:
		_beam.turn_off()


## Owner: [param delta] s more, [param holding] the button with a gun that can work. True at each
## second stuck to a zombie: one unit of ammo is spent (N181-A).
func advance(delta: float, holding: bool) -> bool:
	_set_laser(holding, _pick() if holding else null)
	var target_name := String(target.name) if target != null else ""
	if on != _told_on or target_name != _told_target:
		_told_on = on
		_told_target = target_name
		if multiplayer.is_server():
			_tell(on, target_name)
		else:
			_report.rpc_id(1, on, target_name)
	if target == null and _burnt(-_camera.global_basis.z) == null:
		return false
	_used += delta
	if _used < 1.0:
		return false
	_used -= 1.0
	return true


## Server only: the laser sticks to no [ShotTarget] (RF-35), but burns the one it points at, little
## by little. The server knows where the other players look by their flashlights.
func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		return
	var burnt: ShotTarget = null
	if on and target == null:
		var player := gun.get_parent().get_parent() as Player
		burnt = _burnt(-(player.global_basis * Basis(Vector3.RIGHT, player.flashlight.pitch)).z)
	if burnt == null:
		_burning = 0.0
		return
	_burning += delta * PowerUpRules.pace(PowerUps.coffee_on(get_tree()))
	if _burning < DeadlineRules.BURN_TICK:
		return
	_burning -= DeadlineRules.BURN_TICK
	var upgraded := WeaponRules.is_upgraded(gun.version_of(WeaponRules.Weapon.DEADLINE))
	gun.hit_target(burnt, DeadlineRules.BURN_DAMAGE * (UpgradeRules.DAMAGE if upgraded else 1))


## The open [ShotTarget] under a laser along [param forward], or null.
func _burnt(forward: Vector3) -> ShotTarget:
	if not on:
		return null
	var origin := _camera.global_position
	var far := origin + forward * DeadlineRules.RANGE
	var query := PhysicsRayQueryParameters3D.create(origin, far, Gun.SHOT_MASK)
	var hit := gun.get_world_3d().direct_space_state.intersect_ray(query)
	var found := ShotTarget.hit_by(hit.get("collider"))
	return found if found != null and found.open else null


## The zombie blew up, died or went away: the laser is free, on this PC.
func lose_target() -> void:
	target = null


## Where the laser ends, when it leaves [param origin] along [param forward]: on the zombie it is
## stuck to, or on the first thing on the way.
func end(origin: Vector3, forward: Vector3) -> Vector3:
	if target != null:
		return target.overload.laser_point()
	var far := origin + forward * DeadlineRules.RANGE
	var query := PhysicsRayQueryParameters3D.create(origin, far, Gun.SHOT_MASK)
	return gun.get_world_3d().direct_space_state.intersect_ray(query).get("position", far)


func _set_laser(is_on: bool, zombie: Zombie) -> void:
	on = is_on
	if zombie == target:
		return
	if target != null:
		target.overload.unstick(self)
	target = zombie
	_beep_left = 0.0
	if target != null:
		target.overload.stick(self)


## Owner: the zombie the laser is on now. It stays on the same one while it can; then, the closest
## to the crosshair (N166-A).
func _pick() -> Zombie:
	var origin := _camera.global_position
	var forward := -_camera.global_basis.z
	if target != null and _reaches(target, origin, forward, DeadlineRules.HOLD_DEG):
		return target
	var zombies: Array[Zombie] = []
	var points: Array[Vector3] = []
	for zombie: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
		if _reaches(zombie, origin, forward, DeadlineRules.STICK_DEG):
			zombies.append(zombie)
			points.append(_aimed_point(zombie, origin, forward))
	var index := DeadlineRules.pick(origin, forward, points)
	return zombies[index] if index >= 0 else null


func _aimed_point(zombie: Zombie, origin: Vector3, forward: Vector3) -> Vector3:
	var tall := ZombieKinds.tall(zombie.kind)
	return DeployRules.aimed_point(origin, forward, zombie.global_position, tall)


## True when the laser gets [param zombie], with no wall of the map in the way.
func _reaches(zombie: Zombie, origin: Vector3, forward: Vector3, degrees: float) -> bool:
	if not zombie.overload.is_open():
		return false
	var point := _aimed_point(zombie, origin, forward)
	if not DeadlineRules.reaches(origin, forward, point, degrees):
		return false
	var query := PhysicsRayQueryParameters3D.create(origin, point, Gun.WALL_MASK)
	return gun.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Sent by the PC of the player to the server: "my laser is on, and stuck to this zombie". The
## server checks that it came from the owner of this player (L12-A), that she has the Deadline
## (L15-A) and that the zombie is within reach.
@rpc("any_peer", "call_remote", "reliable")
func _report(is_on: bool, zombie_name: String) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	var zombie := _find(zombie_name)
	if is_on and gun.version_of(WeaponRules.Weapon.DEADLINE) < 0:
		return
	if zombie != null:
		var distance := zombie.global_position.distance_to(_camera.global_position)
		if not is_on or distance > DeadlineRules.RANGE + DeadlineRules.RANGE_SLACK:
			zombie = null
	_set_laser(is_on, zombie)
	_tell(is_on, String(zombie.name) if zombie != null else "")


## Server only: tells the others.
func _tell(is_on: bool, zombie_name: String) -> void:
	for peer_id in multiplayer.get_peers():
		if peer_id != get_multiplayer_authority():
			_see.rpc_id(peer_id, is_on, zombie_name)


@rpc("any_peer", "call_remote", "reliable")
func _see(is_on: bool, zombie_name: String) -> void:
	if multiplayer.get_remote_sender_id() == 1:
		_set_laser(is_on, _find(zombie_name))


## The zombie with this name that a laser may still fill, or null.
func _find(zombie_name: String) -> Zombie:
	if zombie_name.is_empty():
		return null
	for zombie: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
		if zombie.name == zombie_name and zombie.overload.is_open():
			return zombie
	return null
