extends Node
## Hosting, joining and the list of players in the match (F1-A).
## An autoload: Godot loads it when the game opens and it stays alive the whole time.
##
## Joining order (F3-Ok, F6-A, L6-A): connect → both PCs swap their versions (Godot's
## authentication step, before entering the match) → the menu hides → tell the server our
## name and character (L22-A) → the server gives us the lowest free slot and the spawner
## creates our player on every PC.

## This PC is now in a match, as the host, the dedicated server or a player that joined.
signal match_started
## Joining did not work. The menu shows [param message].
signal join_failed(message: String)
## Server only: a player got a slot. The match creates the player.
signal player_registered(peer_id: int, player_name: String, slot: int, character: int)
## Server only: a player left. The match removes the player (F4-A).
signal player_left(peer_id: int)

const PORT := 7777  # L2-Ok
const CONNECT_TIMEOUT := 5.0  # seconds before giving up on joining (F5-Ok)
const SERVER_DOWN_MESSAGE := "A conexão com o servidor caiu"  # L5-Ok

## The name of this PC's player, already cleaned.
var local_name := PlayerRules.DEFAULT_NAME
## The character of this PC's player, picked in the menu (U8-A), as an index of
## [constant PlayerRules.CHARACTERS].
var local_character := PlayerRules.DEFAULT_CHARACTER
## True on the dedicated server: it hosts and has no player of its own (E7-A, A3-Ok).
var dedicated := false

var _version := VersionRules.current()
var _slots := {}  # server only: peer id -> slot
var _joining_address := ""  # set while joining, until the match starts or joining fails
var _message_for_menu := ""
var _leaving := false


func _ready() -> void:
	if BusRules.test_requested(OS.get_cmdline_user_args()):
		_version = BusRules.test_version(_version)  # another map: never with the normal game
	var scene_multiplayer := multiplayer as SceneMultiplayer
	scene_multiplayer.auth_callback = _on_auth_message
	scene_multiplayer.peer_authenticating.connect(_on_peer_authenticating)
	scene_multiplayer.peer_authentication_failed.connect(_on_peer_authentication_failed)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_fail_join)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


## Opens the match on this PC, which is also a player. Returns an error message, or "".
func host(player_name: String, character: int) -> String:
	local_name = PlayerRules.clean_name(player_name)
	local_character = PlayerRules.clean_character(character)
	var error := _open_server(PlayerRules.MAX_PLAYERS - 1)
	if error.is_empty():
		match_started.emit()
		_add_player(multiplayer.get_unique_id(), local_name, local_character)
	return error


## Opens the match on this PC as a dedicated server: no player of its own, so the
## 4 slots are for the others (A3-Ok). Returns an error message, or "".
func host_dedicated() -> String:
	var error := _open_server(PlayerRules.MAX_PLAYERS)
	if error.is_empty():
		dedicated = true
		match_started.emit()
	return error


## Starts joining the match at [param address]. Returns an error message, or "" while it
## connects; the result comes later as [signal match_started] or [signal join_failed].
func join(player_name: String, character: int, address: String) -> String:
	local_name = PlayerRules.clean_name(player_name)
	local_character = PlayerRules.clean_character(character)
	var clean_address := address.strip_edges()
	if clean_address.is_empty():
		return "Digite o IP do anfitrião."
	_joining_address = clean_address
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(_joining_address, PORT) != OK:
		var message := _cannot_connect_message()
		_joining_address = ""
		return message
	multiplayer.multiplayer_peer = peer
	get_tree().create_timer(CONNECT_TIMEOUT).timeout.connect(_on_connect_timeout.bind(peer))
	return ""


## Back to the menu: closes the connection and reloads the whole match, so nothing of it
## is left behind (L8-A). The menu shows [param message] when it opens again.
func leave_match(message := "") -> void:
	if _leaving:
		return
	_leaving = true
	_message_for_menu = message
	_close_connection()
	get_tree().reload_current_scene.call_deferred()
	_finish_leaving.call_deferred()


## The message left for the menu by [method leave_match], given only once.
func take_message_for_menu() -> String:
	var message := _message_for_menu
	_message_for_menu = ""
	return message


func _open_server(max_clients: int) -> String:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT, max_clients) != OK:
		return "Não foi possível hospedar: a porta %d já está em uso." % PORT
	multiplayer.multiplayer_peer = peer
	return ""


func _close_connection() -> void:
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	_slots.clear()
	dedicated = false


func _finish_leaving() -> void:
	_leaving = false


## Both sides send their version as soon as the connection opens (L6-A). Packed with
## var_to_bytes because Godot refuses an empty message, and the development version is "".
func _on_peer_authenticating(peer_id: int) -> void:
	(multiplayer as SceneMultiplayer).send_auth(peer_id, var_to_bytes(_version))


## The version of the other side arrived. The same version enters the match. With a
## different one, the PC that joins gives up and shows both versions (L4-Ok); the server
## just never lets it in, and Godot drops it after a few seconds.
func _on_auth_message(peer_id: int, data: PackedByteArray) -> void:
	var received: Variant = bytes_to_var(data)  # never objects: bytes_to_var refuses them
	var their_version := str(received) if received is String else "?"
	if VersionRules.versions_match(their_version, _version):
		(multiplayer as SceneMultiplayer).complete_auth(peer_id)
	elif not multiplayer.is_server():
		_fail_join.call_deferred(VersionRules.mismatch_message(their_version, _version))


func _on_peer_authentication_failed(_peer_id: int) -> void:
	if not multiplayer.is_server():
		_fail_join()


func _on_connected_to_server() -> void:
	_joining_address = ""
	match_started.emit()
	_register.rpc_id(1, local_name, local_character)


func _on_connect_timeout(peer: ENetMultiplayerPeer) -> void:
	if multiplayer.multiplayer_peer == peer:
		_fail_join()


## Joining did not work: back to the offline mode, and the menu shows [param message]
## (by default, the "could not connect" one). Only the first failure of a join counts.
func _fail_join(message := "") -> void:
	if _joining_address.is_empty():
		return
	var shown := message if not message.is_empty() else _cannot_connect_message()
	_joining_address = ""
	_close_connection()
	join_failed.emit(shown)


func _cannot_connect_message() -> String:
	return (
		"Não foi possível conectar a %s. Confira o IP e se a partida está aberta."
		% _joining_address
	)


func _on_server_disconnected() -> void:
	leave_match(SERVER_DOWN_MESSAGE)


## Sent by a PC that just joined, once its match is ready, to ask for a player.
@rpc("any_peer", "call_remote", "reliable")
func _register(player_name: String, character: int) -> void:
	if multiplayer.is_server():
		_add_player(multiplayer.get_remote_sender_id(), player_name, character)


## The server cleans what a PC sent: the name, and the character (L23-A).
func _add_player(peer_id: int, player_name: String, character: int) -> void:
	if _slots.has(peer_id):
		return
	var slot := PlayerRules.first_free_slot(_slots.values())
	if slot == -1:
		multiplayer.multiplayer_peer.disconnect_peer(peer_id)
		return
	_slots[peer_id] = slot
	player_registered.emit(
		peer_id, PlayerRules.clean_name(player_name), slot, PlayerRules.clean_character(character)
	)


func _on_peer_disconnected(peer_id: int) -> void:
	if multiplayer.is_server() and _slots.erase(peer_id):
		player_left.emit(peer_id)
