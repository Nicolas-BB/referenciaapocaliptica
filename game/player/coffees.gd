class_name Coffees
extends Node
## What a player drank at the coffee machines (RF-70): her levels of health, speed and reload.
## Like the Wallet, this node belongs to the server, unlike the rest of the player: the server
## takes the money and raises the level, and its Synchronizer sends the levels to every PC when
## they change, and to who joins later.
## On the PC of the owner: the text by the button she looks at (N251-A), the tap on E, the cup in
## front of the camera while she drinks (N252-A) and the little cups by the health (H57-A).
## A level counts from the moment she pays, so a fall in the middle of the drink loses nothing.

## On every PC, when [member levels] changes.
signal changed
## On every PC: she started to drink.
signal drank

const CUP_LOW := Vector3(0.12, -0.55, -0.4)  # of the camera: out of the screen
const CUP_HIGH := Vector3(0.04, -0.17, -0.34)  # by the mouth
const CUP_TILT := deg_to_rad(35.0)  # towards her, while she drinks

## The level of each [enum CoffeeRules.Drink]. Set by the server only, always as a new list.
var levels := CoffeeRules.none():
	set = _set_levels

var _drink_left := 0.0  # s; more than 0 while she drinks. Each PC counts its own
var _lit: CoffeeMachine = null  # owner: the machine with a button lit for her

@onready var _player: Player = get_parent()
@onready var _gun: Gun = $"../Camera3D/Gun"
@onready var _camera: Camera3D = $"../Camera3D"
@onready var _cup: Node3D = $"../Camera3D/Cup"
@onready var _prompt: KeyPrompt = $"../Camera3D/Gun/Hud/Prompt"
@onready var _hud: CanvasLayer = $Hud
@onready var _cups: CoffeeCups = $Hud/Cups


## Runs after the player set itself and its children to its owner: this node, and its
## Synchronizer, go back to the server, like the Health node (L13-A).
func _enter_tree() -> void:
	set_multiplayer_authority(1)


func _ready() -> void:
	_hud.visible = _is_mine()
	_cup.hide()
	_cups.levels = levels


func is_drinking() -> bool:
	return _drink_left > 0.0


## Owner: how low the gun goes to leave room for the cup, from 0 to 1.
func lift() -> float:
	return CoffeeRules.lift(_drink_left)


## Owner: the closest machine within reach with a button she looks at, or null.
func looked() -> CoffeeMachine:
	var machine: CoffeeMachine = null if _player.has_hands_busy() else _closest()
	return machine if machine != null and _button(machine) >= 0 else null


## Owner: the button of [param machine] she looks at shines, with its text and a tap on E. With
## null, she is by something else, or by nothing.
func update(machine: CoffeeMachine) -> void:
	if is_instance_valid(_lit) and _lit != machine:
		_lit.light(-1)
	_lit = machine
	if machine == null:
		return
	var drink := _button(machine)
	machine.light(drink)
	var level := levels[drink]
	var price := CoffeeRules.price(level)
	var can_pay := _player.wallet.can_pay(price)
	var cost := _player.wallet.cost(price)
	_prompt.show_prompt(CoffeeRules.prompt(Options.key_name("interact"), drink, level, cost))
	_prompt.modulate = Color.WHITE if can_pay else GunShop.POOR_COLOR
	if price < 0 or not can_pay or not _gun.shop.taps():
		return
	_player.wallet.ring_up()
	if multiplayer.is_server():
		_buy(drink)
	else:
		_request_buy.rpc_id(1, drink)


## Server only: she was eliminated (N239-A).
func lose_one() -> void:
	levels = CoffeeRules.after_elimination(levels)


## Server only: the start of a new match, back to nothing.
func reset() -> void:
	levels = CoffeeRules.none()


func _physics_process(delta: float) -> void:
	_drink_left = maxf(0.0, _drink_left - delta) if _player.health.is_standing() else 0.0
	if not _is_mine():
		return
	_cup.visible = is_drinking()
	_cups.visible = _player.health.state != DownRules.State.SPECTATOR
	_cup.position = CUP_LOW.lerp(CUP_HIGH, lift())
	_cup.rotation.x = CUP_TILT * lift()


func _is_mine() -> bool:
	return _player.get_multiplayer_authority() == multiplayer.get_unique_id()


## The closest machine within reach, or null. The server passes its [param slack].
func _closest(slack := 0.0) -> CoffeeMachine:
	return _gun.shop.closest(CoffeeMachine.GROUP, CoffeeRules.can_use, slack) as CoffeeMachine


func _button(machine: CoffeeMachine) -> int:
	return CoffeeRules.pick(
		_camera.global_position, -_camera.global_basis.z, machine.button_positions()
	)


## Sent by the PC of the player to the server: "I want to pay for this drink" (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_buy(drink: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() == _player.get_multiplayer_authority():
		_buy(drink)


## Server only: if she stands by a machine, with the money and a level to go, she drinks.
func _buy(drink: int) -> void:
	if drink < 0 or drink >= levels.size() or _player.has_hands_busy():
		return
	if not _player.health.is_standing() or _closest(GunShop.BUY_SLACK) == null:
		return
	if _player.wallet.spend(CoffeeRules.price(levels[drink])):  # -1, with no level left, pays not
		levels = CoffeeRules.raised(levels, drink)
		_start_drink.rpc()


## On every PC: she drinks now. The levels alone do not say it, since who joins later gets them all
## at once.
@rpc("authority", "call_local", "reliable")
func _start_drink() -> void:
	_drink_left = CoffeeRules.DRINK_TIME
	drank.emit()


func _set_levels(value: PackedInt32Array) -> void:
	if value == levels:
		return
	levels = value
	if is_node_ready():
		_cups.levels = levels
		changed.emit()
