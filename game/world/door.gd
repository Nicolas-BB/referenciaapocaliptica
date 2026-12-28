class_name Door
extends Node3D
## A door to pay for, to a new room (RF-23, W6-A, F15-A): a wooden board of 3 × 3 m in the
## doorway (X14-B). The origin of the node is on the floor, in the middle of the doorway.
## On the PC of each player: the text by the door and a tap on E to open it (K7-A, H15-A).
## On the server: it checks the player and the money, and opens the door for everybody
## (L15-A, N18-A). The Synchronizer node sends "opened" from the server to every PC when it
## changes, the ones that join later included. Open, the door goes up into the wall, or down
## into the floor where there is no wall over it (W42-A), and leaves the navigation map; the
## horde then builds the map again and lets the zombies come out of the room behind it
## (Z29-A).

signal opened_changed

const GROUP := &"doors"
const NAVIGATION_GROUP := &"navigation_mesh_source_group"
const CLOSED_HEIGHT := 1.5  # m: the middle of the door, closed
const POOR_COLOR := Color(1.0, 0.35, 0.35)  # the text without the money (H15-A)
const REQUEST_WAIT := 0.5  # s between two requests, while the answer of the server comes
const REQUEST_SLACK := 0.5  # m the server adds to the distance: it knows the owner's position
const JOIN_TIME := 1000  # ms after joining: a door already open shows open, without moving

## The price to open it (G16-A).
@export var price := 750
## The entries of the room behind it, where zombies come in only once it is open (Z29-A, W9-A).
@export var entries: Array[Barricade] = []
## m: the middle of the door, open. 4.5 is up inside the wall, over the doorway.
@export var open_height := 4.5

## True once somebody paid for it. Set by the server only.
var opened := false:
	set = _set_opened

var _request_wait := 0.0
var _joined_at := -JOIN_TIME  # Time.get_ticks_msec() when this PC joined a match
var _tween: Tween

@onready var _body: StaticBody3D = $Body
@onready var _shape: CollisionShape3D = $Body/Shape
@onready var _prompt: KeyPrompt = $Hud/Prompt
@onready var _sound: AudioStreamPlayer3D = $Sound


func _ready() -> void:
	_prompt.visible = false
	_sound.max_distance = WorldSoundRules.RANGE
	_sound.unit_size = WorldSoundRules.UNIT_SIZE
	multiplayer.connected_to_server.connect(_on_joined)
	_apply(false)


## Server only, at a new match: closed again (N32-A).
func close() -> void:
	opened = false


func _physics_process(delta: float) -> void:
	_request_wait -= delta
	var player := _local_player()
	var near := (
		not opened
		and player != null
		and Player.controls_enabled
		and player.health.is_standing()
		and player.revive_target == null  # a colleague down comes first (K7-A)
		and DoorRules.can_open(global_position, player.global_position)
	)
	_prompt.visible = near
	if not near:
		return
	var affordable := player.wallet.can_pay(price)
	var cost := player.wallet.cost(price)  # by her class (N255-A)
	_prompt.show_prompt(DoorRules.prompt(Options.key_name("interact"), cost))
	_prompt.modulate = Color.WHITE if affordable else POOR_COLOR
	if Input.is_action_just_pressed("interact") and affordable and _request_wait <= 0.0:
		_request_wait = REQUEST_WAIT
		player.wallet.ring_up()  # at once, without waiting for the server (N120-A)
		if multiplayer.is_server():
			_open_for(player)
		else:
			_request_open.rpc_id(1)


## Sent by the PC of a player to the server: "I want to open this door" (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_open() -> void:
	if not multiplayer.is_server():
		return
	var player := _player_of(multiplayer.get_remote_sender_id())
	if player != null:
		_open_for(player)


## Server only: opens the door if [param player] stands by it with the money, and takes the
## price from her (N18-A, K7-A).
func _open_for(player: Player) -> void:
	if opened or not player.health.is_standing():
		return
	if not DoorRules.can_open(global_position, player.global_position, REQUEST_SLACK):
		return
	if player.wallet.spend(price):
		opened = true


func _local_player() -> Player:
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if player.is_multiplayer_authority():
			return player
	return null


func _player_of(peer_id: int) -> Player:
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if player.name.to_int() == peer_id:
			return player
	return null


func _set_opened(value: bool) -> void:
	if value == opened:
		return
	opened = value
	if is_node_ready():
		_apply(not _just_joined())
	opened_changed.emit()


## Open: no collision at once, out of the navigation map, and the board goes to
## [member open_height] in [constant DoorRules.OPEN_TIME] (X14-B), with the sound of the wood
## sliding, in 3D (X163-A, N117-A). There it goes away, not to hang from the ceiling of the floor
## below, nor over the roof. Closed: back at once, in silence.
func _apply(animate: bool) -> void:
	_shape.set_deferred("disabled", opened)
	if opened:
		remove_from_group(NAVIGATION_GROUP)
	else:
		add_to_group(NAVIGATION_GROUP)
	if _tween:
		_tween.kill()
	_body.show()
	if opened and animate:
		_tween = create_tween()
		_tween.tween_property(_body, "position:y", open_height, DoorRules.OPEN_TIME)
		_tween.tween_callback(_body.hide)
		_sound.play()
	else:
		_body.position.y = open_height if opened else CLOSED_HEIGHT
		_body.visible = not opened


func _on_joined() -> void:
	_joined_at = Time.get_ticks_msec()


## True right after this PC joined: the value that comes then is the state of the match.
func _just_joined() -> bool:
	return not multiplayer.is_server() and Time.get_ticks_msec() - _joined_at < JOIN_TIME
