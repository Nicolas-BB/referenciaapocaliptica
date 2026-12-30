class_name Upgrader
extends Node
## What a player does by the machine that upgrades the guns (PES-62): a tap on E pays and puts the
## gun of the hand in it; another tap takes it back, better (N197-A). The machine is found by its
## group, on any map.
## On the PC of the owner: the text and the tap. The server decides (L15-A): it takes the money
## and the gun, and gives the gun back only to who paid.

@onready var gun: Gun = get_parent()

@onready var _camera: Camera3D = gun.get_parent()
@onready var _player: Player = _camera.get_parent()
@onready var _prompt: KeyPrompt = $"../Hud/Prompt"


## Owner: the text by [param machine], and a tap on E. [param slot] is the gun in the hand, or the
## last one with the knife in the hand, as on a purchase (N47-A).
func update(machine: UpgradeMachine, slot: int) -> void:
	var weapon := gun.slots[slot] if slot < gun.slots.size() else -1
	var mine := machine.buyer == multiplayer.get_unique_id()
	var key := Options.key_name("interact")
	var cost := _player.wallet.cost(UpgradeRules.PRICE)
	_prompt.show_prompt(UpgradeRules.prompt(key, machine.state, machine.weapon, mine, weapon, cost))
	var idle := machine.state == UpgradeRules.State.IDLE
	var can_pay := _player.wallet.can_pay(UpgradeRules.PRICE)
	var poor := idle and UpgradeRules.can_upgrade(weapon) and not can_pay
	_prompt.modulate = GunShop.POOR_COLOR if poor else Color.WHITE
	if idle and can_pay and UpgradeRules.can_upgrade(weapon):
		if gun.shop.taps():
			_player.wallet.ring_up()
			if multiplayer.is_server():
				_pay(slot)
			else:
				_request_pay.rpc_id(1, slot)
	elif machine.state == UpgradeRules.State.READY and mine and gun.shop.taps():
		var left := gun.ammo_in(slot)
		if multiplayer.is_server():
			_take(slot, left.x, left.y)
		else:
			_request_take.rpc_id(1, slot, left.x, left.y)


## The closest machine within reach, or null. The server passes its [param slack].
func closest(slack := 0.0) -> UpgradeMachine:
	return gun.shop.closest(UpgradeMachine.GROUP, UpgradeRules.can_use, slack) as UpgradeMachine


## Server only: the gun of the hand gets better at once, with no machine nor price, and full
## (N284-A). False with nothing to upgrade.
func upgrade_for_free() -> bool:
	var weapon := UpgradeRules.pick(_player.hand.held, gun.owned)
	if weapon < 0:
		return false
	gun.give_full(WeaponRules.upgrade(weapon), WeaponRules.find(gun.owned, weapon), 0, 0)
	return true


## Sent by the PC of the player to the server: "I want to pay to upgrade the gun in this slot".
@rpc("any_peer", "call_remote", "reliable")
func _request_pay(slot: int) -> void:
	if gun.from_owner():
		_pay(slot)


## Server only: if she stands by a free machine, with the money and a gun it takes, the gun goes
## from her slots into it.
func _pay(slot: int) -> void:
	var machine := closest(GunShop.BUY_SLACK)
	if machine == null or machine.state != UpgradeRules.State.IDLE:
		return
	if not _player.health.is_standing() or not UpgradeRules.can_upgrade(gun.owned_in(slot)):
		return
	if not _player.wallet.spend(UpgradeRules.PRICE):
		return
	machine.start(get_multiplayer_authority(), gun.release(slot))
	if is_multiplayer_authority():
		gun.lose(slot)
	else:
		_lose_from_server.rpc_id(get_multiplayer_authority(), slot)


@rpc("any_peer", "call_remote", "reliable")
func _lose_from_server(slot: int) -> void:
	if multiplayer.get_remote_sender_id() == 1:
		gun.lose(slot)


## Sent by the PC of the player to the server: "I want my gun back; the gun in my hand is in this
## slot, with this ammo" (N43-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_take(slot: int, hand_ammo: int, hand_reserve: int) -> void:
	if gun.from_owner():
		_take(slot, hand_ammo, hand_reserve)


## Server only: if she stands by the machine with her gun ready, she gets it back, full. With both
## slots full by now, the gun in her hand falls to the floor, as on a purchase (N39).
func _take(slot: int, hand_ammo: int, hand_reserve: int) -> void:
	var machine := closest(GunShop.BUY_SLACK)
	if machine == null or machine.state != UpgradeRules.State.READY:
		return
	if machine.buyer != get_multiplayer_authority() or not _player.health.is_standing():
		return
	var weapon := machine.weapon
	machine.clear()
	gun.give_full(weapon, slot, hand_ammo, hand_reserve)
