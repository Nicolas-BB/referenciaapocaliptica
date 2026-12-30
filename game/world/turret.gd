class_name Turret
extends Node3D
## The turret the Dev puts on the floor (RF-80, E25-A): it turns to the nearest zombie it sees and
## shoots, for 15 s (N326-A, N327-A). Each player has only one, inside the [Builder], hidden until
## it goes up (N330-A). It has no body: the zombies walk past it and never hit it (N328-A), and it
## never closes a passage.
## The server decides everything: who it aims at, the shots and their damage, which goes through
## the [Gun] of the player, for the money and the power-ups. Its Synchronizer sends where it is,
## where it looks and its last seconds to every PC, the ones that join later included.

const SHOT_SOUND := preload("res://assets/sounds/smg_shot.ogg")
const OPEN_SOUND := preload("res://assets/sounds/rifle_reload.ogg")
const FOLD_SOUND := preload("res://assets/sounds/reload.ogg")
const SHOT_PITCH := 1.35  # higher and softer than the gun it comes from (X294-A)
const SHOT_VOLUME := -7.0  # dB
const FLASH_TIME := 0.05  # s
const FOLLOW := 18.0  # per second: how fast the model takes the aim that arrives
const SEARCH_TURN := 0.6  # rad to each side, with nobody to shoot
const SEARCH_SPEED := 1.3  # rad/s of that swing

## Where it is, on the floor. Set by the server only, like the ones below.
var spot := Vector3.ZERO:
	set(value):
		spot = value
		if is_node_ready():
			global_position = spot
## Where it looks: up or down, and to the side, in radians.
var aim := Vector2.ZERO
## True with a zombie to shoot.
var busy := false
## True in its last seconds, with the red light (X293-A).
var ending := false
var up := false:
	set = _set_up

var _time_left := 0.0  # server only
var _shot_wait := 0.0  # server only: s until the next shot
var _look_wait := 0.0  # server only: s until it looks for the nearest one again
var _target: Node3D = null  # server only: a Zombie or a ShotTarget
var _open := 0.0  # 0 folded, 1 open. Each PC moves its own
var _flash_left := 0.0
var _search := 0.0
var _shown := Vector2.ZERO  # the aim on the screen

@onready var _player: Player = get_parent().get_parent()
@onready var _model: TurretModel = $Model
@onready var _shots: AudioStreamPlayer3D = $Shots
@onready var _noise: AudioStreamPlayer3D = $Noise


func _ready() -> void:
	_shots.stream = SHOT_SOUND
	_shots.pitch_scale = SHOT_PITCH
	_shots.volume_db = SHOT_VOLUME
	_shots.max_distance = SoundRules.PLAYER_RANGE
	_noise.max_distance = WorldSoundRules.RANGE
	_noise.unit_size = WorldSoundRules.UNIT_SIZE
	global_position = spot
	_open = 1.0 if up else 0.0  # already there when this PC joined
	_model.visible = up
	_shown = aim


## Server only.
func raise(place: Vector3, turn: float) -> void:
	_time_left = TurretRules.TIME
	_shot_wait = TurretRules.OPEN_TIME
	_look_wait = 0.0
	_target = null
	busy = false
	ending = false
	aim = Vector2(0.0, wrapf(turn, -PI, PI))
	spot = place
	up = true


## Server only: it folds and is gone.
func clear() -> void:
	up = false
	busy = false
	_target = null


func _physics_process(delta: float) -> void:
	if not up or not multiplayer.is_server():
		return
	_time_left -= delta
	ending = _time_left <= TurretRules.WARN_TIME
	if _time_left <= 0.0 or _is_run_over():
		clear()
		return
	_shot_wait = maxf(-delta, _shot_wait - delta)  # what is under 0 counts for the next shot
	_look_wait -= delta
	if _look_wait <= 0.0 or not _has_target():
		_look_wait = TurretRules.LOOK_TIME
		_target = _nearest()
	busy = _target != null
	if not busy:
		return
	var point: Variant = _seen_point(_target)
	if point == null:
		_look_wait = 0.0  # it went behind something
		return
	var way: Vector3 = _eye().direction_to(point)
	var wanted := TurretRules.aim_along(way)
	aim = TurretRules.turned(aim, wanted, delta)
	if _shot_wait <= 0.0 and TurretRules.is_aimed(aim, wanted):
		_shot_wait += 1.0 / TurretRules.SHOTS_PER_SECOND
		_shoot(way)


func _process(delta: float) -> void:
	var goal := 1.0 if up else 0.0
	_open = move_toward(_open, goal, delta / TurretRules.OPEN_TIME)
	_model.visible = _open > 0.0
	if not _model.visible:
		return
	_flash_left -= delta
	_search = _search + delta if up and not busy else 0.0
	var wanted := aim + Vector2(0.0, sin(_search * SEARCH_SPEED) * SEARCH_TURN)
	var share := 1.0 - exp(-FOLLOW * delta)
	_shown = Vector2(lerpf(_shown.x, wanted.x, share), lerp_angle(_shown.y, wanted.y, share))
	_model.show_open(_open)
	_model.look(_shown)
	_model.show_ending(ending)
	_model.show_flash(_flash_left > 0.0 and Options.flashing)  # X287-A


## Server only: one shot along [param way]. What it finds first takes it, as a bullet of a player,
## with no bonus on the head; only a kill pays (N329-A).
func _shoot(way: Vector3) -> void:
	_show_shot.rpc(_eye(), way)
	var space := get_world_3d().direct_space_state
	for hit in ShotLine.trace(space, _eye(), way):
		var other := ShotTarget.hit_by(hit.collider)
		if other != null:
			_player.gun.hit_target(other, TurretRules.DAMAGE)
		var zombie := Zombie.hit_by(hit.collider)
		if zombie == null or not zombie.is_alive():
			continue
		var part := zombie.part_hit(hit.collider, _eye(), hit.position + way)
		zombie.flinch.rpc([part], Vector3(way.x, 0.0, way.z).normalized())
		_player.gun.hit(zombie, TurretRules.DAMAGE, false, true)


## From the server to every PC.
@rpc("authority", "call_local", "unreliable")
func _show_shot(eye: Vector3, way: Vector3) -> void:
	if Network.dedicated:
		return  # nobody sees this screen
	_flash_left = FLASH_TIME
	_shots.play()
	_model.kick()
	var bullets := get_tree().get_first_node_in_group(Bullets.GROUP) as Bullets
	if bullets != null:
		bullets.throw(_model.mouth(), eye, PackedVector3Array([way]))


## Server only: the nearest living zombie it sees, or what else a gun may hurt (RF-35), or null.
func _nearest() -> Node3D:
	var foes: Array[Node3D] = []
	foes.append_array(get_tree().get_nodes_in_group(Zombie.GROUP).filter(_is_foe))
	foes.append_array(ShotTarget.all_open(get_tree()))
	var points: Array[Vector3] = []
	for foe in foes:
		points.append(_aim_point(foe, TurretRules.AIM_POINTS[0]))
	for index in TurretRules.nearest_first(_eye(), points):
		if _seen_point(foes[index]) != null:
			return foes[index]
	return null


## True for a living zombie, and for an open [ShotTarget].
static func _is_foe(node: Node3D) -> bool:
	if node is Zombie:
		return (node as Zombie).is_alive()
	return node is ShotTarget and (node as ShotTarget).open


## Server only: true while it may go on shooting at its target, which may be gone from the match.
func _has_target() -> bool:
	return is_instance_valid(_target) and _is_foe(_target)


## The point of [param foe] that a shot reaches, with no wall on the way, or null. Another foe in
## front of it will do.
func _seen_point(foe: Node3D) -> Variant:
	var space := get_world_3d().direct_space_state
	for height in TurretRules.AIM_POINTS:
		var point := _aim_point(foe, height)
		for hit in ShotLine.trace(space, _eye(), _eye().direction_to(point)):
			var first: Node3D = Zombie.hit_by(hit.collider)
			if first == null:
				first = ShotTarget.hit_by(hit.collider)
			if first != null and _is_foe(first):
				return point
	return null


## [param height] is the one of a standing zombie; a dog is lower.
func _aim_point(foe: Node3D, height: float) -> Vector3:
	var tall := 1.0
	if foe is Zombie:
		tall = ZombieKinds.tall((foe as Zombie).kind)
	elif foe is ShotTarget:
		tall = (foe as ShotTarget).tall / Movement.STAND_HEIGHT
	return foe.global_position + Vector3.UP * height * tall


func _eye() -> Vector3:
	return spot + Vector3.UP * TurretRules.AIM_HEIGHT


## Server only: the bus goes through it.
func _is_run_over() -> bool:
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	if bus == null or not bus.trip.is_moving():
		return false
	return BusRules.runs_over(bus.to_local(spot), BusRules.SPEED)


## On every PC, when the server changes the value.
func _set_up(value: bool) -> void:
	var changed := value != up
	up = value
	if not changed or not is_node_ready():
		return
	_noise.stream = OPEN_SOUND if up else FOLD_SOUND
	_noise.play()
	if up:
		_open = 0.0
		_shown = aim
