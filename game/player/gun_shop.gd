class_name GunShop
extends Node
## What a player does with a tap on E by the things of the map (K6-A, K9-B, K13-Ok): buys a gun or
## its ammo on the wall (H13-A), pays and takes from the mystery box (H18-Ok, H19-Ok) and picks up a
## gun on the floor (H20-Ok). The upgrade machine, the coffee machine and the first aid cabinet have
## their own nodes, the Upgrader, the Coffees and the Medkits; this one says which of them all is
## the closest.
## On the PC of the owner: the text and the tap. The server decides (L15-A): it takes the money,
## and the Gun, which keeps the guns she has, gives her the new one. Every request says the slot
## and the ammo of the gun in her hand, which may fall to the floor (N43-A).

const POOR_COLOR := Color(1.0, 0.35, 0.35)  # the text of a price without the money (H13-A)
const BUY_WAIT := 0.5  # s between two requests to buy, while the answer of the server comes
const BUY_SLACK := 0.5  # m the server adds to the distance: it knows the owner's position

var _buy_wait := 0.0

@onready var gun: Gun = get_parent()

@onready var _camera: Camera3D = gun.get_parent()
@onready var _player: Player = _camera.get_parent()
@onready var _prompt: KeyPrompt = $"../Hud/Prompt"


func _ready() -> void:
	_prompt.visible = false


## Owner, every frame: the text by the closest wall gun, box, upgrade or coffee machine, cabinet or
## gun on the floor within reach, and a tap on E. Only standing; a colleague down within reach comes
## first, and E revives her.
func update(playing: bool, delta: float) -> void:
	_buy_wait -= delta
	var nearest: Node3D = null
	if playing and _player.health.is_standing() and _player.revive_target == null:
		var wall := closest(WallWeapon.GROUP, WeaponRules.can_buy)
		var coffee := _player.coffees.looked()
		var cabinet := _player.medkits.closest()
		var machine := gun.upgrader.closest()
		nearest = _nearest([wall, coffee, cabinet, _closest_box(), machine, _closest_drop()])
	_prompt.visible = nearest != null
	_player.coffees.update(nearest as CoffeeMachine)
	if nearest is WallWeapon:
		_update_wall(nearest as WallWeapon)
	elif nearest is MysteryBox:
		_update_box(nearest as MysteryBox)
	elif nearest is UpgradeMachine:
		gun.upgrader.update(nearest as UpgradeMachine, gun.gun_hand)
	elif nearest is MedkitCabinet:
		_player.medkits.offer()
	elif nearest is DroppedWeapon:
		_update_drop(nearest as DroppedWeapon)


## Owner: true on a tap on E that may ask something of the server: not while the answer of the
## last one is on the way.
func taps() -> bool:
	if not Input.is_action_just_pressed("interact") or _buy_wait > 0.0:
		return false
	_buy_wait = BUY_WAIT
	return true


## The closest place of [param group] that she reaches, or null. [param reaches] takes the position
## of the place, hers and the [param slack], which only the server passes.
func closest(group: StringName, reaches: Callable, slack := 0.0) -> Node3D:
	var places: Array[Node] = []
	for place: Node3D in get_tree().get_nodes_in_group(group):
		if place.is_queued_for_deletion():
			continue
		if reaches.call(place.global_position, _player.global_position, slack):
			places.append(place)
	return _nearest(places)


## The closest of [param places] to the player, leaving out the nulls.
func _nearest(places: Array) -> Node3D:
	var best: Node3D = null
	var best_distance := INF
	for place: Node3D in places:
		if place == null:
			continue
		var distance := place.global_position.distance_to(_player.global_position)
		if distance < best_distance:
			best = place
			best_distance = distance
	return best


## Owner: true when the gun in [param slot] has no room for ammo.
func _is_full(slot: int) -> bool:
	var ammo := gun.ammo_in(slot)
	return WeaponRules.ammo_full(ammo.x, ammo.y, gun.slots[slot], gun.reserve_share())


## Owner: the text by [param wall] and a tap on E to buy the gun or its ammo (K6-A, H13-A).
func _update_wall(wall: WallWeapon) -> void:
	var weapon: int = wall.weapon
	var slot := WeaponRules.find(gun.slots, weapon)
	var mine := gun.slots[slot] if slot >= 0 else weapon  # hers may be upgraded
	var full := slot >= 0 and _is_full(slot)
	var price := WeaponRules.price(weapon, gun.slots)
	var affordable := _player.wallet.can_pay(price)
	var key := Options.key_name("interact")
	var cost := _player.wallet.cost(price)
	_prompt.show_prompt(WeaponRules.buy_prompt(key, mine, slot >= 0, full, cost))
	_prompt.modulate = Color.WHITE if affordable or full else POOR_COLOR
	if affordable and not full and taps():
		_player.wallet.ring_up()
		var slot_out := gun.gun_hand  # with the knife in the hand, the last gun held (N47-A)
		var left := gun.ammo_in(slot_out)
		if multiplayer.is_server():
			_buy(weapon, slot_out, left.x, left.y)
		else:
			_request_buy.rpc_id(1, weapon, slot_out, left.x, left.y)


## Sent by the PC of the player to the server: "I want to buy this gun, or its ammo; the gun in
## my hand is in this slot, with this ammo" (L15-A, N43-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_buy(weapon: int, slot: int, hand_ammo: int, hand_reserve: int) -> void:
	if gun.from_owner():
		_buy(weapon, slot, hand_ammo, hand_reserve)


## Server only: sells [param weapon], or its ammo when she has it, if she stands by its wall
## with the money (G14-A, K6-A).
func _buy(weapon: int, slot: int, hand_ammo: int, hand_reserve: int) -> void:
	var wall := _wall_of(weapon)
	if wall == null or not _player.health.is_standing():
		return
	if not WeaponRules.can_buy(wall.global_position, _player.global_position, BUY_SLACK):
		return
	if _player.wallet.spend(WeaponRules.price(weapon, gun.owned)):
		gun.give_full(weapon, slot, hand_ammo, hand_reserve)


func _wall_of(weapon: int) -> WallWeapon:
	var walls := get_tree().get_nodes_in_group(WallWeapon.GROUP)
	return _nearest(walls.filter(func(wall: WallWeapon) -> bool: return wall.weapon == weapon))


## Owner: the text by [param box], and a tap on E: to pay for a draw when it is free, or to
## take the gun waiting over it, which anybody may take (K9-B, K11-B, H18-Ok, H19-Ok).
func _update_box(box: MysteryBox) -> void:
	var slot := WeaponRules.find(gun.slots, box.prize)
	var prize := gun.slots[slot] if slot >= 0 else box.prize  # hers may be upgraded
	var full := slot >= 0 and _is_full(slot)
	var mine := box.buyer == multiplayer.get_unique_id()
	var key := Options.key_name("interact")
	var cost := _player.wallet.cost(BoxRules.PRICE)
	_prompt.show_prompt(BoxRules.prompt(key, box.state, prize, mine, slot >= 0, full, cost))
	var affordable := _player.wallet.can_pay(BoxRules.PRICE)
	var idle := box.state == BoxRules.State.IDLE
	_prompt.modulate = Color.WHITE if affordable or not idle else POOR_COLOR
	if idle and affordable and taps():
		_player.wallet.ring_up()
		if multiplayer.is_server():
			_buy_box()
		else:
			_request_box_buy.rpc_id(1)
	elif box.state == BoxRules.State.READY and not full and taps():
		var slot_out := gun.gun_hand  # with the knife, the last gun held (N47-A, N49-A)
		var left := gun.ammo_in(slot_out)
		if multiplayer.is_server():
			_take_box(slot_out, left.x, left.y)
		else:
			_request_box_take.rpc_id(1, slot_out, left.x, left.y)


## The closest mystery box within reach. The server passes its [param slack].
func _closest_box(slack := 0.0) -> MysteryBox:
	return closest(MysteryBox.GROUP, BoxRules.can_use, slack) as MysteryBox


## Sent by the PC of the player to the server: "I want to pay for a draw of this box" (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_box_buy() -> void:
	if gun.from_owner():
		_buy_box()


## Server only: if she stands by a free box with the money, takes the price and draws the gun
## (N37-A, N38-B, L16-Ok).
func _buy_box() -> void:
	var box := _closest_box(BUY_SLACK)
	if box == null or box.state != BoxRules.State.IDLE or not _player.health.is_standing():
		return
	if _player.wallet.spend(BoxRules.PRICE):
		var paid := _player.wallet.cost(BoxRules.PRICE)
		box.start(get_multiplayer_authority(), BoxRules.pick(randf()), _player.wallet, paid)


## Sent by the PC of the player to the server: "I want to take the gun over this box; the gun
## in my hand is in this slot, with this ammo" (L15-A, N43-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_box_take(slot: int, hand_ammo: int, hand_reserve: int) -> void:
	if gun.from_owner():
		_take_box(slot, hand_ammo, hand_reserve)


## Server only: if she stands by a box with a gun waiting, the box is free again and she gets
## the gun, or its ammo when she has it (K11-B, N38-B, N39).
func _take_box(slot: int, hand_ammo: int, hand_reserve: int) -> void:
	var box := _closest_box(BUY_SLACK)
	if box == null or box.state != BoxRules.State.READY or not _player.health.is_standing():
		return
	var prize := box.prize
	box.clear()
	gun.give_full(prize, slot, hand_ammo, hand_reserve)


## Owner: the text by [param drop], and a tap on E to pick it up, unless she has that gun
## (N41-A, N45-A, H20-Ok).
func _update_drop(drop: DroppedWeapon) -> void:
	var slot := WeaponRules.find(gun.slots, drop.weapon)
	var shown := gun.slots[slot] if slot >= 0 else drop.weapon  # "Você já tem..." says hers
	var key := Options.key_name("interact")
	var ammo := _ammo_of(drop)
	_prompt.show_prompt(DropRules.prompt(key, shown, slot >= 0, ammo.x, ammo.y))
	_prompt.modulate = Color.WHITE
	if slot < 0 and taps():
		var slot_out := gun.gun_hand  # with the knife, the last gun held (N47-A, N49-A)
		var left := gun.ammo_in(slot_out)
		if multiplayer.is_server():
			_pick(drop.name, slot_out, left.x, left.y)
		else:
			_request_pick.rpc_id(1, drop.name, slot_out, left.x, left.y)


## What she gets of the ammo of [param drop] (magazine, reserve): all of it, unless it comes from
## a class that carries more than hers (N254-A).
func _ammo_of(drop: DroppedWeapon) -> Vector2i:
	return DropRules.clean_ammo(drop.weapon, drop.ammo, drop.reserve, gun.reserve_share())


## The closest gun on the floor within reach.
func _closest_drop() -> DroppedWeapon:
	return closest(DroppedWeapon.GROUP, DropRules.can_pick) as DroppedWeapon


## Sent by the PC of the player to the server: "I want to pick up this gun on the floor; the
## gun in my hand is in this slot, with this ammo" (L17-Ok, N43-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_pick(drop_name: String, slot: int, hand_ammo: int, hand_reserve: int) -> void:
	if gun.from_owner():
		_pick(drop_name, slot, hand_ammo, hand_reserve)


## Server only: if she stands by the gun on the floor named [param drop_name], still there, and
## has no such gun, it leaves the floor for every PC and goes to her with its ammo (N41-A,
## N43-A, N45-A). With both slots full, the gun in her hand falls in its place (N46-A).
func _pick(drop_name: String, slot: int, hand_ammo: int, hand_reserve: int) -> void:
	var drops := get_tree().get_first_node_in_group(Drops.GROUP) as Drops
	if drops == null or not _player.health.is_standing():
		return
	var drop := drops.get_node_or_null(NodePath(drop_name)) as DroppedWeapon
	if drop == null or drop.is_queued_for_deletion() or gun.version_of(drop.weapon) >= 0:
		return
	if not DropRules.can_pick(drop.global_position, _player.global_position, BUY_SLACK):
		return
	drop.queue_free()
	gun.give(drop.weapon, slot, _ammo_of(drop), hand_ammo, hand_reserve)
