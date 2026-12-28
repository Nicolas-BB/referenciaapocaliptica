class_name Medkits
extends Node
## The medical kit a player carries (RF-74, N264-C): bought at a [MedkitCabinet], one at a time,
## and used with its key, anywhere. Like the Coffees, this node belongs to the server: it takes
## the money, gives the kit and heals, and its Synchronizer sends "has_kit" to every PC.
## On the PC of the owner: the text by the cabinet and the tap on E, the key to use it, the kit in
## front of the camera while she does (N266-A) and the icon by the health.
## The kit is only spent at the end: who falls while using it keeps it.

## On every PC: she started to use the kit.
signal started

const KIT_LOW := Vector3(0.0, -0.65, -0.55)  # of the camera: out of the screen
const KIT_HIGH := Vector3(0.0, -0.24, -0.5)  # in front of her

## Set by the server only.
var has_kit := false

var _use_left := 0.0  # s; more than 0 while she uses it. Each PC counts its own

@onready var _player: Player = get_parent()
@onready var _gun: Gun = $"../Camera3D/Gun"
@onready var _kit: Node3D = $"../Camera3D/Medkit"
@onready var _prompt: KeyPrompt = $"../Camera3D/Gun/Hud/Prompt"
@onready var _hud: CanvasLayer = $Hud
@onready var _icon: Control = $Hud/Icon
@onready var _key: Label = $Hud/Icon/Key


## Runs after the player set itself and its children to its owner: this node, and its
## Synchronizer, go back to the server, like the Health node (L13-A).
func _enter_tree() -> void:
	set_multiplayer_authority(1)


func _ready() -> void:
	_hud.visible = _is_mine()
	_kit.hide()


func is_using() -> bool:
	return _use_left > 0.0


## Owner: how low the gun goes to leave room for the kit, from 0 to 1.
func lift() -> float:
	return MedkitRules.lift(_use_left)


## Owner: the closest cabinet within reach, or null. The server passes its [param slack].
func closest(slack := 0.0) -> MedkitCabinet:
	return _gun.shop.closest(MedkitCabinet.GROUP, MedkitRules.can_buy, slack) as MedkitCabinet


## Owner, by a cabinet: the text, and a tap on E to buy a kit.
func offer() -> void:
	var can_pay := _player.wallet.can_pay(MedkitRules.PRICE)
	var cost := _player.wallet.cost(MedkitRules.PRICE)
	_prompt.show_prompt(MedkitRules.prompt(Options.key_name("interact"), has_kit, cost))
	_prompt.modulate = Color.WHITE if can_pay or has_kit else GunShop.POOR_COLOR
	if has_kit or not can_pay or not _gun.shop.taps():
		return
	_player.wallet.ring_up()
	if multiplayer.is_server():
		_buy()
	else:
		_request_buy.rpc_id(1)


## Server only: the start of a new match, with no kit.
func reset() -> void:
	has_kit = false


func _physics_process(delta: float) -> void:
	if is_using():
		_advance(delta)
	if not _is_mine():
		return
	_kit.visible = is_using()
	_kit.position = KIT_LOW.lerp(KIT_HIGH, lift())
	_icon.visible = has_kit and _player.health.state != DownRules.State.SPECTATOR
	if _icon.visible:
		_key.text = Options.key_name("use_medkit")
	if Player.controls_enabled and Input.is_action_just_pressed("use_medkit") and _can_use():
		if multiplayer.is_server():
			_use()
		else:
			_request_use.rpc_id(1)


## The time goes by on every PC; at the end, the server spends the kit and heals her.
func _advance(delta: float) -> void:
	if not _player.health.is_standing():
		_use_left = 0.0
		return
	_use_left = maxf(0.0, _use_left - delta)
	if _use_left == 0.0 and multiplayer.is_server():
		has_kit = false
		_player.health.heal()


func _is_mine() -> bool:
	return _player.get_multiplayer_authority() == multiplayer.get_unique_id()


func _can_use() -> bool:
	var health := _player.health
	var busy := _player.has_hands_busy() or not health.is_standing()
	return MedkitRules.can_use(has_kit, health.health, health.full(), busy)


## Sent by the PC of the player to the server: "I want to buy a kit" (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_buy() -> void:
	if _from_owner():
		_buy()


## Server only: if she stands by a cabinet, with the money and no kit, she gets one.
func _buy() -> void:
	if has_kit or not _player.health.is_standing() or closest(GunShop.BUY_SLACK) == null:
		return
	if _player.wallet.spend(MedkitRules.PRICE):
		has_kit = true


## Sent by the PC of the player to the server: "I want to use my kit".
@rpc("any_peer", "call_remote", "reliable")
func _request_use() -> void:
	if _from_owner():
		_use()


## Server only.
func _use() -> void:
	if _can_use():
		_start_use.rpc()


## On every PC: she uses it now.
@rpc("authority", "call_local", "reliable")
func _start_use() -> void:
	_use_left = MedkitRules.USE_TIME
	started.emit()


## Server only: true when the request on its way comes from the PC of this player.
func _from_owner() -> bool:
	return (
		multiplayer.is_server()
		and multiplayer.get_remote_sender_id() == _player.get_multiplayer_authority()
	)
