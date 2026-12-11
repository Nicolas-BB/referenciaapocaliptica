extends Node
## Hosting, joining and the list of players in the match (F1-A).
## An autoload: Godot loads it when the game opens and it stays alive the whole time.
##
## Joining order (F3-Ok, F6-A): connect → the menu hides → tell the server our name →
## the server gives us the lowest free slot and the spawner creates our player on every PC.

## This PC is now in a match, as the host or connected to one. The menu hides.
signal match_started
## Joining did not work. The menu shows [param message].
signal join_failed(message: String)
## Server only: a player got a slot. The match creates the player.
signal player_registered(peer_id: int, player_name: String, slot: int)
## Server only: a player left. The match removes the player (F4-A).
signal player_left(peer_id: int)

const PORT := 7777  # L2-Ok
const CONNECT_TIMEOUT := 5.0  # seconds before giving up on joining (F5-Ok)

## The name of this PC's player, already cleaned.
var local_name := PlayerRules.DEFAULT_NAME

var _slots := {}  # server only: peer id -> slot
var _joining_address := ""


func _ready() -> void:
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_fail_join)


## Opens the match on this PC, which is also a player. Returns an error message, or "".
func host(player_name: String) -> String:
	local_name = PlayerRules.clean_name(player_name)
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT, PlayerRules.MAX_PLAYERS - 1) != OK:
		return "Não foi possível hospedar: a porta %d já está em uso." % PORT
	multiplayer.multiplayer_peer = peer
	match_started.emit()
	_add_player(multiplayer.get_unique_id(), local_name)
	return ""


## Starts joining the match at [param address]. Returns an error message, or "" while it
## connects; the result comes later as [signal match_started] or [signal join_failed].
func join(player_name: String, address: String) -> String:
	local_name = PlayerRules.clean_name(player_name)
	_joining_address = address.strip_edges()
	if _joining_address.is_empty():
		return "Digite o IP do anfitrião."
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(_joining_address, PORT) != OK:
		return _cannot_connect_message()
	multiplayer.multiplayer_peer = peer
	get_tree().create_timer(CONNECT_TIMEOUT).timeout.connect(_on_connect_timeout.bind(peer))
	return ""


func _on_connected_to_server() -> void:
	_joining_address = ""
	match_started.emit()
	_register.rpc_id(1, local_name)


func _on_connect_timeout(peer: ENetMultiplayerPeer) -> void:
	var still_connecting := peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTING
	if multiplayer.multiplayer_peer == peer and still_connecting:
		_fail_join()


func _fail_join() -> void:
	var message := _cannot_connect_message()
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	_joining_address = ""
	join_failed.emit(message)


func _cannot_connect_message() -> String:
	return (
		"Não foi possível conectar a %s. Confira o IP e se a partida está aberta."
		% _joining_address
	)


## Sent by a PC that just joined, once its match is ready, to ask for a player.
@rpc("any_peer", "call_remote", "reliable")
func _register(player_name: String) -> void:
	if multiplayer.is_server():
		_add_player(multiplayer.get_remote_sender_id(), player_name)


func _add_player(peer_id: int, player_name: String) -> void:
	if _slots.has(peer_id):
		return
	var slot := PlayerRules.first_free_slot(_slots.values())
	if slot == -1:
		multiplayer.multiplayer_peer.disconnect_peer(peer_id)
		return
	_slots[peer_id] = slot
	player_registered.emit(peer_id, PlayerRules.clean_name(player_name), slot)


func _on_peer_disconnected(peer_id: int) -> void:
	if multiplayer.is_server() and _slots.erase(peer_id):
		player_left.emit(peer_id)
