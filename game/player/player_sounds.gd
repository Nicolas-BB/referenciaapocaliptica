class_name PlayerSounds
extends Node3D
## The sounds of a player (PES-60, part 2), played on every PC from what already reaches it
## (L25-A): the hit (X154-A), the fall and the revive (X155-A), in 3D up to
## [constant SoundRules.PLAYER_RANGE] (N108-B); the steps, in 3D up to
## [constant SoundRules.STEP_RANGE], one every [constant SoundRules.STEP_DISTANCE] m walked on
## the floor and softer crouched (X157-A, N105-A, N106-A, N107-A); and, for the owner only, the
## heart while the health is low (X156-A, X159-A).
## A drink of the coffee machine sounds up to the range of the steps (RF-70). A medical kit sounds
## like the revive (RF-74).
## The owner hears her own sounds with no side (X154-A): the same nodes, with no panning.
## The steps come from how far she moved, as the animations do (L16-Ok): inside the bus, what
## counts is how she moves over its floor (K19-Ok).

const UNIT_SIZE := 10.0  # m: full volume up to here, like the shots of the colleagues
const STEP_UNIT_SIZE := 3.0  # m: the same for the steps, which are soft
const STEP_PITCH := 0.1  # each step is a bit higher or lower, up to this share
const STEP_SOFTER_DB := 3.0  # and a bit softer, up to this, so no two sound the same

var _player: Player
var _health: Health
var _is_mine := false
var _state := DownRules.State.STANDING  # the last state, to tell a fall from a revive
var _last_place := Vector3.ZERO  # on the map or, riding, inside the bus
var _was_riding := false
var _motion := Vector3.ZERO  # m/s seen by this PC, averaged
var _walked := 0.0  # m walked on the floor since the last step
var _foot := 0  # 0 or 1: the foot of the last step

@onready var _hit: AudioStreamPlayer3D = $Hit
@onready var _fall: AudioStreamPlayer3D = $Fall
@onready var _revive: AudioStreamPlayer3D = $Revive
@onready var _step: AudioStreamPlayer3D = $Step
@onready var _drink: AudioStreamPlayer3D = $Drink
@onready var _heart: AudioStreamPlayer = $Heartbeat


func _ready() -> void:
	_player = get_parent() as Player
	_health = _player.get_node("Health") as Health
	_is_mine = _player.get_multiplayer_authority() == multiplayer.get_unique_id()
	_state = _health.state
	for sound: AudioStreamPlayer3D in [_hit, _fall, _revive]:
		sound.max_distance = SoundRules.PLAYER_RANGE
		sound.unit_size = UNIT_SIZE
	for sound: AudioStreamPlayer3D in [_step, _drink]:
		sound.max_distance = SoundRules.STEP_RANGE
		sound.unit_size = STEP_UNIT_SIZE
	if _is_mine:
		for sound: AudioStreamPlayer3D in [_hit, _fall, _revive, _step, _drink]:
			sound.panning_strength = 0.0
	(_player.get_node("Coffees") as Coffees).drank.connect(_drink.play)
	(_player.get_node("Medkits") as Medkits).started.connect(_revive.play)
	_health.hurt.connect(_hit.play)
	_health.state_changed.connect(_on_state_changed)
	_last_place = _player.place


func _process(delta: float) -> void:
	if _is_mine:
		_beat_heart()
	_walk(delta)


## How far she is into a pair of steps, from 0 to 2; 0 and 1 are the moments a step sounds.
## The camera sways with it (N113-A).
func stride() -> float:
	return _foot + _walked / SoundRules.STEP_DISTANCE


func _on_state_changed() -> void:
	var state := _health.state
	if SoundRules.fell(_state, state):
		_fall.play()
	elif SoundRules.revived(_state, state):
		_revive.play()
	_state = state


func _beat_heart() -> void:
	var beats := SoundRules.heart_beats(_health.health, _health.state)
	if beats and not _heart.playing:
		_heart.play()
	elif not beats and _heart.playing:
		_heart.stop()


## A step every [constant SoundRules.STEP_DISTANCE] m walked standing, on the floor.
func _walk(delta: float) -> void:
	var place := _player.place
	if _player.riding != _was_riding:
		_was_riding = _player.riding
		_last_place = place  # measured from somewhere else: not a real move
	var moved := _player.ground().basis * (place - _last_place)
	_last_place = place
	_motion = CharacterRules.average(_motion, moved / maxf(delta, 0.001), delta)
	var airborne := absf(_motion.y) > CharacterRules.AIR_SPEED
	var speed := Vector2(_motion.x, _motion.z).length()
	if (
		_health.state != DownRules.State.STANDING
		or not SoundRules.takes_steps(airborne, _player.crouched, speed)
	):
		return
	_walked = SoundRules.walked(_walked, Vector2(moved.x, moved.z).length())
	if _walked < SoundRules.STEP_DISTANCE:
		return
	_walked -= SoundRules.STEP_DISTANCE
	_foot = 1 - _foot
	_step.pitch_scale = 1.0 + randf_range(-STEP_PITCH, STEP_PITCH)
	_step.volume_db = SoundRules.step_db(_player.crouched) - randf() * STEP_SOFTER_DB
	_step.play()
