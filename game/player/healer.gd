class_name Healer
extends Node
## The skill of the Support, the healing beam (RF-80, E25-A): a tap on its key sticks it to the
## colleague by the crosshair, or to herself with none there (N317-A), and another tap lets go
## (K26-A). Like the Medkits, this node belongs to the server: it checks who is healed, heals, and
## says when it is over. Its Synchronizer sends "target_id" and "points" to every PC.
## While she heals, she only walks and jumps (N320-A). The knife and a switch of guns cut it, from
## the [Gun]. A colleague who is down is not healed: E still revives (N319-A).
## On the PC of the owner: the key, the device in front of the camera, the icon and what she sees
## over her colleagues ([AllyMarks]). On the others, the device and its beam are in the hand of her
## body ([HeldGun]).

const DEVICE_LOW := Vector3(0.22, -0.6, -0.4)  # of the camera: out of the screen
const DEVICE_HIGH := Vector3(0.22, -0.2, -0.4)
const SELF_HIGH := Vector3(0.1, -0.17, -0.42)  # turned to herself
const SELF_TURN := Vector3(0.35, 2.7, 0.0)  # rad

## Who she heals: the peer id of a player, her own too, or 0. Set by the server only.
var target_id := 0:
	set = _set_target_id
## How much health the beam gave so far, or the last one gave (H69-A). Set by the server only.
var points := 0

var _exact_points := 0.0  # server only: each step adds a fraction
var _last_id := 0  # who the beam healed last, for the number after it
var _gain_left := 0.0  # owner: s with the number on the screen
var _used := 0.0  # s of the beam going on. Each PC counts its own
var _wait_left := 0.0  # s until she may heal again. Each PC counts its own
var _blocked := 0.0  # server only: s with the beam out of reach
var _lift := 0.0  # owner: 0 with the device out of the screen, 1 with it up

@onready var _player: Player = get_parent()
@onready var _gun: Gun = $"../Camera3D/Gun"
@onready var _camera: Camera3D = $"../Camera3D"
@onready var _device: Node3D = $"../Camera3D/HealGun"
@onready var _beam: HealBeam = $"../Camera3D/HealGun/Beam"
@onready var _icon: SkillIcon = $Hud/Icon
@onready var _marks: AllyMarks = $Hud/Marks
@onready var _own_gain: Label = $Hud/OwnGain
@onready var _own_sound: AudioStreamPlayer = $OwnSound
@onready var _sound: AudioStreamPlayer3D = $Sound
@onready var _glow: CPUParticles3D = $Glow


## Runs after the player set itself and its children to its owner: this node, and its
## Synchronizer, go back to the server, like the Health node (L13-A).
func _enter_tree() -> void:
	set_multiplayer_authority(1)


func _ready() -> void:
	var healer := HealRules.has_beam(_player.character)
	($Hud as CanvasLayer).visible = healer and _is_mine()
	_marks.set_process(healer and _is_mine())
	_device.hide()
	set_physics_process(healer)
	set_process(healer)


## On every PC.
func is_healing() -> bool:
	return target_id != 0


## On every PC: true when the one she heals is herself.
func heals_herself() -> bool:
	return target_id == _player.name.to_int()


## On every PC: the colleague she heals, or null.
func colleague() -> Player:
	return null if heals_herself() or not is_healing() else Player.of_peer(get_tree(), target_id)


## Owner: how low the gun goes to leave room for the device, from 0 to 1.
func lift() -> float:
	return smoothstep(0.0, 1.0, _lift)


## Owner: the beam stops, by the key, the knife or a switch of guns.
func cut() -> void:
	if not is_healing():
		return
	if multiplayer.is_server():
		_stop()
	else:
		_request_stop.rpc_id(1)


## Server only: the start of a new match, ready to heal.
func reset() -> void:
	target_id = 0
	_rest.rpc(0.0)


func _physics_process(delta: float) -> void:
	if is_healing():
		_used += delta
		if multiplayer.is_server():
			_heal(delta)
	else:
		_wait_left = maxf(0.0, _wait_left - delta)
	if not _is_mine():
		return
	_lift = move_toward(_lift, 1.0 if is_healing() else 0.0, delta / HealRules.LIFT_TIME)
	_icon.visible = _player.health.is_standing()
	_icon.show_state(HealRules.shade(is_healing(), _used, _wait_left), is_healing())
	if Player.controls_enabled and Input.is_action_just_pressed("use_skill"):
		_tap()
	_show_marks(delta)


## Owner: the corners around the one the key heals, or is healing (H65-A), and the number, by the
## colleague or by her own health, until a moment after the beam (H69-A).
func _show_marks(delta: float) -> void:
	_gain_left = HealRules.GAIN_TIME if is_healing() else maxf(0.0, _gain_left - delta)
	var alpha := HealRules.gain_alpha(_gain_left)
	_marks.held = is_healing()
	_marks.marked = colleague() if is_healing() else _aimed()
	_marks.healed = Player.of_peer(get_tree(), _last_id)
	_marks.gain = points
	_marks.gain_alpha = alpha
	_own_gain.visible = _last_id == _player.name.to_int() and points > 0 and alpha > 0.0
	_own_gain.text = "+%d" % points
	_own_gain.modulate.a = alpha


## On every PC, each frame: the device and the beam of the owner, the glow and the sound.
func _process(_delta: float) -> void:
	var healed := _player if heals_herself() else colleague()
	_glow.emitting = healed != null and not healed.is_multiplayer_authority()
	if healed != null:
		_glow.global_position = healed.global_position
		_sound.global_position = chest_of(_player)
	if not _is_mine():
		return
	_device.visible = _lift > 0.0
	var to_self := heals_herself()
	_device.position = DEVICE_LOW.lerp(SELF_HIGH if to_self else DEVICE_HIGH, lift())
	_device.rotation = SELF_TURN if to_self else Vector3.ZERO
	var other := colleague()
	if other != null:
		_beam.reach(chest_of(other), -_camera.global_basis.z)
	else:
		_beam.turn_off()


## Where the beam goes on the body of [param player], on this PC.
static func chest_of(player: Player) -> Vector3:
	return HealRules.chest(player.global_position, player.crouched)


## Owner.
func _tap() -> void:
	if is_healing():
		cut()
		return
	if not _is_ready():
		return
	var other := _aimed()
	var id := (_player if other == null else other).name.to_int()
	if multiplayer.is_server():
		_start(id)
	else:
		_request_start.rpc_id(1, id)


## Owner: true when the key would start the beam.
func _is_ready() -> bool:
	return _can_start() and not _gun.megaphone.is_on()


## Owner: the colleague by the crosshair the key would heal, or null.
func _aimed() -> Player:
	if not _is_ready():
		return null
	var others: Array[Player] = []
	var chests: Array[Vector3] = []
	for other: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if other != _player and _reaches(other):
			others.append(other)
			chests.append(chest_of(other))
	var index := HealRules.pick(_camera.global_position, -_camera.global_basis.z, chests)
	return others[index] if index >= 0 else null


func _can_start() -> bool:
	var health := _player.health
	var free := health.is_standing() and not health.frozen and not _player.has_hands_busy()
	return free and _wait_left <= 0.0 and HealRules.has_beam(_player.character)


## True when the beam gets [param other]: standing, near enough and with no wall in between.
func _reaches(other: Player, slack := 0.0) -> bool:
	var from := chest_of(_player)
	var to := chest_of(other)
	if not other.health.is_standing() or not HealRules.in_range(from, to, slack):
		return false
	var query := PhysicsRayQueryParameters3D.create(from, to, Gun.WALL_MASK)
	return _player.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Server only: [param delta] s more of the beam.
func _heal(delta: float) -> void:
	var myself := heals_herself()
	var healed := _player if myself else colleague()
	var over := _used >= HealRules.TIME or healed == null or _player.health.frozen
	if over or not _player.health.is_standing() or not healed.health.is_standing():
		_stop()
		return
	if not myself and not _reaches(healed, HealRules.RANGE_SLACK):
		_blocked += delta
		if _blocked > HealRules.BLOCKED_TIME:
			_stop()
		return
	_blocked = 0.0
	_exact_points += healed.health.mend(HealRules.rate(myself) * delta)
	points = int(_exact_points)  # whole points only, like the health
	if myself and healed.health.is_full():
		_stop()


## Sent by the PC of the player to the server: "I want to heal this player".
@rpc("any_peer", "call_remote", "reliable")
func _request_start(id: int) -> void:
	if _from_owner():
		_start(id)


## Server only. On herself, only when she is hurt.
func _start(id: int) -> void:
	var healed := Player.of_peer(get_tree(), id)
	if healed == null or not _can_start():
		return
	var myself := healed == _player
	if healed.health.is_full() if myself else not _reaches(healed, HealRules.RANGE_SLACK):
		return
	_blocked = 0.0
	_exact_points = 0.0
	points = 0
	target_id = id


## Sent by the PC of the player to the server: "I let go".
@rpc("any_peer", "call_remote", "reliable")
func _request_stop() -> void:
	if _from_owner() and is_healing():
		_stop()


## Server only.
func _stop() -> void:
	_rest.rpc(HealRules.wait_after(_used))
	target_id = 0


## On every PC: she waits [param seconds] until the next one.
@rpc("authority", "call_local", "reliable")
func _rest(seconds: float) -> void:
	_wait_left = seconds


func _is_mine() -> bool:
	return _player.get_multiplayer_authority() == multiplayer.get_unique_id()


## Server only: true when the request on its way comes from the PC of this player.
func _from_owner() -> bool:
	return (
		multiplayer.is_server()
		and multiplayer.get_remote_sender_id() == _player.get_multiplayer_authority()
	)


## On every PC, when the server changes the value: the beam starts, or stops.
func _set_target_id(value: int) -> void:
	if value == target_id:
		return
	target_id = value
	if not is_node_ready():
		return
	if value != 0:
		_last_id = value
		_used = 0.0
		if _is_mine():
			_gun.put_away()
			_own_sound.play()
		else:
			_sound.play()
	else:
		_own_sound.stop()
		_sound.stop()
