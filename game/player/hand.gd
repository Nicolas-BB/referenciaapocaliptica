class_name Hand
extends Node
## What a player holds, for the others to see it in the hand of her body (X21-A). Like the
## Health and the Wallet nodes, this node belongs to the server, unlike the rest of the player:
## the PC of the owner says what came to the hand, the server checks that she has it, and the
## Synchronizer sends it to every PC when it changes, and to who joins later (L24-B).
## The server also tells the others of each shot, for the flash of the gun (N70-A).

## On every PC but the owner's, at each shot of this player (N70-A).
signal shot_seen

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


## Server only, at a new match: the pistol again (N31-A).
func reset() -> void:
	held = WeaponRules.Weapon.PISTOL


## Server only: this player shot. The others see the flash; her own PC already showed it. A
## lost message only loses one flash, so it does not wait for an answer (unreliable).
func tell_shot() -> void:
	var owner_id := _player.get_multiplayer_authority()
	for peer_id in multiplayer.get_peers():
		if peer_id != owner_id:
			_see_shot.rpc_id(peer_id)
	if owner_id != multiplayer.get_unique_id():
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


@rpc("authority", "call_remote", "unreliable")
func _see_shot() -> void:
	shot_seen.emit()
