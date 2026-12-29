class_name Builder
extends Node
## The skill of the Infra, the barrier (RF-80, E25-A). The first tap on its key shows a see-through
## one in front of the player, green where it fits and red where it does not; a click puts it
## there, and another tap gives up (K27-A). Like the [Healer], this node belongs to the server: it
## checks who asks and where, puts the [Barrier] there and starts the wait (N324-A).

var _choosing := false  # owner: the see-through one is on the screen
var _fits := false  # owner
var _click_held := false  # owner: the click that put it does not shoot as well
var _wait_left := 0.0  # s until she may put another. Each PC counts its own
var _ghost: BarrierModel = null  # owner

@onready var barrier: Barrier = $Barrier
@onready var _player: Player = get_parent()
@onready var _icon: SkillIcon = $Hud/Icon
@onready var _prompt: KeyPrompt = $Hud/Prompt


## Runs after the player set itself and its children to its owner: this node, its barrier and the
## Synchronizer go back to the server, like the Health node (L13-A).
func _enter_tree() -> void:
	set_multiplayer_authority(1)


func _ready() -> void:
	var builds := BarrierRules.can_build(_player.character)
	($Hud as CanvasLayer).visible = builds and _is_mine()
	_prompt.hide()
	set_physics_process(builds)
	if builds and _is_mine():
		_ghost = preload("res://game/world/barrier_model.tscn").instantiate()
		_ghost.top_level = true
		_ghost.hide()
		add_child(_ghost)


## Owner: true while the click puts the barrier, and so does not shoot.
func holds_fire() -> bool:
	return _choosing or _click_held


## Server only: the start of a new match.
func reset() -> void:
	barrier.clear()
	_rest.rpc(0.0)


func _physics_process(delta: float) -> void:
	_wait_left = maxf(0.0, _wait_left - delta)
	if not _is_mine():
		return
	_click_held = _click_held and Input.is_action_pressed("shoot")
	_icon.visible = _player.health.is_standing()
	_icon.show_state(BarrierRules.shade(_wait_left), _choosing)
	if Player.controls_enabled and Input.is_action_just_pressed("use_skill"):
		_choosing = not _choosing
	_choosing = _choosing and _can_put() and not _player.gun.megaphone.is_on()
	_ghost.visible = _choosing
	_prompt.visible = _choosing
	if _choosing:
		_choose()


## Owner, with the see-through one on: it follows her, and a click puts it.
func _choose() -> void:
	var turn := _player.rotation.y
	var place := barrier.on_floor(BarrierRules.spot(_player.global_position, turn))
	_fits = barrier.fits(_player.global_position, place, turn)
	_ghost.global_transform = Transform3D(Basis(Vector3.UP, turn), place)
	_ghost.show_place(_fits)
	_prompt.show_prompt([Options.key_name("use_skill"), "Cancelar · clique para colocar"])
	if not Player.controls_enabled or not Input.is_action_just_pressed("shoot") or not _fits:
		return
	_choosing = false
	_click_held = true
	if multiplayer.is_server():
		_put(place, turn)
	else:
		_request_put.rpc_id(1, place, turn)


func _can_put() -> bool:
	var health := _player.health
	var free := health.is_standing() and not health.frozen and not _player.has_hands_busy()
	return free and _wait_left <= 0.0 and BarrierRules.can_build(_player.character)


## Sent by the PC of the player to the server: "I want one here".
@rpc("any_peer", "call_remote", "reliable")
func _request_put(place: Vector3, turn: float) -> void:
	var from_owner := multiplayer.get_remote_sender_id() == _player.get_multiplayer_authority()
	if multiplayer.is_server() and from_owner and place.is_finite() and is_finite(turn):
		_put(place, turn)


## Server only.
func _put(place: Vector3, turn: float) -> void:
	var feet := _player.global_position
	if not _can_put() or not BarrierRules.in_range(feet, place):
		return
	if barrier.fits(feet, place, turn):
		barrier.raise(place, turn)
		_rest.rpc(BarrierRules.WAIT)


## On every PC: she waits [param seconds] until the next one.
@rpc("authority", "call_local", "reliable")
func _rest(seconds: float) -> void:
	_wait_left = seconds


func _is_mine() -> bool:
	return _player.get_multiplayer_authority() == multiplayer.get_unique_id()
