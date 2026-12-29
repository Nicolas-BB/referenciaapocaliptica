class_name Overload
extends Node3D
## The bar that the lasers of the Deadline fill over a zombie, and its blast (PES-30). Every
## zombie has one, asleep until the first laser sticks.
## Every PC knows which lasers are stuck (Scanner) and fills the bar on its own, so nothing goes
## through the network while it fills (H44-A). Two lasers fill it twice as fast; with none, it
## waits and then empties (N167-A).
## The server blows it up when the bar is full: the zombie dies and the others around get hurt,
## unless a wall is between (N168-A). Who filled the most earns for all of them (G41-A). One that
## dies in any other way just falls (N182-A).

const BAR := preload("res://game/zombie/overload_bar.gdshader")
const SOUND := preload("res://assets/sounds/deadline_blast.ogg")
const SOUND_RANGE := 40.0  # m
const BAR_SIZE := Vector2(0.7, 0.1)  # m
const BAR_LIFT := 0.4  # m over the middle of the head
const LASER_HEIGHT := 1.05  # m over the feet: the lasers touch the body even when it bends

## How full the bar is, from 0 to 1.
var fill := 0.0

var _zombie: Zombie
var _head: Node3D
var _lasers: Array[Scanner] = []  # stuck now
var _shares := {}  # server only: Scanner -> how much of the bar it filled
var _idle := 0.0  # s since the last laser let go
var _blown := false
var _bar: MeshInstance3D = null  # only from the first laser on


func build(zombie: Zombie, head: Node3D) -> void:
	_zombie = zombie
	_head = head
	set_physics_process(false)


func _exit_tree() -> void:
	_free_lasers()


## True while a laser may stick to this zombie.
func is_open() -> bool:
	return not _zombie.dead and not _blown


func stick(laser: Scanner) -> void:
	if not laser in _lasers:
		_lasers.append(laser)
	set_physics_process(true)


func unstick(laser: Scanner) -> void:
	_lasers.erase(laser)
	_idle = 0.0


## Where the lasers touch the body, in the world.
func laser_point() -> Vector3:
	var height := LASER_HEIGHT * ZombieKinds.tall(_zombie.kind)
	return _zombie.global_position + Vector3.UP * height


## Only from the first laser on, until the bar is empty again.
func _physics_process(delta: float) -> void:
	if not is_open():
		_close()
		return
	var before := fill
	if _lasers.is_empty():
		fill = DeadlineRules.emptied(fill, _idle, delta)
		_idle += delta
		for laser: Variant in _shares:  # each one loses its part
			_shares[laser] *= fill / before if before > 0.0 else 0.0
	else:
		var pace := PowerUpRules.pace(PowerUps.coffee_on(get_tree()))  # N192-A
		for laser in _lasers:
			var power := UpgradeRules.PACE if laser.gun.shows_upgraded() else 1.0  # N195-A
			power *= RallyRules.POWER if laser.gun.is_boosted() else 1.0  # N332-A
			var amount := DeadlineRules.filled(_zombie.kind, delta * pace * power)
			_shares[laser] = _shares.get(laser, 0.0) + amount
			fill = minf(1.0, fill + amount)
		if fill >= 1.0 and multiplayer.is_server():
			_blow()
			return
	if fill <= 0.0:
		_shares.clear()
		_hide_bar()
		set_physics_process(false)
	else:
		_show_bar()


## Server only: the zombie dies, and the living ones around take the damage and swing away from
## it. One of the kind that bursts still bursts, on the next frame.
func _blow() -> void:
	for laser: Variant in _shares.keys():
		if not is_instance_valid(laser):  # she left the match
			_shares.erase(laser)
	var best: Scanner = DeadlineRules.biggest(_shares)
	var upgraded := WeaponRules.is_upgraded(best.gun.version_of(WeaponRules.Weapon.DEADLINE))
	var power := UpgradeRules.DAMAGE if upgraded else 1  # N195-A
	var feet := _zombie.global_position
	var hurt := {}  # Zombie -> damage
	for other: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
		if other != _zombie and other.is_alive():
			var amount := DeadlineRules.blast_damage(feet.distance_to(other.global_position))
			if amount > 0 and not _wall_between(feet, other.global_position):
				hurt[other] = amount * power
	_burst.rpc()
	best.gun.hit(_zombie, _zombie.health, false)
	for other: Zombie in hurt:
		var away := other.global_position - feet
		away.y = 0.0
		other.flinch.rpc([FlinchRules.Part.BODY], away.normalized())
		best.gun.hit(other, hurt[other], false, true)  # pays only the kill (G37-A)


func _wall_between(from: Vector3, to: Vector3) -> bool:
	var lift := Vector3.UP * BlastRules.HEIGHT
	var query := PhysicsRayQueryParameters3D.create(from + lift, to + lift, Gun.WALL_MASK)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## From the server to every PC: the bar is full. Nothing is left of the body but the papers; the
## kind that bursts vanishes by itself.
@rpc("authority", "call_local", "reliable")
func _burst() -> void:
	_blown = true
	_close()
	if not ZombieKinds.bursts(_zombie.kind):
		_zombie.vanish()
	if Network.dedicated:
		return  # nobody sees this screen
	var papers := PaperBlast.new()
	add_child(papers)
	papers.global_position = laser_point()
	var sound := AudioStreamPlayer3D.new()
	sound.stream = SOUND
	sound.bus = &"Effects"
	sound.max_distance = SOUND_RANGE
	sound.unit_size = Zombie.SOUND_UNIT_SIZE
	add_child(sound)
	sound.global_position = laser_point()
	sound.play()


## Dead or blown up: no bar, and the lasers go free.
func _close() -> void:
	_free_lasers()
	_hide_bar()
	set_physics_process(false)


func _free_lasers() -> void:
	for laser in _lasers:
		laser.lose_target()
	_lasers.clear()


func _show_bar() -> void:
	if Network.dedicated:
		return
	if _bar == null:
		_bar = make_bar()
		add_child(_bar)
	_bar.show()
	_bar.global_position = _head.global_position + Vector3.UP * BAR_LIFT
	(_bar.material_override as ShaderMaterial).set_shader_parameter("fill", fill)


func _hide_bar() -> void:
	if _bar != null:
		_bar.hide()


## A bar, empty. The menu also shows one for a moment, for the video card to prepare it.
static func make_bar() -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = BAR_SIZE
	var material := ShaderMaterial.new()
	material.shader = BAR
	var bar := MeshInstance3D.new()
	bar.mesh = quad
	bar.material_override = material
	bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return bar
