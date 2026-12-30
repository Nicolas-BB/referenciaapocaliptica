class_name Grenades
extends Node3D
## The grenades of the Launcher in the air (G50-A). On the server, the ones that count: it follows
## the arc of each one from the eye of who shot, finds what it touches, applies the damage of the
## blast and tells every PC. On every PC, the ones that are seen, along the same arc from the gun:
## its own shots at once, and the ones of the others when the server tells them. One that lands
## waits there for the word of the server, which comes right after.

const GROUP := &"grenades"
const MESH := preload("res://assets/weapons/grenade.res")
const JOIN_TIME := 0.25  # s from the gun, at the side of the screen, to the arc from the eye
const WAIT := 1.0  # s a landed one waits; with no word from the server, it goes away
const SPIN := 9.0  # radians per second
const PUSH := 8.0  # N·s to the objects around


## One in the air: the one the server follows has a gun, and the one that is seen, a body.
class Grenade:
	var origin: Vector3
	var direction: Vector3
	var time := 0.0
	var shooter := 0  # the peer that shot
	var gun: Gun  # it may be gone before the blast: her player left
	var weapon := 0
	var offset := Vector3.ZERO  # from the eye to the gun
	var body: MeshInstance3D
	var landed := false


var _live: Array[Grenade] = []  # server only
var _seen: Array[Grenade] = []


func _ready() -> void:
	add_to_group(GROUP)


## Server only: a grenade of [param gun], which decides where it bursts.
func launch(gun: Gun, weapon: int, origin: Vector3, direction: Vector3) -> void:
	var grenade := _create(gun, origin, direction)
	grenade.gun = gun
	grenade.weapon = weapon
	_live.append(grenade)


## Shows a grenade that leaves the gun at [param muzzle].
func throw(gun: Gun, muzzle: Vector3, origin: Vector3, direction: Vector3) -> void:
	if Network.dedicated:
		return  # nobody sees this screen
	var grenade := _create(gun, origin, direction)
	grenade.offset = muzzle - origin
	grenade.body = MeshInstance3D.new()
	grenade.body.mesh = MESH
	add_child(grenade.body)
	grenade.body.global_position = muzzle
	_seen.append(grenade)


## A grenade and a silent blast, for the menu to draw them once before the match.
static func sample() -> Node3D:
	var both := Node3D.new()
	var body := MeshInstance3D.new()
	body.mesh = MESH
	both.add_child(body)
	both.add_child(Explosion.create(true))
	return both


func _physics_process(delta: float) -> void:
	for grenade: Grenade in _live.duplicate():
		var hit := _advance(grenade, delta)
		if not hit.is_empty():
			_live.erase(grenade)
			_burst(grenade, hit.position + hit.normal * GrenadeRules.LIFT)
		elif grenade.time >= GrenadeRules.MAX_TIME:
			_live.erase(grenade)
			_burst(grenade, _place(grenade))
	for grenade: Grenade in _seen.duplicate():
		if grenade.landed:
			grenade.time += delta
			if grenade.time >= WAIT:
				_forget(grenade)
			continue
		var hit := _advance(grenade, delta)
		if hit.is_empty() and grenade.time < GrenadeRules.MAX_TIME:
			var left := maxf(0.0, 1.0 - grenade.time / JOIN_TIME)
			grenade.body.global_position = _place(grenade) + grenade.offset * left
			grenade.body.rotate_object_local(Vector3.RIGHT, SPIN * delta)
			continue
		grenade.landed = true
		grenade.time = 0.0
		if not hit.is_empty():
			grenade.body.global_position = hit.position


func _create(gun: Gun, origin: Vector3, direction: Vector3) -> Grenade:
	var grenade := Grenade.new()
	grenade.origin = origin
	grenade.direction = direction
	grenade.shooter = gun.get_multiplayer_authority()
	return grenade


## One more step in the air: what it touched on the way, or an empty answer.
func _advance(grenade: Grenade, delta: float) -> Dictionary:
	var from := _place(grenade)
	grenade.time += delta
	var query := PhysicsRayQueryParameters3D.create(from, _place(grenade), Gun.SHOT_MASK)
	query.collide_with_areas = true
	return get_world_3d().direct_space_state.intersect_ray(query)


func _place(grenade: Grenade) -> Vector3:
	return GrenadeRules.place(grenade.origin, grenade.direction, grenade.time)


## Server only: the living zombies in reach, with no wall in the way, take the damage and swing away
## from the blast. As in the other blasts, only a kill pays (G37-A).
func _burst(grenade: Grenade, point: Vector3) -> void:
	var hurt := {}  # Zombie -> damage
	if is_instance_valid(grenade.gun):
		for zombie: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
			if not zombie.is_alive():
				continue
			var away := GrenadeRules.distance(point, zombie.global_position)
			var amount := GrenadeRules.damage(away, grenade.weapon)
			if amount > 0 and not _wall_between(point, zombie.global_position):
				hurt[zombie] = amount
	var others := _hurt_others(grenade, point)
	_push_props(point)
	_explode.rpc(point, grenade.shooter, others or not hurt.is_empty())
	for zombie: Zombie in hurt:
		var way := zombie.global_position - point
		way.y = 0.0
		if way.is_zero_approx():
			way = Vector3(grenade.direction.x, 0.0, grenade.direction.z)
		zombie.flinch.rpc([FlinchRules.Part.BODY], way.normalized())
		grenade.gun.hit(zombie, hurt[zombie], false, true)


## Server only: the same, for what is not a zombie (RF-35). True when it got something.
func _hurt_others(grenade: Grenade, point: Vector3) -> bool:
	var any := false
	if not is_instance_valid(grenade.gun):
		return false
	for other in ShotTarget.all_open(get_tree()):
		var amount := GrenadeRules.damage(other.away_from(point), grenade.weapon)
		if amount > 0 and not _wall_between(point, other.global_position):
			grenade.gun.hit_target(other, amount)
			any = true
	return any


func _wall_between(point: Vector3, feet: Vector3) -> bool:
	var chest := feet + Vector3.UP * GrenadeRules.CHEST
	var query := PhysicsRayQueryParameters3D.create(point, chest, Gun.WALL_MASK)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _push_props(point: Vector3) -> void:
	for prop: Prop in get_tree().get_nodes_in_group(Prop.GROUP):
		var way := prop.global_position - point
		if way.length() <= GrenadeRules.RADIUS:
			prop.shove(prop.global_position, (way.normalized() + Vector3.UP * 0.5) * PUSH)


## From the server to every PC: the oldest grenade of the peer [param shooter] burst at
## [param point]. When it [param hurt] somebody, who shot sees the mark of a hit.
@rpc("authority", "call_local", "reliable")
func _explode(point: Vector3, shooter: int, hurt: bool) -> void:
	if Network.dedicated:
		return
	for grenade in _seen:
		if grenade.shooter == shooter:
			_forget(grenade)
			break
	var explosion := Explosion.create()
	explosion.position = to_local(point)  # before it enters, or the puffs would leave the origin
	add_child(explosion)
	if hurt and shooter == multiplayer.get_unique_id():
		for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
			if player.is_multiplayer_authority():
				player.gun.show_hit_mark(false)


func _forget(grenade: Grenade) -> void:
	grenade.body.queue_free()
	_seen.erase(grenade)
