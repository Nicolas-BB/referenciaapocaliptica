class_name Hand
extends Node
## What a player holds, for the others to see it in the hand of her body (X21-A). Like the
## Health and the Wallet nodes, this node belongs to the server, unlike the rest of the player:
## the PC of the owner says what came to the hand, the server checks that she has it, and the
## Synchronizer sends it to every PC when it changes, and to who joins later (L24-B).
## The server also tells the others of each shot, for the flash of the gun (N70-A), the papers of
## the Daily and of the Sprint (N79-A, X94-A) or the bullets of the real guns (G46-A), and of the
## voice of the Deploy (L27-A).

## On every PC but the owner's, at each shot of the pistol, which only shows a flash (N70-A).
signal shot_seen
## On every PC but the owner's, at each shot that throws papers, bullets, an arrow or a grenade:
## their lines (N79-A, X94-A, G46-A, G50-A).
signal lines_seen(weapon: int, origin: Vector3, directions: PackedVector3Array)
## On every PC but the owner's: the Deploy charges, screams or was cut, as
## [enum DeployRules.Voice] (L27-A). A scream that ends by itself says nothing.
signal voice_heard(voice: int)

## A gun of [enum WeaponRules.Weapon], or [constant KnifeRules.HELD]. Set by the server only.
var held: int = WeaponRules.Weapon.PISTOL

var _reported: int = WeaponRules.Weapon.PISTOL  # owner: the last one told to the server

@onready var _player: Player = get_parent()


## Runs after the player set itself and its children to its owner: this node, and its
## Synchronizer, go back to the server, like the Health node (L13-A).
func _enter_tree() -> void:
	set_multiplayer_authority(1)


## Owner: [param what] is in the hand now. Only a change goes to the server (X21-A).
func report(what: int) -> void:
	if what == _reported:
		return
	_reported = what
	if multiplayer.is_server():
		_hold(what)
	else:
		_report_held.rpc_id(1, what)


## Owner: the Deploy charges, screams or was cut, for the others to hear (L27-A).
func report_voice(voice: DeployRules.Voice) -> void:
	if multiplayer.is_server():
		_tell_voice(voice)
	else:
		_report_voice.rpc_id(1, voice)


## Server only, at a new match: the pistol again (N31-A).
func reset() -> void:
	held = WeaponRules.Weapon.PISTOL


## Server only: this player shot [param weapon]. The others see the flash, or the papers or the
## bullets along the [param directions] from [param origin]; her own PC already showed them. A lost
## message only loses what one shot shows, so it does not wait for an answer (unreliable).
func tell_shot(weapon: int, origin: Vector3, directions: PackedVector3Array) -> void:
	var owner_id := _player.get_multiplayer_authority()
	var lines := weapon != WeaponRules.Weapon.PISTOL
	for peer_id in multiplayer.get_peers():
		if peer_id == owner_id:
			continue
		if lines:
			_see_lines.rpc_id(peer_id, weapon, origin, directions)
		else:
			_see_shot.rpc_id(peer_id)
	if owner_id == multiplayer.get_unique_id():
		return
	if lines:
		lines_seen.emit(weapon, origin, directions)
	else:
		shot_seen.emit()


## Sent by the PC of the player to the server: "this is in my hand now" (L24-B).
@rpc("any_peer", "call_remote", "reliable")
func _report_held(what: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() == _player.get_multiplayer_authority():
		_hold(what)


## Server only: holds [param what], if she has it (L24-B).
func _hold(what: int) -> void:
	if _player.gun.has(what):
		held = what


## Sent by the PC of the player to the server: "my Deploy does this now" (L27-A).
@rpc("any_peer", "call_remote", "reliable")
func _report_voice(voice: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() == _player.get_multiplayer_authority():
		_tell_voice(voice)


## Server only: tells the others of the voice of the Deploy, if she has it, or that it was cut.
func _tell_voice(voice: int) -> void:
	var has_deploy := _player.gun.version_of(WeaponRules.Weapon.DEPLOY) >= 0
	if voice != DeployRules.Voice.NONE and not has_deploy:
		return
	var owner_id := _player.get_multiplayer_authority()
	for peer_id in multiplayer.get_peers():
		if peer_id != owner_id:
			_hear_voice.rpc_id(peer_id, voice)
	if owner_id != multiplayer.get_unique_id():
		voice_heard.emit(voice)


@rpc("authority", "call_remote", "reliable")
func _hear_voice(voice: int) -> void:
	voice_heard.emit(voice)


@rpc("authority", "call_remote", "unreliable")
func _see_shot() -> void:
	shot_seen.emit()


@rpc("authority", "call_remote", "unreliable")
func _see_lines(weapon: int, origin: Vector3, directions: PackedVector3Array) -> void:
	lines_seen.emit(weapon, origin, directions)
