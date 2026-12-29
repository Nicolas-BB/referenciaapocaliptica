class_name Burster
extends Node3D
## What makes a zombie burst (E18, PES-41): the "Estufado" has one, in place of the attack.
## The server lights the fuse when the zombie reaches its target, and it bursts when the fuse
## ends or as soon as it dies (N148-A), except by "Limpa Tudo" (N160-A). The blast hurts the
## players and the other zombies around, unless a wall is between (N149-A, N150-A, N158-A);
## one more of its kind killed by it bursts on the next frame (N159-A). Two messages tell
## every PC: the belly swells, and it burst.

const BELLY := preload("res://game/zombie/belly.gdshader")
const SOUND := preload("res://assets/sounds/burst.ogg")
const WALL_MASK := 1  # physics layer 1 (world), where the closed doors are too
const SOUND_RANGE := 40.0  # m
const BELLY_BONE := "Hips"
const BELLY_PLACE := Vector3(0.0, 0.0, 20.0)  # cm, the middle of the belly from that bone

var _zombie: Zombie
var _skeleton: Skeleton3D
var _belly_bone := -1
var _belly := ShaderMaterial.new()
var _fuse_left := -1.0  # server only: s until it bursts; below 0, not lit
var _defused := false  # server only: burst already, or never will
var _swell_time := -1.0  # s since the belly began to swell; below 0, it did not


## Paints the body with the belly that glows and swells.
func build(zombie: Zombie, skeleton: Skeleton3D) -> void:
	_zombie = zombie
	_skeleton = skeleton
	_belly_bone = skeleton.find_bone(BELLY_BONE)
	_belly.shader = BELLY
	for mesh: MeshInstance3D in skeleton.find_children("*", "MeshInstance3D", true, false):
		var original := mesh.mesh.surface_get_material(0) as BaseMaterial3D
		_belly.set_shader_parameter("picture", original.albedo_texture)
		mesh.material_override = _belly
	set_process(false)


## Server only: it reached its target, and starts to swell. Once lit, it does not go out.
func light() -> void:
	if is_lit():
		return
	_fuse_left = BlastRules.FUSE_TIME
	_swell.rpc()


## Server only: true from the moment it reached its target.
func is_lit() -> bool:
	return _fuse_left >= 0.0


## Server only: [param delta] s less of the fuse. True when it ends.
func burn(delta: float) -> bool:
	_fuse_left = maxf(0.0, _fuse_left - delta)
	return _fuse_left <= 0.0


## Server only: this one just falls when it dies (N160-A).
func defuse() -> void:
	_defused = true


## Server only, with the zombie dead: bursts, once.
func burst() -> void:
	if _defused:
		return
	_defused = true
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		var amount := _damage_to(player)
		if amount > 0:
			player.health.take_damage(amount)
	for other: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
		var amount := _damage_to(other)
		if amount > 0 and other != _zombie:
			other.take_damage(amount)  # nobody earns for it (N150-A)
	for barrier: Barrier in get_tree().get_nodes_in_group(Barrier.GROUP):
		# A little before it, or it would be the wall in between.
		var near := barrier.nearest(_zombie.global_position)
		var amount := _damage_at(near.lerp(_zombie.global_position, 0.1)) if barrier.is_up() else 0
		if amount > 0:
			barrier.take_damage(amount)  # as much as to a player (N323-A)
	_burst.rpc()


## Only from the start of the swelling on. A dead one that did not burst stops growing, and the
## belly goes along with the fall. It also stops during the photo, as the fuse does (N187-A).
func _process(delta: float) -> void:
	if not _zombie.dead and not _zombie.is_still():
		_swell_time += delta
	_belly.set_shader_parameter("swelling", BlastRules.swelling(_swell_time))
	var middle := _skeleton.get_bone_global_pose(_belly_bone) * BELLY_PLACE
	_belly.set_shader_parameter("middle", middle)


func _damage_to(body: Node3D) -> int:
	return _damage_at(body.global_position)


## How much the blast takes at [param place], on the floor: nothing behind a wall (N158-A).
func _damage_at(place: Vector3) -> int:
	var feet := _zombie.global_position
	var amount := BlastRules.damage(feet.distance_to(place))
	if amount == 0:
		return 0
	var lift := Vector3.UP * BlastRules.HEIGHT
	var query := PhysicsRayQueryParameters3D.create(feet + lift, place + lift, WALL_MASK)
	var blocked := not get_world_3d().direct_space_state.intersect_ray(query).is_empty()
	return 0 if blocked else amount


@rpc("authority", "call_local", "reliable")
func _swell() -> void:
	_swell_time = 0.0
	set_process(true)
	_zombie.growl()


@rpc("authority", "call_local", "reliable")
func _burst() -> void:
	set_process(false)
	_zombie.vanish()
	if Network.dedicated:
		return  # nobody sees this screen
	var cloud := BurstCloud.new()
	add_child(cloud)
	cloud.position.y = BlastRules.HEIGHT
	var sound := AudioStreamPlayer3D.new()
	sound.stream = SOUND
	sound.bus = &"Effects"
	sound.max_distance = SOUND_RANGE
	sound.unit_size = Zombie.SOUND_UNIT_SIZE
	add_child(sound)
	sound.position.y = BlastRules.HEIGHT
	sound.play()
