class_name Fabiano
extends CharacterBody3D
## Fabiano in the flesh (RF-35): he walks to the closest player and, now and then, does one of the
## moves of the phase, by the [FabianoRules]. The [BossFight] around him has his health and his
## shield. He faces +Z, and nothing of this node collides with the players: only his [ShotTarget].
## On the server: where he goes, the moves and who they hurt. The Synchronizer of the fight sends
## his place, his turn, his state and his slaps to every PC, which draws the pose, the warnings on
## the ground and the sounds.

const ROAR := preload("res://assets/sounds/fabiano_rise.ogg")
const GROWL := preload("res://assets/sounds/fabiano_charge.ogg")
const SPARK := preload("res://assets/sounds/keepsake_put.ogg")
const CRASH := preload("res://assets/sounds/fabiano_crash.ogg")
const SWING := preload("res://assets/sounds/fabiano_swing.ogg")
const FALL := preload("res://assets/sounds/fabiano_death.ogg")
const FOLLOW := 16.0  # per second: how fast the other PCs take the place that arrives
const TURN_SPEED := 6.0  # per second, walking and getting ready
const MARGIN := 1.0  # m from the fence, for the circles drawn at random

## Set by the server only, like the ones below. In the space of the fight.
var place := Vector3.ZERO
var turn := 0.0
var slaps := 0:
	set = _set_slaps
var state := FabianoRules.State.OFF:
	set = _set_state

var _photo_left := 0.0  # s the photo still holds him, on every PC
var _had_photo := false
var _left := 0.0  # server only, like all below: s left of the state, or to the next move
var _last_move := -1
var _slap_wait := 0.0
var _to_throw := 0
var _way := Vector3.ZERO  # of the charge, on the map
var _run_over: Array[Player] = []  # each one is hurt once in a charge
var _coming: Array[Dictionary] = []  # what is about to hurt: where, in how long, how much

@onready var target: ShotTarget = $Target
@onready var _fight: BossFight = get_parent()
@onready var _agent: NavigationAgent3D = $Agent
@onready var _flesh: FabianoFlesh = $Flesh
@onready var _head: Area3D = $Target/Head
@onready var _shield: ElectricRing = $Shield
@onready var _voice: AudioStreamPlayer3D = $Voice


func _ready() -> void:
	_shield.build(0.95)
	_voice.max_distance = 45.0
	_voice.unit_size = 10.0
	_show_state()


## Server only: he appears in the middle.
func begin() -> void:
	position = Vector3.ZERO
	velocity = Vector3.ZERO
	place = Vector3.ZERO
	turn = 0.0
	_last_move = -1
	rise()


## Server only: a new phase. What he had already thrown is gone.
func rise() -> void:
	_coming.clear()
	_left = FabianoRules.RISE_TIME
	state = FabianoRules.State.RISE


## Server only: defeated.
func fall() -> void:
	_coming.clear()
	state = FabianoRules.State.DEAD


## Server only: out of the match.
func stop() -> void:
	_coming.clear()
	state = FabianoRules.State.OFF


## On every PC.
func show_shield(on: bool) -> void:
	_shield.lit = on and not Network.dedicated


func is_fighting() -> bool:
	return state != FabianoRules.State.OFF and state != FabianoRules.State.DEAD


func _physics_process(delta: float) -> void:
	_follow_photo(delta)
	if not multiplayer.is_server() or not is_fighting():
		return
	_hurt_with_what_comes(delta)  # the photo does not hold what already left him
	if _photo_left > 0.0:
		return
	_left -= delta
	match state:
		FabianoRules.State.WALK:
			_walk(delta)
		FabianoRules.State.READY:
			_get_ready(delta)
		FabianoRules.State.CHARGE:
			_charge()
		FabianoRules.State.THROW:
			_throw(delta)
		_:  # RISE, DIZZY and SHOCK: only the time
			if _left <= 0.0:
				_start_walking()
	place = position
	turn = rotation.y


## The photo stops him for less than the zombies (N311-A).
func _follow_photo(delta: float) -> void:
	_photo_left = maxf(0.0, _photo_left - delta)
	var photo := PowerUps.photo_on(get_tree())
	if photo and not _had_photo:
		_photo_left = FabianoRules.PHOTO_TIME
	_had_photo = photo


func _start_walking() -> void:
	_left = FabianoRules.GAP[_fight.phase]
	_slap_wait = FabianoRules.SLAP_WARNING
	state = FabianoRules.State.WALK


func _walk(delta: float) -> void:
	var prey := _closest()
	if prey == null:
		return
	if _left <= 0.0:
		_start_move()
		return
	var to_prey := _flat(prey.global_position - global_position)
	var goal := prey.global_position
	var way := Vector3.ZERO
	if to_prey.length() > FabianoRules.STOP:
		_agent.target_position = goal
		way = _flat(_agent.get_next_path_position() - global_position).normalized()
	_face(way if not way.is_zero_approx() else to_prey, delta)
	var ahead := global_position + to_prey.normalized() * FabianoRules.SLAP_REACH
	var barrier := Barrier.between(get_tree(), global_position, ahead)
	if barrier != null:
		way = Vector3.ZERO
	_move(way * FabianoRules.SPEED[_fight.phase])
	_slap(prey, barrier, delta)


## The players close to him, or the [Barrier] in his way, take a slap now and then (N360-A).
func _slap(prey: Player, barrier: Barrier, delta: float) -> void:
	var feet := prey.global_position
	var near := FabianoRules.is_near(global_position, feet, FabianoRules.SLAP_REACH)
	if barrier == null and not near:
		_slap_wait = maxf(_slap_wait - delta, FabianoRules.SLAP_WARNING)
		return
	_slap_wait -= delta
	if _slap_wait > 0.0:
		return
	_slap_wait = FabianoRules.SLAP_GAP
	slaps += 1
	if barrier != null:
		barrier.take_damage(FabianoRules.SLAP_DAMAGE)
	else:
		prey.health.take_damage(FabianoRules.SLAP_DAMAGE)


func _start_move() -> void:
	var move := FabianoRules.next_move(_fight.phase, _last_move, randf())
	_last_move = move
	match move:
		FabianoRules.Move.CHARGE:
			_left = FabianoRules.READY_TIME
			state = FabianoRules.State.READY
		FabianoRules.Move.THROW:
			_left = FabianoRules.THROW_TIME
			_to_throw = FabianoRules.throws(_fight.phase)
			state = FabianoRules.State.THROW
		FabianoRules.Move.SHOCK:
			_left = FabianoRules.SHOCK_TIME
			state = FabianoRules.State.SHOCK
			_light_the_ground()


## He turns to his prey until the last instant, and then runs straight, whoever is there (N361-A).
func _get_ready(delta: float) -> void:
	var prey := _closest()
	if prey != null and _left > FabianoRules.LOCKED:
		_face(_flat(prey.global_position - global_position), delta * 2.0)
	if _left > 0.0:
		return
	_way = global_basis.z
	_run_over.clear()
	_left = FabianoRules.CHARGE_TIME
	state = FabianoRules.State.CHARGE


func _charge() -> void:
	var ahead := global_position + _way * FabianoRules.CHARGE_REACH
	var barrier := Barrier.between(get_tree(), global_position, ahead)
	if barrier != null:
		barrier.take_damage(barrier.life)  # it does not stop him
	_move(_way * FabianoRules.CHARGE_SPEED)
	for player in _fight.standing():
		if player in _run_over:
			continue
		var feet := player.global_position
		if FabianoRules.is_near(global_position, feet, FabianoRules.CHARGE_REACH):
			_run_over.append(player)
			player.health.take_damage(FabianoRules.CHARGE_DAMAGE)
	for index in get_slide_collision_count():
		if FabianoRules.crashes(_way, get_slide_collision(index).get_normal()):
			_left = FabianoRules.DIZZY_TIME
			state = FabianoRules.State.DIZZY
			return
	if _left <= 0.0:
		_start_walking()


## Each one goes to where the closest player, or another one drawn, is right now (N362-A).
func _throw(delta: float) -> void:
	var prey := _closest()
	if prey != null:
		_face(_flat(prey.global_position - global_position), delta)
	if _left > 0.0:
		return
	if _to_throw == 0:
		_start_walking()
		return
	var people := _fight.standing()
	if not people.is_empty():
		var at: Vector3 = people.pick_random().global_position
		var seconds := FabianoRules.flight(global_position.distance_to(at))
		_send(at, seconds, FabianoRules.THROW_RADIUS, FabianoRules.THROW_DAMAGE, true)
	_to_throw -= 1
	_left = FabianoRules.THROW_GAP


## A circle under each player, and some more (N363-A). Two of them in one place hurt only once.
func _light_the_ground() -> void:
	var hurt: Array[Player] = []
	var spots: Array[Vector3] = []
	for player in _fight.standing():
		spots.append(player.global_position)
	for index in FabianoRules.SHOCK_MORE:
		var out := Vector3.BACK.rotated(Vector3.UP, randf() * TAU)
		var away := sqrt(randf()) * (_fight.radius - MARGIN)
		spots.append(_fight.to_global(out * away))
	for spot in spots:
		var warning := FabianoRules.SHOCK_WARNING
		_send(spot, warning, FabianoRules.SHOCK_RADIUS, FabianoRules.SHOCK_DAMAGE, false, hurt)


## [param hurt] has the ones already hurt by the same move, who take no more of it.
func _send(
	at: Vector3, seconds: float, radius: float, damage: int, thrown: bool, hurt: Array[Player] = []
) -> void:
	at.y = _fight.global_position.y
	_coming.append({"at": at, "left": seconds, "radius": radius, "damage": damage, "hurt": hurt})
	_warn.rpc(at, seconds, radius, thrown)


func _hurt_with_what_comes(delta: float) -> void:
	for danger: Dictionary in _coming.duplicate():
		danger.left -= delta
		if danger.left > 0.0:
			continue
		_coming.erase(danger)
		for player in _fight.standing():
			if player in danger.hurt:
				continue
			if FabianoRules.is_hit(danger.at, player.global_position, danger.radius):
				danger.hurt.append(player)
				player.health.take_damage(danger.damage)


## On every PC: a circle on the ground, and what falls or bursts there [param seconds] later.
@rpc("authority", "call_local", "reliable")
func _warn(at: Vector3, seconds: float, radius: float, thrown: bool) -> void:
	if Network.dedicated:
		return
	var spot := DangerSpot.new()
	_fight.add_child(spot)
	spot.start(at, seconds, radius, _flesh.hands() if thrown else Vector3.INF)
	if thrown:
		_flesh.throw_it(FabianoRules.throws(_fight.phase))
		_say(SWING, 0.8)


func _closest() -> Player:
	var best: Player = null
	for player in _fight.standing():
		if (
			best == null
			or (
				global_position.distance_squared_to(player.global_position)
				< global_position.distance_squared_to(best.global_position)
			)
		):
			best = player
	return best


func _move(wanted: Vector3) -> void:
	velocity.x = wanted.x
	velocity.z = wanted.z
	var fall_speed := Movement.GRAVITY * get_physics_process_delta_time()
	velocity.y = 0.0 if is_on_floor() else velocity.y - fall_speed
	move_and_slide()


func _face(way: Vector3, delta: float) -> void:
	if not way.is_zero_approx():
		var share := 1.0 - exp(-TURN_SPEED * delta)
		rotation.y = lerp_angle(rotation.y, atan2(way.x, way.z), share)


static func _flat(way: Vector3) -> Vector3:
	return Vector3(way.x, 0.0, way.z)


func _process(delta: float) -> void:
	if state == FabianoRules.State.OFF:
		return
	if not multiplayer.is_server():
		var share := 1.0 - exp(-FOLLOW * delta)
		position = position.lerp(place, share)
		rotation.y = lerp_angle(rotation.y, turn, share)
	_flesh.work(delta, global_position, _photo_left > 0.0)
	_head.global_position = _flesh.head()


func _set_slaps(value: int) -> void:
	var hit := value > slaps
	slaps = value
	if hit and is_node_ready():
		_flesh.slap()
		_say(SWING, 1.2)


func _set_state(value: FabianoRules.State) -> void:
	if value == state:
		return
	var appears := state == FabianoRules.State.OFF
	state = value
	if not is_node_ready():
		return
	if appears:
		position = place
		rotation.y = turn
	_show_state()


func _show_state() -> void:
	visible = state != FabianoRules.State.OFF
	target.set_solid(is_fighting())
	_flesh.state = state
	_fight.show_targets()
	match state:
		FabianoRules.State.RISE:
			_say(ROAR, 1.0)
		FabianoRules.State.READY:
			_say(GROWL, 1.0)
		FabianoRules.State.SHOCK:
			_say(SPARK, 0.9)
		FabianoRules.State.DIZZY:
			_say(CRASH, 0.8)
		FabianoRules.State.DEAD:
			_say(FALL, 1.0)


func _say(stream: AudioStream, pitch: float) -> void:
	if Network.dedicated:
		return
	_voice.stream = stream
	_voice.pitch_scale = pitch
	_voice.play()
