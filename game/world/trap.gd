class_name Trap
extends Node3D
## A trap that a player turns on for a price (RF-50, N257-A). It knows nothing of the map: any map,
## or the bus, may have it, as many times as it wants. What it does to the zombies is in a script
## that extends this one, in [method _work] and [method _show_work].
## The origin of the node is on the floor, under the panel, which faces +Z. The Area node says where
## the trap works: its origin is on the floor, in the middle.
## On the server: the state and the clock; the Synchronizer node sends the state to every PC when it
## changes, and to who joins later. On every PC: the light of the panel, the text and the tap on E
## of its player.

const GROUP := &"traps"
const REQUEST_WAIT := 0.5  # s between two requests to buy, while the answer of the server comes
const REQUEST_SLACK := 0.5  # m the server adds to the distance
const COLORS := {
	TrapRules.State.READY: Color(0.2, 0.9, 0.4),
	TrapRules.State.WORKING: Color(1.0, 0.2, 0.15),
	TrapRules.State.COOLING: Color(1.0, 0.7, 0.1),
}

## What the text by the panel says it does.
@export var action := ""
## The size of the place where it works, around the Area node.
@export var area_size := Vector3(6, 3, 6)

## Set by the server only.
var state := TrapRules.State.READY:
	set = _set_state

var _left := INF  # server only: s to the end of the state
var _request_wait := 0.0
var _light := StandardMaterial3D.new()

@onready var area: Node3D = $Area
@onready var _lamp: MeshInstance3D = $Panel/Lamp
@onready var _prompt: KeyPrompt = $Hud/Prompt


func _ready() -> void:
	_prompt.visible = false
	_light.emission_enabled = true
	_lamp.material_override = _light
	_show_state()


## Server only, at a new match: off and free to buy.
func clear() -> void:
	_left = INF
	state = TrapRules.State.READY


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		_left -= delta
		if _left <= 0.0:
			_change(TrapRules.next(state))
		if state == TrapRules.State.WORKING:
			_work(delta)
	_offer(delta)


## Server only, while it works.
func _work(_delta: float) -> void:
	pass


## On every PC: it started to work, or stopped.
func _show_work(_on: bool) -> void:
	pass


## Server only: the living zombies where it works.
func _zombies_inside() -> Array[Zombie]:
	var inside: Array[Zombie] = []
	for zombie: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
		if not zombie.is_alive():
			continue
		if TrapRules.is_inside(area.to_local(zombie.global_position), area_size):
			inside.append(zombie)
	return inside


## On the PC of each player: the text by the panel and the tap on E. A colleague down within reach
## comes first, and E revives her.
func _offer(delta: float) -> void:
	_request_wait -= delta
	var player := Player.mine(get_tree())
	var near := (
		player != null
		and Player.controls_enabled
		and player.health.is_standing()
		and player.revive_target == null
		and TrapRules.can_use(global_position, player.global_position)
	)
	_prompt.visible = near
	if not near:
		return
	var ready_to_buy := state == TrapRules.State.READY
	var affordable := player.wallet.can_pay(TrapRules.PRICE)
	var cost := player.wallet.cost(TrapRules.PRICE)
	_prompt.show_prompt(TrapRules.prompt(Options.key_name("interact"), state, action, cost))
	_prompt.modulate = GunShop.POOR_COLOR if ready_to_buy and not affordable else Color.WHITE
	if not ready_to_buy or not affordable or _request_wait > 0.0:
		return
	if Input.is_action_just_pressed("interact"):
		_request_wait = REQUEST_WAIT
		player.wallet.ring_up()  # at once, without waiting for the server (N120-A)
		if multiplayer.is_server():
			_buy(player)
		else:
			_request_buy.rpc_id(1)


## Sent by the PC of a player to the server: "I want to turn this trap on" (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_buy() -> void:
	if not multiplayer.is_server():
		return
	var player := Player.of_peer(get_tree(), multiplayer.get_remote_sender_id())
	if player != null:
		_buy(player)


## Server only: turns it on if [param player] stands by the panel with the money.
func _buy(player: Player) -> void:
	if state != TrapRules.State.READY or not player.health.is_standing():
		return
	if not TrapRules.can_use(global_position, player.global_position, REQUEST_SLACK):
		return
	if player.wallet.spend(TrapRules.PRICE):
		_change(TrapRules.State.WORKING)


func _change(to: TrapRules.State) -> void:
	_left = TrapRules.duration(to)
	state = to


func _set_state(value: TrapRules.State) -> void:
	if value == state:
		return
	state = value
	if is_node_ready():
		_show_state()


func _show_state() -> void:
	_light.albedo_color = COLORS[state]
	_light.emission = COLORS[state]
	_show_work(state == TrapRules.State.WORKING)
