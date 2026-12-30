class_name Megaphone
extends Node
## The voice of the Deploy (PES-30): the first word while it charges, and then the scream, which
## hurts every zombie of the cone at each [constant DeployRules.TICK] s (N173-A to N177-A).
## On the PC of the owner: the clock, the ring of the charge (H43-A), her own voice and the hit
## mark. At each hit of the scream it says "I scream from here, this way", and the server finds
## the zombies, applies the damage and pays, as on a shot (L10-A, L12-A).
## The others hear her voice and see its waves from the gun in the hand of her body (HeldGun).

## The first word, the light one, and the scream, recorded by the team (X285-A). There is no
## recording of the strong word, so its switch stays hidden in the options (X289-Ok).
const WORD := preload("res://assets/sounds/deploy_word.ogg")
const SCREAM := preload("res://assets/sounds/deploy_scream.ogg")

var voice := DeployRules.Voice.NONE

var _time := 0.0  # s since the voice changed
var _pace := 1.0  # times faster it goes, since the voice changed
var _ticks := 0  # hits this scream gave
var _paid := {}  # server only: the ids of the zombies this scream already paid for (G40-A)

@onready var _gun: Gun = get_parent()
@onready var _camera: Camera3D = _gun.get_parent()
@onready var _player: Player = _camera.get_parent()
@onready var _ring: ChargeRing = $"../Hud/ChargeRing"
@onready var _waves: ScreamWaves = $"../Model/Deploy/Waves"
@onready var _sound: AudioStreamPlayer = $Voice


## Plays [param what], charge or scream, on [param player], an [AudioStreamPlayer] or its 3D
## version. The word always plays while it charges (X289-Ok).
static func play_voice(player: Node, what: DeployRules.Voice) -> void:
	player.stream = SCREAM if what == DeployRules.Voice.SCREAM else WORD
	player.pitch_scale = pace_of(what, player.get_tree())
	player.play()


## How many times faster [param what] goes: the coffee speeds up the word of the charge, but not
## the scream (N191-A).
static func pace_of(what: DeployRules.Voice, tree: SceneTree) -> float:
	return PowerUpRules.pace(what == DeployRules.Voice.CHARGE and PowerUps.coffee_on(tree))


## Owner: true while it charges or screams.
func is_on() -> bool:
	return voice != DeployRules.Voice.NONE


## Owner: starts to charge.
func charge() -> void:
	_say(DeployRules.Voice.CHARGE)


## Owner: cancels the charge, with no ammo spent (N162-A), or cuts the scream (N177-A).
func stop() -> void:
	if not is_on():
		return
	_end()
	_sound.stop()
	_waves.stop()
	_player.hand.report_voice(DeployRules.Voice.NONE)


## Owner: [param delta] s more. True once, when the scream starts: a shot is spent. Letting go
## or opening the menu cancels the charge, but not the scream (N176-A).
func advance(delta: float, holding: bool, can_act: bool) -> bool:
	_time += delta * _pace
	if voice == DeployRules.Voice.CHARGE:
		_ring.progress = DeployRules.progress(_time)
		if not DeployRules.keeps_charging(holding, can_act):
			stop()
		elif _time >= DeployRules.CHARGE_TIME:
			_say(DeployRules.Voice.SCREAM)
			_waves.start(DeployRules.SCREAM_TIME)
			return true
	elif voice == DeployRules.Voice.SCREAM:
		if _ticks < DeployRules.ticks_by(_time):
			_hurt(_ticks)
			_ticks += 1
		if _time >= DeployRules.SCREAM_TIME:
			_end()  # the others count the same time: nothing to tell them
	return false


func _say(what: DeployRules.Voice) -> void:
	voice = what
	_time = 0.0
	_ticks = 0
	_ring.progress = 0.0
	_pace = pace_of(what, get_tree())
	play_voice(_sound, what)
	_player.hand.report_voice(what)


func _end() -> void:
	voice = DeployRules.Voice.NONE
	_ring.progress = 0.0


## Owner: one hit of the scream, where she looks now (N174-A). The hit mark shows right away.
func _hurt(tick: int) -> void:
	var origin := _camera.global_position
	var forward := -_camera.global_basis.z
	var others := _others_in_cone(origin, forward)
	if not others.is_empty() or not _zombies_in_cone(origin, forward).is_empty():
		_gun.show_hit_mark(false)  # always white: no bonus on the head (N175-A)
	if multiplayer.is_server():
		_apply(origin, forward, tick)
	else:
		_report_hurt.rpc_id(1, origin, forward, tick)


## Sent by the PC of the player to the server: "I scream from here, this way", and which hit of
## the scream it is. The server checks that it came from the owner of this player (L12-A) and
## that she has the Deploy (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _report_hurt(origin: Vector3, forward: Vector3, tick: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	if _gun.version_of(WeaponRules.Weapon.DEPLOY) < 0 or tick < 0 or tick >= DeployRules.ticks():
		return
	if origin.is_finite() and forward.is_finite() and not forward.is_zero_approx():
		_apply(origin, forward.normalized(), tick)


## Server only: every zombie of the cone takes the damage of one hit and its body swings. Each
## one pays for being hit once in the whole scream, and for the kill (G40-A).
func _apply(origin: Vector3, forward: Vector3, tick: int) -> void:
	if tick == 0:
		_paid.clear()
	var damage := WeaponRules.damage(false, _gun.version_of(WeaponRules.Weapon.DEPLOY))
	for zombie in _zombies_in_cone(origin, forward):
		if not zombie.is_alive():
			continue  # one that burst in this same hit took it
		zombie.flinch.rpc([FlinchRules.Part.BODY], forward)
		var id := zombie.get_instance_id()
		_gun.hit(zombie, damage, false, id in _paid)
		_paid[id] = true
	for other in _others_in_cone(origin, forward):
		_gun.hit_target(other, damage)


## The living zombies inside the cone, with no wall of the map in the way.
func _zombies_in_cone(origin: Vector3, forward: Vector3) -> Array[Zombie]:
	var found: Array[Zombie] = []
	for zombie: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
		if zombie.dead:  # every PC knows it; the health, only the server
			continue
		if _reaches(origin, forward, zombie.global_position, ZombieKinds.tall(zombie.kind)):
			found.append(zombie)
	return found


## The same, for what is not a zombie (RF-35).
func _others_in_cone(origin: Vector3, forward: Vector3) -> Array[ShotTarget]:
	return ShotTarget.all_open(get_tree()).filter(
		func(other: ShotTarget) -> bool:
			return _reaches(
				origin, forward, other.global_position, other.tall / Movement.STAND_HEIGHT
			)
	)


func _reaches(origin: Vector3, forward: Vector3, feet: Vector3, tall: float) -> bool:
	var point := DeployRules.aimed_point(origin, forward, feet, tall)
	if not DeployRules.reaches(origin, forward, point):
		return false
	var query := PhysicsRayQueryParameters3D.create(origin, point, Gun.WALL_MASK)
	return _gun.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
