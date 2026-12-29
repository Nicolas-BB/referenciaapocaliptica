class_name Rally
extends Node
## The skill of the Sales, the war cry (RF-80, E25-A), and what it gives. Every player has one of
## these, because everybody may get the bonus: only the Sales has the key. A tap cries at once,
## with no pause in what he does (K29-A). Like the [Healer], this node belongs to the server: it
## checks who asks, finds who is near (N331-A), those on the floor too (N335-A), and says when the
## bonus is over. The [Gun] asks [method is_boosted] at each hit (N332-A).
## On every PC: the golden wave, the horn and the shine of the guns (X295-A). On the PC of who has
## the bonus, the symbol by the health (H72-A).

## True with the bonus. Set by the server only.
var boosted := false

var _boost_left := 0.0  # s. Each PC counts its own; the one of the server ends it
var _wait_left := 0.0  # s until he may cry again. Each PC counts its own

@onready var _player: Player = get_parent()
@onready var _icon: SkillIcon = $Hud/Icon
@onready var _symbol: TextureProgressBar = $Hud/Symbol
@onready var _wave: RallyWave = $Wave
@onready var _horn: AudioStreamPlayer3D = $Horn


## Runs after the player set itself and its children to its owner: this node, and its
## Synchronizer, go back to the server, like the Health node (L13-A).
func _enter_tree() -> void:
	set_multiplayer_authority(1)


func _ready() -> void:
	($Hud as CanvasLayer).visible = _is_mine()
	_icon.visible = false
	_symbol.visible = false
	_horn.max_distance = SoundRules.PLAYER_RANGE


## On every PC.
func is_boosted() -> bool:
	return boosted


## Server only: the start of a new match, ready to cry.
func reset() -> void:
	boosted = false
	_boost_left = 0.0
	_rest.rpc(0.0)


func _physics_process(delta: float) -> void:
	_wait_left = maxf(0.0, _wait_left - delta)
	_boost_left = maxf(0.0, _boost_left - delta)
	if multiplayer.is_server() and _boost_left <= 0.0:
		boosted = false
	if not _is_mine():
		return
	_symbol.visible = boosted and _player.health.state != DownRules.State.SPECTATOR
	_symbol.value = RallyRules.share_left(_boost_left)
	if not RallyRules.can_cry(_player.character):
		return
	_icon.visible = _player.health.is_standing()
	_icon.show_state(RallyRules.shade(_wait_left), false)
	if not Player.controls_enabled or not Input.is_action_just_pressed("use_skill"):
		return
	if not _can_cry():
		return
	if multiplayer.is_server():
		_cry()
	else:
		_request_cry.rpc_id(1)


func _can_cry() -> bool:
	var health := _player.health
	var free := health.is_standing() and not health.frozen
	return free and _wait_left <= 0.0 and RallyRules.can_cry(_player.character)


## Sent by the PC of the player to the server: "I cry".
@rpc("any_peer", "call_remote", "reliable")
func _request_cry() -> void:
	var from_owner := multiplayer.get_remote_sender_id() == _player.get_multiplayer_authority()
	if multiplayer.is_server() and from_owner:
		_cry()


## Server only.
func _cry() -> void:
	if not _can_cry():
		return
	_rest.rpc(RallyRules.WAIT)
	_show_cry.rpc()
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		var out := player.health.state == DownRules.State.SPECTATOR
		if not out and RallyRules.in_range(_player.global_position, player.global_position):
			player.rally.boosted = true
			player.rally._start_boost.rpc()


## On every PC: the time of the bonus starts, or starts again (N333-A).
@rpc("authority", "call_local", "reliable")
func _start_boost() -> void:
	_boost_left = RallyRules.TIME


## On every PC: he waits [param seconds] until the next one.
@rpc("authority", "call_local", "reliable")
func _rest(seconds: float) -> void:
	_wait_left = seconds


## On every PC.
@rpc("authority", "call_local", "reliable")
func _show_cry() -> void:
	if Network.dedicated:
		return  # nobody sees this screen
	_wave.start(_player)
	_horn.global_position = _player.global_position + Vector3.UP * HealRules.CHEST
	_horn.play()


func _is_mine() -> bool:
	return _player.get_multiplayer_authority() == multiplayer.get_unique_id()
